// Spend controls: per-user quota, a global daily circuit breaker, burst
// limiting and request idempotency.
//
// Everything is metered in AUDIO SECONDS rather than call count, because
// Gemini bills audio by duration (~32 tokens/sec) — so counting calls let an
// 8-minute note cost 4x a 2-minute one for the same credit.
//
// The pattern is reserve-then-settle: before calling Gemini we pessimistically
// reserve the worst-case cost, and afterwards we settle against the token
// counts Gemini actually reports. Reserving up front is what makes the breaker
// safe when several requests are in flight at once.

import { getFirestore, FieldValue, Timestamp } from "firebase-admin/firestore";
import { AUDIO_TOKENS_PER_SECOND } from "./prompts.js";

/** Micro-dollars per token, per the Gemini 2.5 Flash price list. */
const MICROS_PER_AUDIO_TOKEN = 1.0; // $1.00 / 1M
const MICROS_PER_TEXT_TOKEN = 0.3; // $0.30 / 1M
const MICROS_PER_OUTPUT_TOKEN = 2.5; // $2.50 / 1M

/** Daily ceiling across ALL users. Launch insurance; raise with revenue. */
const DAILY_BUDGET_MICROS = 3_000_000; // $3.00/day

export type Tier = "anon" | "free" | "pro";

/** Daily allowance in billable seconds. */
export const TIER_SECONDS: Record<Tier, number> = {
  anon: 180, // 3 min — enough to feel the magic, not enough to farm
  free: 600, // 10 min
  pro: 3600, // 1 hour
};

const MAX_CALLS_PER_MINUTE: Record<"heavy" | "light", number> = {
  heavy: 4, // audio parse, reschedule
  light: 10, // quick-add, break-it-down
};

export type QuotaCode =
  | "QUOTA_EXCEEDED"
  | "BURST_LIMIT"
  | "SERVICE_BUDGET_EXCEEDED"
  | "DUPLICATE_REQUEST";

export class QuotaError extends Error {
  constructor(
    public code: QuotaCode,
    message: string,
    public retryAfterSeconds?: number,
  ) {
    super(message);
  }
}

export interface Reservation {
  micros: number;
  seconds: number;
  localDay: string;
  utcDay: string;
}

const db = () => getFirestore();

export function utcDay(now = new Date()): string {
  return now.toISOString().slice(0, 10);
}

// --- emergency kill switch ---------------------------------------------------
// Set `killSwitch: true` on the `ops/aiConfig` document in the Firebase console
// to stop ALL AI spend within a minute, without a redeploy. Users get the same
// friendly "at its daily limit" message the circuit breaker produces; the rest
// of the app keeps working.
let killCache: { value: boolean; at: number } | null = null;
const KILL_TTL_MS = 60_000;

export async function isKilled(): Promise<boolean> {
  const now = Date.now();
  if (killCache && now - killCache.at < KILL_TTL_MS) return killCache.value;
  try {
    const snap = await db().doc("ops/aiConfig").get();
    const value = snap.data()?.killSwitch === true;
    killCache = { value, at: now };
    return value;
  } catch {
    // Fall back to the last known value rather than failing either way on a
    // transient Firestore error: a blip should neither take AI offline nor
    // silently re-enable spending you deliberately stopped.
    return killCache?.value ?? false;
  }
}

/**
 * The client sends its local date so quota rolls over at the user's midnight,
 * not UTC. Clamp it to +/-1 day of UTC today — an unclamped value lets a
 * modified client claim "2099-01-01" and get infinite fresh quota.
 */
export function safeLocalDay(claimed: unknown, now = new Date()): string {
  const today = utcDay(now);
  if (typeof claimed !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(claimed)) {
    return today;
  }
  const claimedMs = Date.parse(`${claimed}T00:00:00Z`);
  if (Number.isNaN(claimedMs)) return today;
  const deltaDays = Math.abs(claimedMs - Date.parse(`${today}T00:00:00Z`)) / 86_400_000;
  return deltaDays <= 1 ? claimed : today;
}

export function estimateMicros(opts: {
  audioSeconds: number;
  textTokens: number;
  outputTokens: number;
}): number {
  return Math.ceil(
    opts.audioSeconds * AUDIO_TOKENS_PER_SECOND * MICROS_PER_AUDIO_TOKEN +
      opts.textTokens * MICROS_PER_TEXT_TOKEN +
      opts.outputTokens * MICROS_PER_OUTPUT_TOKEN,
  );
}

/**
 * Text-only calls are charged a seconds-equivalent so one unit covers every
 * entry point. A quick-add line costs ~1s; a 150-task reschedule payload
 * correctly costs a few minutes.
 */
export function billableSeconds(audioSeconds: number, textTokens: number): number {
  return Math.ceil(audioSeconds + textTokens / AUDIO_TOKENS_PER_SECOND);
}

/**
 * Atomically checks idempotency, burst, per-user quota and the global breaker,
 * then reserves against all of them. Throws {@link QuotaError} on refusal
 * without writing anything.
 */
