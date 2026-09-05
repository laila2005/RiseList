// ⚠️ NOT DEPLOYED — kept as the migration target, not dead code.
//
// This is a complete, working Cloud Functions implementation of the same
// parser. It is not in use because Cloud Functions requires the Blaze plan,
// and the project is deliberately running card-free on Val Town for launch
// (see valtown/parse_tasks.ts).
//
// Move here when either becomes true:
//   - there is revenue to justify a billing account, or
//   - anonymous-account farming shows up in the usage numbers, since App Check
//     with Play Integrity is the only real defence and is Functions-only.
//
// RiseList AI backend — voice/text → structured tasks, via Gemini.
//
// Replaces the Val Town endpoint. Moving here buys three things that endpoint
// could not provide: verified per-user identity (with revocation), App Check /
// Play Integrity attestation, and a hard concurrency ceiling — without pasting
// a project-wide service-account key into a third-party host.

import { initializeApp } from "firebase-admin/app";
import { defineSecret } from "firebase-functions/params";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { logger } from "firebase-functions";

import {
  MODEL,
  PARSE_SCHEMA,
  RESCHEDULE_SCHEMA,
  AUDIO_TOKENS_PER_SECOND,
  parsePrompt,
  reschedulePrompt,
  type Ctx,
} from "./prompts.js";
import {
  QuotaError,
  billableSeconds,
  estimateMicros,
  isKilled,
  refund,
  reserve,
  safeLocalDay,
  settle,
  type Tier,
} from "./quota.js";

initializeApp();

const GEMINI_API_KEY = defineSecret("GEMINI_API_KEY");

// ---------------------------------------------------------------------------
// Input caps. These bound the cost of any single call, and several of these
// fields are interpolated straight into the system prompt — so they are also
// the prompt-injection surface. Truncate rather than reject: a user with 40
// categories should still get their tasks parsed.
// ---------------------------------------------------------------------------
const MAX_AUDIO_B64_CHARS = 9_000_000; // onCall hard limit is 10 MB
const MAX_AUDIO_SECONDS = 600; // above the client's 8-min cap, deliberately
const MAX_TRANSCRIPT_CHARS = 4_000;
const MAX_RESCHEDULE_TASKS = 200;
const MAX_CATEGORIES = 30;
const MAX_CATEGORY_CHARS = 40;
const MAX_RECENT_TITLES = 20;
const MAX_TITLE_CHARS = 120;
const MAX_ROUTINES = 20;
const MAX_ROUTINE_KEY_CHARS = 60;
const MAX_ROUTINE_VAL_CHARS = 500;
const MAX_NAME_CHARS = 60;

const MAX_OUTPUT_TOKENS = { audio: 8192, reschedule: 4096, text: 4096 } as const;

const DEFAULT_CATEGORIES = ["University", "Work", "Personal"];

type Op = "audio" | "reschedule" | "text";

const clip = (s: unknown, n: number): string =>
  typeof s === "string" ? s.slice(0, n) : "";

/** Rough token count. Only used for reservation; settlement uses real counts. */
const estTokens = (chars: number): number => Math.ceil(chars / 4);

