// Spend controls backed by Val Town's own SQLite.
//
// Why not Firestore: writing there from Deno needs a downloadable
// service-account private key in an environment variable, granting write
// access to every user's data. The whole point of this work is to stop
// shipping secrets, so trading one for a worse one made no sense. Val Town's
// SQLite is free, local to this val, and needs no credential at all.
//
// Everything is metered in AUDIO SECONDS rather than call count, because
// Gemini bills audio by duration (~32 tokens/sec) — counting calls let one
// 8-minute note cost four times a 2-minute one for the same credit.

import { sqlite } from "https://esm.town/v/std/sqlite/main.ts";

const MICROS_PER_AUDIO_TOKEN = 1.0; // $1.00 / 1M
const MICROS_PER_TEXT_TOKEN = 0.3; // $0.30 / 1M
const MICROS_PER_OUTPUT_TOKEN = 2.5; // $2.50 / 1M
export const AUDIO_TOKENS_PER_SECOND = 32;

/** Ceiling across ALL users, per UTC day. Launch insurance. */
const DAILY_BUDGET_MICROS = 3_000_000; // $3.00

/** Minimum gap between calls from one user. */
const MIN_INTERVAL_MS = 3_000;

export type Tier = "anon" | "free" | "pro";

export const TIER_SECONDS: Record<Tier, number> = {
  anon: 180, // 3 min — enough to feel it, not enough to farm
  free: 600, // 10 min
  pro: 3600, // 1 hour
};

export type QuotaCode =
  | "QUOTA_EXCEEDED"
  | "BURST_LIMIT"
  | "SERVICE_BUDGET_EXCEEDED"
  | "DUPLICATE_REQUEST"
  | "KILL_SWITCH";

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
  uid: string;
  day: string;
  utcDay: string;
  seconds: number;
  micros: number;
}

let schemaReady: Promise<void> | null = null;

function ensureSchema(): Promise<void> {
  schemaReady ??= (async () => {
    await sqlite.batch([
      { sql: `CREATE TABLE IF NOT EXISTS ai_quota (
         uid TEXT NOT NULL,
         day TEXT NOT NULL,
         billable_seconds INTEGER NOT NULL DEFAULT 0,
         audio_seconds INTEGER NOT NULL DEFAULT 0,
         calls INTEGER NOT NULL DEFAULT 0,
         est_cost_micros INTEGER NOT NULL DEFAULT 0,
         last_call_ms INTEGER NOT NULL DEFAULT 0,
         PRIMARY KEY (uid, day)
       )`, args: [] },
      { sql: `CREATE TABLE IF NOT EXISTS ai_spend (
         day TEXT PRIMARY KEY,
         est_cost_micros INTEGER NOT NULL DEFAULT 0,
         reserved_micros INTEGER NOT NULL DEFAULT 0,
         calls INTEGER NOT NULL DEFAULT 0
       )`, args: [] },
      { sql: `CREATE TABLE IF NOT EXISTS ai_idem (
         request_id TEXT PRIMARY KEY,
         at_ms INTEGER NOT NULL
       )`, args: [] },
      { sql: `CREATE TABLE IF NOT EXISTS ai_config (
         k TEXT PRIMARY KEY,
         v TEXT NOT NULL
       )`, args: [] },
    ]);
  })();
  return schemaReady;
}

export function utcDay(now = new Date()): string {
  return now.toISOString().slice(0, 10);
}

/**
 * The client sends its local date so quota rolls over at the user's midnight.
 * Clamp it to +/-1 day of UTC today — unclamped, a modified client can claim
 * "2099-01-01" and hand itself unlimited fresh quota.
 */
export function safeLocalDay(claimed: unknown, now = new Date()): string {
  const today = utcDay(now);
  if (typeof claimed !== "string" || !/^\d{4}-\d{2}-\d{2}$/.test(claimed)) {
    return today;
  }
  const ms = Date.parse(`${claimed}T00:00:00Z`);
  if (Number.isNaN(ms)) return today;
  const delta = Math.abs(ms - Date.parse(`${today}T00:00:00Z`)) / 86_400_000;
  return delta <= 1 ? claimed : today;
}

export function estimateMicros(o: {
  audioSeconds: number;
  textTokens: number;
  outputTokens: number;
}): number {
  return Math.ceil(
    o.audioSeconds * AUDIO_TOKENS_PER_SECOND * MICROS_PER_AUDIO_TOKEN +
      o.textTokens * MICROS_PER_TEXT_TOKEN +
      o.outputTokens * MICROS_PER_OUTPUT_TOKEN,
  );
}