export async function reserve(opts: {
  uid: string;
  tier: Tier;
  weight: "heavy" | "light";
  requestId: string;
  localDay: string;
  seconds: number;
  micros: number;
  unlimited: boolean;
}): Promise<Reservation> {
  const now = new Date();
  const day = utcDay(now);
  const minute = Math.floor(now.getTime() / 60_000);

  const quotaRef = db().doc(`users/${opts.uid}/aiQuota/${opts.localDay}`);
  const spendRef = db().doc(`ops/aiSpend/days/${day}`);
  const burstRef = db().doc(`ops/rate/buckets/${opts.uid}_${minute}`);
  const idemRef = db().doc(`ops/idem/keys/${opts.requestId}`);

  await db().runTransaction(async (tx) => {
    const [idemSnap, quotaSnap, spendSnap, burstSnap] = await Promise.all([
      tx.get(idemRef),
      tx.get(quotaRef),
      tx.get(spendRef),
      tx.get(burstRef),
    ]);

    if (idemSnap.exists) {
      throw new QuotaError(
        "DUPLICATE_REQUEST",
        "This request was already processed.",
      );
    }

    const calls = (burstSnap.data()?.calls as number | undefined) ?? 0;
    if (calls >= MAX_CALLS_PER_MINUTE[opts.weight]) {
      throw new QuotaError(
        "BURST_LIMIT",
        "Too many requests in a short time.",
        60 - (Math.floor(now.getTime() / 1000) % 60),
      );
    }

    // The global breaker counts settled spend plus everything in flight, which
    // is what makes it safe under concurrency.
    const settled = (spendSnap.data()?.estCostMicros as number | undefined) ?? 0;
    const reserved = (spendSnap.data()?.reservedMicros as number | undefined) ?? 0;
    if (settled + reserved + opts.micros > DAILY_BUDGET_MICROS) {
      throw new QuotaError(
        "SERVICE_BUDGET_EXCEEDED",
        "Daily service budget reached.",
        secondsUntilUtcMidnight(now),
      );
    }

    if (!opts.unlimited) {
      const used = (quotaSnap.data()?.billableSeconds as number | undefined) ?? 0;
      const limit = TIER_SECONDS[opts.tier];
      if (used + opts.seconds > limit) {
        throw new QuotaError(
          "QUOTA_EXCEEDED",
          "Daily AI allowance used up.",
          secondsUntilUtcMidnight(now),
        );
      }
    }

    tx.set(
      idemRef,
      { at: FieldValue.serverTimestamp(), expiresAt: expiry(now, 10) },
      { merge: true },
    );
    tx.set(
      burstRef,
      { calls: FieldValue.increment(1), expiresAt: expiry(now, 10) },
      { merge: true },
    );
    tx.set(
      spendRef,
      {
        day,
        reservedMicros: FieldValue.increment(opts.micros),
        calls: FieldValue.increment(1),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    tx.set(
      quotaRef,
      {
        day: opts.localDay,
        tier: opts.tier,
        billableSeconds: FieldValue.increment(opts.unlimited ? 0 : opts.seconds),
        calls: FieldValue.increment(1),
        lastCallAtMs: now.getTime(),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
  });

  return { micros: opts.micros, seconds: opts.seconds, localDay: opts.localDay, utcDay: day };
}

/**
 * Replaces the reservation with what Gemini actually charged. Called on
 * success; {@link refund} is the failure counterpart.
 */
export async function settle(opts: {
  uid: string;
  reservation: Reservation;
  actualMicros: number;
  actualAudioSeconds: number;
  outputTokens: number;
}): Promise<void> {
  const spendRef = db().doc(`ops/aiSpend/days/${opts.reservation.utcDay}`);
  const quotaRef = db().doc(`users/${opts.uid}/aiQuota/${opts.reservation.localDay}`);

  await Promise.all([
    spendRef.set(
      {
        estCostMicros: FieldValue.increment(opts.actualMicros),
        reservedMicros: FieldValue.increment(-opts.reservation.micros),
        audioSeconds: FieldValue.increment(Math.round(opts.actualAudioSeconds)),
        outputTokens: FieldValue.increment(opts.outputTokens),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    ),
    quotaRef.set(
      {
        audioSeconds: FieldValue.increment(Math.round(opts.actualAudioSeconds)),
        outputTokens: FieldValue.increment(opts.outputTokens),
        estCostMicros: FieldValue.increment(opts.actualMicros),
      },
      { merge: true },
    ),
  ]);
}

/** Undoes a reservation when the upstream call failed, so nothing is charged. */
export async function refund(uid: string, r: Reservation): Promise<void> {
  const spendRef = db().doc(`ops/aiSpend/days/${r.utcDay}`);
  const quotaRef = db().doc(`users/${uid}/aiQuota/${r.localDay}`);
  await Promise.all([
    spendRef.set(
      { reservedMicros: FieldValue.increment(-r.micros) },
      { merge: true },
    ),
    quotaRef.set(
      { billableSeconds: FieldValue.increment(-r.seconds) },
      { merge: true },
    ),
  ]);
}

function expiry(now: Date, minutes: number): Timestamp {
  return Timestamp.fromMillis(now.getTime() + minutes * 60_000);
}

function secondsUntilUtcMidnight(now: Date): number {
  const midnight = Date.UTC(
    now.getUTCFullYear(),
    now.getUTCMonth(),
    now.getUTCDate() + 1,
  );
  return Math.ceil((midnight - now.getTime()) / 1000);
}
