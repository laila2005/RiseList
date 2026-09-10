// RiseList — voice → tasks parser, powered by Google Gemini.
//
// Deploy as the val's main.ts, alongside auth.ts, quota.ts and prompts.ts.
//
// Env vars required:
//   GEMINI_API_KEY — the only secret. Nothing else is needed: callers
//                    authenticate with their own Firebase ID token, so the
//                    old shared APP_TOKEN (which shipped inside every APK)
//                    is gone. Delete it from the val's env vars.
//
// Routes:
//   POST /          parse audio or text into tasks, or reschedule
//   POST /quota     read the caller's remaining allowance (for the in-app meter)
//   POST /purge     erase the caller's usage counters (account deletion)

import { AuthError, verifyFirebaseIdToken } from "./auth.ts";
import {
  AUDIO_TOKENS_PER_SECOND,
  QuotaError,
  billableSeconds,
  estimateMicros,
  isKilled,
  readQuota,
  refund,
  reserve,
  safeLocalDay,
  settle,
  purgeUser,
  sweepIdempotency,
  type Tier,
} from "./quota.ts";
import {
  MODEL,
  PARSE_SCHEMA,
  RESCHEDULE_SCHEMA,
  parsePrompt,
  reschedulePrompt,
  type Ctx,
} from "./prompts.ts";

// --- input caps -------------------------------------------------------------
// These bound the cost of any single call. Several of these fields are
// interpolated straight into the system prompt, so they are also the
// prompt-injection surface. Truncate rather than reject.
const MAX_AUDIO_B64_CHARS = 9_000_000;
const MAX_AUDIO_SECONDS = 600;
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

const MAX_OUTPUT_TOKENS = { audio: 8192, reschedule: 4096, text: 4096 };
const DEFAULT_CATEGORIES = ["University", "Work", "Personal"];

const clip = (s: unknown, n: number): string =>
  typeof s === "string" ? s.slice(0, n) : "";

const estTokens = (chars: number) => Math.ceil(chars / 4);

function json(body: unknown, status = 200): Response {
  return Response.json(body, { status });
}

function sanitizeRoutines(raw: unknown): Record<string, string> | undefined {
  if (!raw || typeof raw !== "object") return undefined;
  const out: Record<string, string> = {};
  for (const [k, v] of Object.entries(raw as Record<string, unknown>).slice(0, MAX_ROUTINES)) {
    out[clip(k, MAX_ROUTINE_KEY_CHARS)] = clip(v, MAX_ROUTINE_VAL_CHARS);
  }
  return Object.keys(out).length ? out : undefined;
}

/**
 * Clamp the client's duration claim by a byte-derived floor, so "this 9 MB
 * clip is one second" is not sayable. Settlement afterwards uses Gemini's own
 * audio token count, which closes the gap entirely.
 */
function clampAudioSeconds(claimedMs: unknown, b64Chars: number): number {
  const rawBytes = (b64Chars * 3) / 4;
  const floor = rawBytes / 32_000; // nothing we record exceeds 32 kB/s
  const claimed = typeof claimedMs === "number" && claimedMs > 0 ? claimedMs / 1000 : 0;
  return Math.min(Math.max(claimed, floor), MAX_AUDIO_SECONDS);
}