/** Text-only calls are charged a seconds-equivalent so one unit covers all. */
export function billableSeconds(audioSeconds: number, textTokens: number) {
  return Math.ceil(audioSeconds + textTokens / AUDIO_TOKENS_PER_SECOND);
}

/**
 * Emergency stop. Set it with:
 *   INSERT OR REPLACE INTO ai_config (k, v) VALUES ('kill_switch', 'on');
 * All AI spend halts within a minute, with no redeploy.
 */
let killCache: { value: boolean; at: number } | null = null;
export async function isKilled(): Promise<boolean> {
  if (killCache && Date.now() - killCache.at < 60_000) return killCache.value;
  try {
    await ensureSchema();
    const r = await sqlite.execute({
      sql: "SELECT v FROM ai_config WHERE k = 'kill_switch'",
      args: [],
    });
    const value = r.rows.length > 0 && String(r.rows[0].v) === "on";
    killCache = { value, at: Date.now() };
    return value;
  } catch {
    // Fall back to the last known value: a storage blip should neither take
    // AI offline nor silently re-enable spending you deliberately stopped.
    return killCache?.value ?? false;
  }
}

function secondsUntilUtcMidnight(now: Date): number {
  const midnight = Date.UTC(
    now.getUTCFullYear(),
    now.getUTCMonth(),
    now.getUTCDate() + 1,
  );
  return Math.ceil((midnight - now.getTime()) / 1000);
}

/**
 * Reserves the pessimistic worst-case cost before calling Gemini, so several
 * in-flight requests can't collectively blow the daily ceiling. Throws
 * {@link QuotaError} without charging anything if any limit is hit.
 */
export async function reserve(o: {
  uid: string;
  tier: Tier;
  requestId: string;
  localDay: string;
  seconds: number;
  micros: number;
  unlimited: boolean;
}): Promise<Reservation> {
  await ensureSchema();
  const now = new Date();
  const day = utcDay(now);
  const nowMs = now.getTime();

  // Idempotency: the client keeps one request id across its retries, so a
  // timed-out-but-successful call is never billed twice.
  const idem = await sqlite.execute({
    sql: "INSERT OR IGNORE INTO ai_idem (request_id, at_ms) VALUES (?, ?)",
    args: [o.requestId, nowMs],
  });
  if ((idem.rowsAffected ?? 0) === 0) {
    throw new QuotaError("DUPLICATE_REQUEST", "Already processed");
  }

  const existing = await sqlite.execute({
    sql: "SELECT billable_seconds, last_call_ms FROM ai_quota WHERE uid = ? AND day = ?",
    args: [o.uid, o.localDay],
  });
  const used = Number(existing.rows[0]?.billable_seconds ?? 0);
  const lastCall = Number(existing.rows[0]?.last_call_ms ?? 0);

  if (nowMs - lastCall < MIN_INTERVAL_MS) {
    throw new QuotaError(
      "BURST_LIMIT",
      "Too many requests in a short time",
      Math.ceil((MIN_INTERVAL_MS - (nowMs - lastCall)) / 1000),
    );
  }

  if (!o.unlimited && used + o.seconds > TIER_SECONDS[o.tier]) {
    throw new QuotaError(
      "QUOTA_EXCEEDED",
      "Daily AI allowance used up",
      secondsUntilUtcMidnight(now),
    );
  }

  // Settled spend plus everything currently in flight — that sum is what
  // makes the ceiling safe under concurrency.
  const spend = await sqlite.execute({
    sql: "SELECT est_cost_micros, reserved_micros FROM ai_spend WHERE day = ?",
    args: [day],
  });
  const settled = Number(spend.rows[0]?.est_cost_micros ?? 0);
  const reserved = Number(spend.rows[0]?.reserved_micros ?? 0);
  if (settled + reserved + o.micros > DAILY_BUDGET_MICROS) {
    throw new QuotaError(
      "SERVICE_BUDGET_EXCEEDED",
      "Daily service budget reached",
      secondsUntilUtcMidnight(now),
    );
  }

  await sqlite.batch([
    {
      sql: `INSERT INTO ai_quota (uid, day, billable_seconds, calls, last_call_ms)
            VALUES (?, ?, ?, 1, ?)
            ON CONFLICT(uid, day) DO UPDATE SET
              billable_seconds = billable_seconds + excluded.billable_seconds,
              calls = calls + 1,
              last_call_ms = excluded.last_call_ms`,
      args: [o.uid, o.localDay, o.unlimited ? 0 : o.seconds, nowMs],
    },
    {
      sql: `INSERT INTO ai_spend (day, reserved_micros, calls)
            VALUES (?, ?, 1)
            ON CONFLICT(day) DO UPDATE SET
              reserved_micros = reserved_micros + excluded.reserved_micros,
              calls = calls + 1`,
      args: [day, o.micros],
    },
  ]);

  return {
    uid: o.uid,
    day: o.localDay,
    utcDay: day,
    seconds: o.seconds,
    micros: o.micros,
  };
}

