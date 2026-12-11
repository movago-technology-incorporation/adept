import "server-only";
import { Pool } from "pg";
import { betterAuth } from "better-auth";
import { admin, emailOTP, jwt, organization } from "better-auth/plugins";
import { nextCookies } from "better-auth/next-js";
import { sendMail } from "../email";

// Self-hosted Better Auth, replacing Neon Auth (which was Managed Better Auth).
// The settings below mirror what Neon had stored in neon_auth.project_config, so
// behaviour is unchanged: email+password, OTP codes, no forced verification at
// sign-in, and the organization/admin/jwt plugins.
//
// Tables stay in the `neon_auth` schema. That is deliberate: the app's SQL refers
// to neon_auth."user" in a dozen places, and keeping the schema name means the
// migrated rows and all existing queries work untouched. Better Auth emits
// unqualified table names, so the pool pins search_path to that schema.
//
// Everything is built on FIRST USE, never at module load. That keeps `next build`
// free of any environment requirement - no placeholders, no secrets in the image.
// Real values are supplied at runtime from the env file.

// Inferred from build() so the narrowed plugin/option types survive; annotating
// this as ReturnType<typeof betterAuth> widens it to Auth<BetterAuthOptions>
// and stops assigning.
type AuthInstance = ReturnType<typeof build>;

let instance: AuthInstance | undefined;
let authPool: Pool | undefined;

function otpEmail(otp: string, type: string) {
  const purpose =
    type === "forget-password"
      ? "reset your password"
      : type === "email-verification"
        ? "confirm your email address"
        : "sign in";
  return {
    subject: `Your Adept verification code: ${otp}`,
    text: `Use this code to ${purpose}: ${otp}\n\nIt expires in 10 minutes. If you didn't request it, ignore this email.`,
    html:
      `<p>Use this code to ${purpose}:</p>` +
      `<p style="font-size:28px;font-weight:700;letter-spacing:4px">${otp}</p>` +
      `<p>It expires in 10 minutes. If you didn't request it, you can ignore this email.</p>`,
  };
}

function build() {
  const databaseUrl = process.env.DATABASE_URL;
  if (!databaseUrl) throw new Error("DATABASE_URL is not configured");

  const secret = process.env.BETTER_AUTH_SECRET;
  if (!secret || secret.length < 32) {
    throw new Error("BETTER_AUTH_SECRET (32+ characters) is not configured");
  }

  const appUrl = process.env.APP_URL;
  if (!appUrl) throw new Error("APP_URL is not configured");

  authPool = new Pool({
    connectionString: databaseUrl,
    // Better Auth queries `user`, `session`, ... unqualified; resolve them to neon_auth.
    options: "-c search_path=neon_auth",
    max: Number(process.env.PGPOOL_AUTH_MAX ?? 5),
    idleTimeoutMillis: 30_000,
    connectionTimeoutMillis: 10_000,
    ...(process.env.PGSSL === "require" ? { ssl: { rejectUnauthorized: false } } : {}),
  });
  authPool.on("error", (err) => console.error("auth pg pool error:", err.message));

  // Extra origins (e.g. a staging host) can be added without a code change.
  const extraOrigins = (process.env.AUTH_TRUSTED_ORIGINS ?? "")
    .split(",")
    .map((s) => s.trim())
    .filter(Boolean);

  return betterAuth({
    appName: "Adept Bookkeeping Services",
    baseURL: appUrl,
    basePath: "/api/auth",
    secret,
    database: authPool,

    // Postgres owns id generation: every neon_auth table defaults to
    // gen_random_uuid() and the id columns are uuid, not Better Auth's text ids.
    advanced: {
      database: { generateId: false },
      // Traffic arrives Cloudflare Tunnel -> nginx -> app, so the socket peer is
      // always a container address. Without this, Better Auth cannot resolve a
      // client IP and rate limiting degrades to ONE shared bucket per path -
      // meaning a single abusive client could lock out every real one.
      // CF-Connecting-IP is set by Cloudflare; nginx forwards X-Forwarded-For.
      ipAddress: {
        ipAddressHeaders: ["cf-connecting-ip", "x-forwarded-for"],
      },
    },

    emailAndPassword: {
      enabled: true,
      disableSignUp: false,
      // Matches Neon: accounts are usable before verification; the app's own
      // /verify flow (account_verifications) gates access via getViewer().
      requireEmailVerification: false,
    },

    trustedOrigins: [appUrl, ...extraOrigins],

    plugins: [
      emailOTP({
        otpLength: 6,
        expiresIn: 600,
        async sendVerificationOTP({ email, otp, type }) {
          const { subject, text, html } = otpEmail(otp, type);
          await sendMail({ kind: `auth-otp-${type}`, to: email, subject, html, text });
        },
      }),
      organization({
        creatorRole: "owner",
        membershipLimit: 100,
        organizationLimit: 10,
      }),
      admin(),
      jwt(),
      // Must stay last: it lets server actions write the session cookie.
      nextCookies(),
    ],
  });
}

function getAuth(): AuthInstance {
  return (instance ??= build());
}

/** Lazy facade so nothing is constructed (and no env is read) until a request arrives. */
export const auth = {
  handler: (request: Request) => getAuth().handler(request),
  get api() {
    return getAuth().api;
  },
};

/**
 * Current session, or null. Kept as a helper so callers don't each have to pass
 * request headers (the Neon Auth client exposed `auth.getSession()` directly).
 */
export async function getSession() {
  const { headers } = await import("next/headers");
  return getAuth().api.getSession({ headers: await headers() });
}