export default async function (req: Request): Promise<Response> {
  if (req.method !== "POST") return json({ error: "Use POST" }, 405);

  // --- who is calling? ------------------------------------------------------
  let user;
  try {
    user = await verifyFirebaseIdToken(req.headers.get("authorization"));
  } catch (e) {
    if (e instanceof AuthError) {
      return json({ error: e.code, message: e.message }, 401);
    }
    return json({ error: "AUTH_INVALID" }, 401);
  }

  const tier: Tier = user.isAnonymous ? "anon" : "free";
  const url = new URL(req.url);

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    body = {};
  }

  // --- the in-app allowance meter ------------------------------------------
  if (url.pathname.endsWith("/quota")) {
    const q = await readQuota(user.uid, safeLocalDay(body.localDay), tier);
    return json(q);
  }

  // --- account deletion -----------------------------------------------------
  // The app deletes the user's Firestore documents and their sign-in itself,
  // but their usage counters live in this val's SQLite, outside Firestore, and
  // would survive an account deletion we tell users is complete. The uid comes
  // from the verified token, so a caller can only ever erase their own rows.
  if (url.pathname.endsWith("/purge")) {
    await purgeUser(user.uid);
    return json({ ok: true });
  }

  if (await isKilled()) {
    return json(
      { error: "SERVICE_BUDGET_EXCEEDED", message: "AI planning is paused." },
      503,
    );
  }

  const geminiKey = Deno.env.get("GEMINI_API_KEY");
  if (!geminiKey) return json({ error: "SERVER_MISCONFIGURED" }, 500);

  const requestId = clip(body.requestId, 64);
  if (!requestId) return json({ error: "INVALID_INPUT", message: "requestId required" }, 400);

  // Classify from the payload, never from a client-supplied label — a request
  // claiming to be a cheap "breakdown" while carrying 9 MB of audio must get
  // the audio caps.
  const audio = typeof body.audio === "string" ? body.audio : undefined;
  const transcript = clip(body.transcript, MAX_TRANSCRIPT_CHARS).trim();
  const isReschedule = body.action === "reschedule";
  const op = audio ? "audio" : isReschedule ? "reschedule" : "text";

  if (audio && audio.length > MAX_AUDIO_B64_CHARS) {
    return json(
      { error: "PAYLOAD_TOO_LARGE", message: "That recording is too long." },
      413,
    );
  }
  if (!audio && !transcript && !isReschedule) {
    return json({ error: "INVALID_INPUT", message: "Nothing to parse." }, 400);
  }

  const categories = Array.isArray(body.categories) && body.categories.length
    ? body.categories.slice(0, MAX_CATEGORIES).map((c) => clip(c, MAX_CATEGORY_CHARS))
    : DEFAULT_CATEGORIES;

  const rawCtx = (body.context ?? {}) as Record<string, unknown>;
  const ctx: Ctx = {
    name: clip(rawCtx.name, MAX_NAME_CHARS) || undefined,
    recentTitles: Array.isArray(rawCtx.recentTitles)
      ? rawCtx.recentTitles.slice(0, MAX_RECENT_TITLES).map((t) => clip(t, MAX_TITLE_CHARS))
      : undefined,
    routines: sanitizeRoutines(rawCtx.routines),
    planWeek: rawCtx.planWeek === true,
  };

  const nowIso = clip(body.now, 40) || new Date().toISOString();
  const tzOffset = typeof body.timezoneOffsetMinutes === "number"
    ? body.timezoneOffsetMinutes
    : 0;

  // --- build the Gemini request --------------------------------------------
  let systemInstruction: string;
  let userParts: unknown[];
  let responseSchema: unknown;

  if (isReschedule) {
    const tasks = Array.isArray(body.tasks) ? body.tasks.slice(0, MAX_RESCHEDULE_TASKS) : [];
    if (tasks.length === 0) return json({ tasks: [] });
    systemInstruction = reschedulePrompt(nowIso, tasks);
    userParts = [{ text: "Please reschedule my tasks." }];
    responseSchema = RESCHEDULE_SCHEMA;
  } else {
    systemInstruction = parsePrompt(categories, nowIso, tzOffset, ctx);
    responseSchema = PARSE_SCHEMA;
    userParts = audio
      ? [
          {
            text: "Here is my spoken brain-dump as an audio clip. Transcribe it (it may be English, Arabic, or a natural mix) and turn it into the task list following the rules.",
          },
          {
            inline_data: {
              mime_type: clip(body.audioMimeType, 40) || "audio/aac",
              data: audio,
            },
          },
        ]
      : [{ text: transcript }];
  }

  const maxOutputTokens = MAX_OUTPUT_TOKENS[op];

  // --- reserve before spending ---------------------------------------------
  const audioSeconds = audio ? clampAudioSeconds(body.audioDurationMs, audio.length) : 0;
  const promptTokens = estTokens(systemInstruction.length + transcript.length);
  const seconds = billableSeconds(audioSeconds, promptTokens);
  const micros = estimateMicros({
    audioSeconds,
    textTokens: promptTokens,
    outputTokens: maxOutputTokens, // pessimistic on purpose
  });

  let reservation;
  try {
    reservation = await reserve({
      uid: user.uid,
      tier,
      requestId,
      localDay: safeLocalDay(body.localDay),
      seconds,
      micros,
      unlimited: false,
    });
  } catch (e) {
    if (e instanceof QuotaError) {
      const status = e.code === "SERVICE_BUDGET_EXCEEDED"
        ? 503
        : e.code === "DUPLICATE_REQUEST"
          ? 409
          : 429;
      return json(
        { error: e.code, message: e.message, retryAfterSeconds: e.retryAfterSeconds },
        status,
      );
    }
    throw e;
  }

  // --- call Gemini ----------------------------------------------------------
  try {
    const resp = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          // Header rather than ?key= — keeps the key out of URLs and logs.
          "x-goog-api-key": geminiKey,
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
            // generated and billed as output on EVERY call — invisibly, and
            // pointlessly for temperature-0.2 structured extraction.
            thinkingConfig: { thinkingBudget: 0 },
          },
        }),
      },
    );

    if (!resp.ok) {
      await refund(reservation);
      const detail = await resp.text();
      if (resp.status === 429) {
        return json({ error: "RATE_LIMIT_EXCEEDED" }, 503);
      }
      return json({ error: "UPSTREAM_ERROR", status: resp.status, detail: detail.slice(0, 300) }, 502);
    }

    const gemini = await resp.json();
    const candidate = gemini?.candidates?.[0];
    const usage = gemini?.usageMetadata ?? {};

    // Settle from ground truth rather than the estimate.
    const actualAudioTokens = (usage.promptTokensDetails ?? []).find(
      (d: { modality?: string }) => d.modality === "AUDIO",
    )?.tokenCount ?? 0;
    const actualTextTokens = Math.max(0, (usage.promptTokenCount ?? 0) - actualAudioTokens);
    const actualOutTokens = (usage.candidatesTokenCount ?? 0) + (usage.thoughtsTokenCount ?? 0);
    const actualAudioSeconds = actualAudioTokens / AUDIO_TOKENS_PER_SECOND;

    await settle(reservation, {
      micros: estimateMicros({
        audioSeconds: actualAudioSeconds,
        textTokens: actualTextTokens,
        outputTokens: actualOutTokens,
      }),
      audioSeconds: actualAudioSeconds,
    });

    // Truncation used to fall through as {tasks: []}, so a user lost an
    // 8-minute brain-dump, was told "0 tasks found", and still paid.
    if (candidate?.finishReason === "MAX_TOKENS") {
      return json(
        {
          error: "AI_OUTPUT_TRUNCATED",
          message: "That was a lot at once — try splitting it into two recordings.",
        },
        422,
      );
    }

    const text: string | undefined = candidate?.content?.parts?.[0]?.text;
    if (!text) return json({ tasks: [] });

    try {
      const parsed = JSON.parse(text);
      // Best-effort housekeeping; never block the response on it.
      sweepIdempotency().catch(() => {});
      return json({ tasks: parsed.tasks ?? [] });
    } catch {
      return json({ error: "AI_OUTPUT_TRUNCATED" }, 422);
    }
  } catch (e) {
    await refund(reservation);
    return json({ error: "UPSTREAM_ERROR", message: String(e).slice(0, 200) }, 502);
  }
}