/** Replaces the reservation with what Gemini actually charged. */
export async function settle(
  r: Reservation,
  actual: { micros: number; audioSeconds: number },
): Promise<void> {
  await sqlite.batch([
    {
      sql: `UPDATE ai_spend
            SET est_cost_micros = est_cost_micros + ?,
                reserved_micros = MAX(0, reserved_micros - ?)
            WHERE day = ?`,
      args: [actual.micros, r.micros, r.utcDay],
    },
    {
      sql: `UPDATE ai_quota
            SET audio_seconds = audio_seconds + ?,
                est_cost_micros = est_cost_micros + ?
            WHERE uid = ? AND day = ?`,
      args: [Math.round(actual.audioSeconds), actual.micros, r.uid, r.day],
    },
  ]);
}

/** Undoes a reservation when the call failed, so nothing is charged. */
export async function refund(r: Reservation): Promise<void> {
  await sqlite.batch([
    {
      sql: "UPDATE ai_spend SET reserved_micros = MAX(0, reserved_micros - ?) WHERE day = ?",
      args: [r.micros, r.utcDay],
    },
    {
      sql: `UPDATE ai_quota SET billable_seconds = MAX(0, billable_seconds - ?)
            WHERE uid = ? AND day = ?`,
      args: [r.seconds, r.uid, r.day],
    },
  ]);
}

/** Powers the in-app "time left today" meter. */
export async function readQuota(
  uid: string,
  day: string,
  tier: Tier,
): Promise<{ usedSeconds: number; limitSeconds: number }> {
  await ensureSchema();
  const r = await sqlite.execute({
    sql: "SELECT billable_seconds FROM ai_quota WHERE uid = ? AND day = ?",
    args: [uid, day],
  });
  return {
    usedSeconds: Number(r.rows[0]?.billable_seconds ?? 0),
    limitSeconds: TIER_SECONDS[tier],
  };
}

/**
 * Housekeeping. Idempotency keys are only useful for a few minutes.
 *
 * Quota and spend rows are pruned on the same pass. The published privacy
 * policy says usage counters are kept "for up to 30 days"; nothing was
 * deleting them, so that claim was not true. A counter is (uid, day,
 * seconds) — small, but still keyed to a person, and we have no reason to
 * hold one past the window we told users about.
 */
const RETENTION_DAYS = 30;

export async function sweepIdempotency(): Promise<void> {
  const cutoff = utcDay(new Date(Date.now() - RETENTION_DAYS * 86_400_000));
  await sqlite.batch([
    {
      sql: "DELETE FROM ai_idem WHERE at_ms < ?",
      args: [Date.now() - 15 * 60_000],
    },
    // `day` is YYYY-MM-DD, so a string comparison is a date comparison.
    { sql: "DELETE FROM ai_quota WHERE day < ?", args: [cutoff] },
    { sql: "DELETE FROM ai_spend WHERE day < ?", args: [cutoff] },
  ]);
}

/**
 * Erases every counter belonging to one user. Called when they delete their
 * account: the client wipes its Firestore documents and its sign-in, but the
 * quota rows live here, outside Firestore, and would otherwise survive the
 * deletion the app promises is complete.
 *
 * Deliberately not gated on the row existing — a user who never used the
 * voice feature has nothing to erase, and that is a success, not an error.
 */
export async function purgeUser(uid: string): Promise<void> {
  await ensureSchema();
  await sqlite.execute({
    sql: "DELETE FROM ai_quota WHERE uid = ?",
    args: [uid],
  });
}
