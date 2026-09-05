// Verifies Firebase Auth ID tokens without the Admin SDK.
//
// This replaces the old shared bearer token, which shipped inside every APK
// and was identical for every install. Now each request carries the caller's
// own short-lived ID token, so the endpoint knows *who* is asking and can
// meter them individually.
//
// One deliberate limitation: without the Admin SDK we cannot consult
// `tokensValidAfterTime`, so a stolen token stays valid until it expires (up
// to an hour) even if you disable the account. Accepted for now; the daily
// spend ceiling is the backstop.

const PROJECT_ID = "to-dolist-b51f5";

// Google publishes the token-signing keys in two formats. The x509 endpoint
// returns PEM certificates, which WebCrypto cannot import — `importKey`
// supports spki/pkcs8/raw/jwk and has no X.509 parser. This JWK endpoint
// serves the same keys in a form `importKey("jwk", ...)` accepts directly.
const JWKS_URL =
  "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com";

const ISSUER = `https://securetoken.google.com/${PROJECT_ID}`;
const CLOCK_SKEW_SEC = 60;

export type AuthErrorCode = "AUTH_REQUIRED" | "AUTH_EXPIRED" | "AUTH_INVALID";

export class AuthError extends Error {
  constructor(public code: AuthErrorCode, message: string) {
    super(message);
  }
}

export interface VerifiedUser {
  uid: string;
  isAnonymous: boolean;
  signInProvider: string;
  expSec: number;
}

interface JwksCache {
  keys: Map<string, CryptoKey>;
  expiresAtMs: number;
}

let jwksCache: JwksCache | null = null;
let jwksInFlight: Promise<JwksCache> | null = null;

function b64urlToBytes(s: string): Uint8Array {
  const pad = s.length % 4 === 0 ? "" : "=".repeat(4 - (s.length % 4));
  const b64 = s.replace(/-/g, "+").replace(/_/g, "/") + pad;
  const bin = atob(b64);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

function b64urlToJson(s: string): Record<string, unknown> {
  return JSON.parse(new TextDecoder().decode(b64urlToBytes(s)));
}

async function fetchJwks(): Promise<JwksCache> {
  const resp = await fetch(JWKS_URL);
  if (!resp.ok) throw new Error(`JWKS fetch failed: ${resp.status}`);
  const body = (await resp.json()) as { keys: JsonWebKey[] };

  const keys = new Map<string, CryptoKey>();
  for (const jwk of body.keys) {
    const kid = (jwk as { kid?: string }).kid;
    if (!kid) continue;
    // Import once and cache the CryptoKey — importKey is not free, and this
    // would otherwise run on every request.
    keys.set(
      kid,
      await crypto.subtle.importKey(
        "jwk",
        jwk,
        { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
        false,
        ["verify"],
      ),
    );
  }

  // Honour Google's own cache lifetime, minus a safety margin. Keys rotate
  // roughly daily.
  const cc = resp.headers.get("cache-control") ?? "";
  const maxAge = Number(/max-age=(\d+)/.exec(cc)?.[1] ?? 3600);
  return { keys, expiresAtMs: Date.now() + maxAge * 1000 - 300_000 };
}

async function getKey(kid: string, allowRefetch: boolean): Promise<CryptoKey> {
  if (!jwksCache || jwksCache.expiresAtMs < Date.now()) {
    // De-duplicate concurrent cold requests into one fetch.
    jwksInFlight ??= fetchJwks().finally(() => {
      jwksInFlight = null;
    });
    try {
      jwksCache = await jwksInFlight;
    } catch (e) {
      // Serve stale rather than taking the endpoint down over a Google blip.
      if (!jwksCache) throw e;
    }
  }

  const key = jwksCache!.keys.get(kid);
  if (key) return key;
  if (!allowRefetch) throw new AuthError("AUTH_INVALID", "Unknown signing key");

  // Key rotated since our last fetch.
  jwksCache = await fetchJwks();
  const retry = jwksCache.keys.get(kid);
  if (!retry) throw new AuthError("AUTH_INVALID", "Unknown signing key");
  return retry;
}

/**
 * Verifies an `Authorization: Bearer <firebase-id-token>` header.
 * Throws {@link AuthError}; never returns null.
 */
export async function verifyFirebaseIdToken(
  authorization: string | null,
): Promise<VerifiedUser> {
  if (!authorization || !/^bearer /i.test(authorization)) {
    throw new AuthError("AUTH_REQUIRED", "Missing bearer token");
  }
  const token = authorization.slice(7).trim();
  const parts = token.split(".");
  if (parts.length !== 3) {
    throw new AuthError("AUTH_REQUIRED", "Malformed token");
  }
  const [headerB64, payloadB64, sigB64] = parts;

  // Reject the algorithm before touching keys. This is what prevents
  // `alg: none` and HS256-with-the-public-key-as-secret confusion.
  const header = b64urlToJson(headerB64);
  if (header.alg !== "RS256" || header.typ !== "JWT") {
    throw new AuthError("AUTH_INVALID", "Unexpected token algorithm");
  }
  const kid = header.kid;
  if (typeof kid !== "string" || !kid) {
    throw new AuthError("AUTH_INVALID", "Missing key id");
  }

  const payload = b64urlToJson(payloadB64);
  const now = Math.floor(Date.now() / 1000);

  if (payload.aud !== PROJECT_ID) {
    throw new AuthError("AUTH_INVALID", "Wrong audience");
  }
  if (payload.iss !== ISSUER) {
    throw new AuthError("AUTH_INVALID", "Wrong issuer");
  }
  // Distinct code so the client knows to force-refresh and retry once.
  if (typeof payload.exp !== "number" || payload.exp <= now - CLOCK_SKEW_SEC) {
    throw new AuthError("AUTH_EXPIRED", "Token expired");
  }
  if (typeof payload.iat !== "number" || payload.iat > now + CLOCK_SKEW_SEC) {
    throw new AuthError("AUTH_INVALID", "Token issued in the future");
  }
  if (
    typeof payload.auth_time === "number" &&
    payload.auth_time > now + CLOCK_SKEW_SEC
  ) {
    throw new AuthError("AUTH_INVALID", "Implausible auth time");
  }
  const uid = payload.sub;
  if (typeof uid !== "string" || !uid || uid.length > 128) {
    throw new AuthError("AUTH_INVALID", "Missing subject");
  }

  const key = await getKey(kid, true);
  const ok = await crypto.subtle.verify(
    { name: "RSASSA-PKCS1-v1_5" },
    key,
    b64urlToBytes(sigB64),
    new TextEncoder().encode(`${headerB64}.${payloadB64}`),
  );
  if (!ok) throw new AuthError("AUTH_INVALID", "Bad signature");

  // Anonymous tokens carry no email claims and an empty identities map.
  // Requiring either is the classic way anonymous sign-in silently breaks —
  // and anonymous is a first-class sign-in path in this app.
  const fb = (payload.firebase ?? {}) as { sign_in_provider?: string };
  const signInProvider = fb.sign_in_provider ?? "unknown";

  return {
    uid,
    isAnonymous: signInProvider === "anonymous",
    signInProvider,
    expSec: payload.exp,
  };
}