export const parseTasks = onCall(
  {
    region: "us-central1",
    secrets: [GEMINI_API_KEY],
    // A hard concurrency ceiling. Independent of the Firestore circuit
    // breaker, so a bug in one does not remove the other.
    maxInstances: 10,
    timeoutSeconds: 300,
    memory: "512MiB",
    // Binds requests to a genuine install of the signed app. This — not the
    // per-user quota — is what stops anonymous-account farming, since
    // anonymous sign-ins are free and unlimited to create.
    enforceAppCheck: true,
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in to use AI planning.");
    }

    // Emergency stop, checked before anything that could cost money. Flip
    // `ops/aiConfig.killSwitch` to true in the console to halt all AI spend
    // within a minute — no redeploy, and the rest of the app keeps working.
    if (await isKilled()) {
      throw new HttpsError("unavailable", "RATE_LIMIT_EXCEEDED", {
        code: "KILL_SWITCH",
      });
    }
    const uid = request.auth.uid;
    const provider = request.auth.token.firebase?.sign_in_provider;
    const isPro = request.auth.token.pro === true;
    const tier: Tier = isPro ? "pro" : provider === "anonymous" ? "anon" : "free";

    const data = (request.data ?? {}) as Record<string, unknown>;

    const requestId = clip(data.requestId, 64);
    if (!requestId) {
      throw new HttpsError("invalid-argument", "requestId is required.");
    }

    // Classify from the payload, never from a client-supplied label — a
    // request claiming to be a cheap "breakdown" while carrying 9 MB of audio
    // must get the audio caps.
    const audio = typeof data.audio === "string" ? data.audio : undefined;
    const transcript = clip(data.transcript, MAX_TRANSCRIPT_CHARS).trim();
    const isReschedule = data.action === "reschedule";
    const op: Op = audio ? "audio" : isReschedule ? "reschedule" : "text";

    if (audio && audio.length > MAX_AUDIO_B64_CHARS) {
      throw new HttpsError(
        "invalid-argument",
        "That recording is too long. Try splitting it into two.",
      );
    }
    if (!audio && !transcript && !isReschedule) {
      throw new HttpsError("invalid-argument", "Nothing to parse.");
    }

    const categories = Array.isArray(data.categories) && data.categories.length
      ? data.categories.slice(0, MAX_CATEGORIES).map((c) => clip(c, MAX_CATEGORY_CHARS))
      : DEFAULT_CATEGORIES;

    const rawCtx = (data.context ?? {}) as Record<string, unknown>;
    const ctx: Ctx = {
      name: clip(rawCtx.name, MAX_NAME_CHARS) || undefined,
      recentTitles: Array.isArray(rawCtx.recentTitles)
        ? rawCtx.recentTitles.slice(0, MAX_RECENT_TITLES).map((t) => clip(t, MAX_TITLE_CHARS))
        : undefined,
      routines: sanitizeRoutines(rawCtx.routines),
      planWeek: rawCtx.planWeek === true,
    };

    const nowIso = clip(data.now, 40) || new Date().toISOString();
    const tzOffset = typeof data.timezoneOffsetMinutes === "number"
      ? data.timezoneOffsetMinutes
      : 0;
    const localDay = safeLocalDay(data.localDay);

    // --- build the request -------------------------------------------------
    let systemInstruction: string;
    let userParts: unknown[];
    let responseSchema: unknown;

    if (isReschedule) {
      const tasks = Array.isArray(data.tasks)
        ? data.tasks.slice(0, MAX_RESCHEDULE_TASKS)
        : [];
      if (tasks.length === 0) return { tasks: [] };
      systemInstruction = reschedulePrompt(nowIso, tasks);
      userParts = [{ text: "Please reschedule my tasks." }];
      responseSchema = RESCHEDULE_SCHEMA;
    } else {
      systemInstruction = parsePrompt(categories, nowIso, tzOffset, ctx);
      responseSchema = PARSE_SCHEMA;
      userParts = audio
        ? [
            {
              text:
                "Here is my spoken brain-dump as an audio clip. Transcribe it (it may be English, Arabic, or a natural mix) and turn it into the task list following the rules.",
            },
            {
              inline_data: {
                mime_type: clip(data.audioMimeType, 40) || "audio/aac",
                data: audio,
              },
            },
          ]
        : [{ text: transcript }];
    }

    const maxOutputTokens = MAX_OUTPUT_TOKENS[op];

    // --- reserve -----------------------------------------------------------
    // Clamp the client's duration claim by a byte-derived floor so "this 9 MB
    // clip is 1 second" is not sayable. Settlement below uses Gemini's own
    // audio token count, which closes the gap entirely.
    const audioSeconds = audio ? clampAudioSeconds(data.audioDurationMs, audio.length) : 0;
    const promptTokens = estTokens(systemInstruction.length + transcript.length);
    const seconds = billableSeconds(audioSeconds, promptTokens);
    const micros = estimateMicros({
      audioSeconds,
      textTokens: promptTokens,
      outputTokens: maxOutputTokens, // pessimistic on purpose
    });

    const reservation = await reserve({
      uid,
      tier,
      weight: op === "text" ? "light" : "heavy",
      requestId,
      localDay,
      seconds,
      micros,
      unlimited: isPro,
    }).catch((e) => {
      if (e instanceof QuotaError) throw toHttps(e);
      throw e;
    });

    // --- call Gemini -------------------------------------------------------
    try {
      const resp = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`,
        {
          method: "POST",
          headers: {
            "Content-Type": "application/json",
            // Header, not ?key= — keeps the key out of URLs and any logs.
            "x-goog-api-key": GEMINI_API_KEY.value(),
          },
          body: JSON.stringify({
            system_instruction: { parts: [{ text: systemInstruction }] },
            contents: [{ role: "user", parts: userParts }],
            generationConfig: {
              responseMimeType: "application/json",
              responseSchema,
              temperature: 0.2,
              maxOutputTokens,
              candidateCount: 1,
              // 2.5 Flash is a thinking model. Left unset, thinking tokens are
              // generated and billed as output on every call — invisibly, and
              // pointlessly for temperature-0.2 structured extraction.
              thinkingConfig: { thinkingBudget: 0 },
            },
          }),
        },
      );

      if (!resp.ok) {
        const detail = await resp.text();
        logger.error("Gemini call failed", { status: resp.status, detail: detail.slice(0, 500) });
        await refund(uid, reservation);
        if (resp.status === 429) {
          throw new HttpsError("resource-exhausted", "RATE_LIMIT_EXCEEDED");
        }
        throw new HttpsError("unavailable", "The AI service is busy. Try again shortly.");
      }

      const body = (await resp.json()) as GeminiResponse;
      const candidate = body.candidates?.[0];
      const usage = body.usageMetadata;

      // Settle from ground truth rather than the reservation.
      const actualAudioTokens =
        usage?.promptTokensDetails?.find((d) => d.modality === "AUDIO")?.tokenCount ?? 0;
      const actualTextTokens = Math.max(0, (usage?.promptTokenCount ?? 0) - actualAudioTokens);
      const actualOutTokens =
        (usage?.candidatesTokenCount ?? 0) + (usage?.thoughtsTokenCount ?? 0);
      await settle({
        uid,
        reservation,
        actualMicros: estimateMicros({
          audioSeconds: actualAudioTokens / AUDIO_TOKENS_PER_SECOND,
          textTokens: actualTextTokens,
          outputTokens: actualOutTokens,
        }),
        actualAudioSeconds: actualAudioTokens / AUDIO_TOKENS_PER_SECOND,
        outputTokens: actualOutTokens,
      });

      // A truncated response used to fall through as {tasks: []}, so the user
      // lost an 8-minute brain-dump, saw "0 tasks found", and still paid.
      if (candidate?.finishReason === "MAX_TOKENS") {
        throw new HttpsError(
          "out-of-range",
          "AI_OUTPUT_TRUNCATED",
        );
      }

      const text = candidate?.content?.parts?.[0]?.text;
      if (!text) {
        logger.warn("Gemini returned no text", { finishReason: candidate?.finishReason });
        return { tasks: [] };
      }

      try {
        const parsed = JSON.parse(text) as { tasks?: unknown[] };
        return { tasks: parsed.tasks ?? [] };
      } catch {
        logger.error("Gemini returned unparseable JSON");
        throw new HttpsError("internal", "AI_OUTPUT_TRUNCATED");
      }
    } catch (e) {
      if (e instanceof HttpsError) throw e;
      await refund(uid, reservation);
      logger.error("Unexpected AI failure", e);
      throw new HttpsError("internal", "Something went wrong. Try again.");
    }
  },
);

// ---------------------------------------------------------------------------

function sanitizeRoutines(raw: unknown): Record<string, string> | undefined {
  if (!raw || typeof raw !== "object") return undefined;
  const out: Record<string, string> = {};
  for (const [k, v] of Object.entries(raw as Record<string, unknown>).slice(0, MAX_ROUTINES)) {
    out[clip(k, MAX_ROUTINE_KEY_CHARS)] = clip(v, MAX_ROUTINE_VAL_CHARS);
  }
  return Object.keys(out).length ? out : undefined;
}

function clampAudioSeconds(claimedMs: unknown, b64Chars: number): number {
  const rawBytes = (b64Chars * 3) / 4;
  // A lower bound: nothing we record exceeds 32 kB/s (uncompressed WAV).
  const floor = rawBytes / 32_000;
  const claimed = typeof claimedMs === "number" && claimedMs > 0 ? claimedMs / 1000 : 0;
  return Math.min(Math.max(claimed, floor), MAX_AUDIO_SECONDS);
}

function toHttps(e: QuotaError): HttpsError {
  const details = { code: e.code, retryAfterSeconds: e.retryAfterSeconds };
  switch (e.code) {
    case "QUOTA_EXCEEDED":
      return new HttpsError("resource-exhausted", "QUOTA_EXCEEDED", details);
    case "BURST_LIMIT":
      return new HttpsError("resource-exhausted", "BURST_LIMIT", details);
    case "SERVICE_BUDGET_EXCEEDED":
      return new HttpsError("unavailable", "RATE_LIMIT_EXCEEDED", details);
    case "DUPLICATE_REQUEST":
      return new HttpsError("already-exists", "DUPLICATE_REQUEST", details);
  }
}

interface GeminiResponse {
  candidates?: Array<{
    finishReason?: string;
    content?: { parts?: Array<{ text?: string }> };
  }>;
  usageMetadata?: {
    promptTokenCount?: number;
    candidatesTokenCount?: number;
    thoughtsTokenCount?: number;
    promptTokensDetails?: Array<{ modality?: string; tokenCount?: number }>;
  };
}
