import { auth } from "@/lib/auth/server";
import { consumeInvite, findInvite } from "@/lib/invites";

// Better Auth exposes a single fetch-style handler for every method, unlike the
// Neon Auth wrapper which returned an object of per-method handlers.
const handle = (request: Request) => auth.handler(request);

export const GET = handle;
export const PUT = handle;
export const DELETE = handle;
export const PATCH = handle;

/** Sign-up is invite-only: it needs a live invite token whose email matches the new account. */
export async function POST(request: Request) {
  if (!new URL(request.url).pathname.endsWith("/sign-up/email")) return handle(request);

  const body = (await request.clone().json().catch(() => ({}))) as { email?: string };
  const invite = await findInvite(request.headers.get("x-invite-token") ?? "");
  if (!invite || invite.email.toLowerCase() !== String(body.email ?? "").trim().toLowerCase()) {
    return Response.json(
      { code: "INVITE_REQUIRED", message: "Registration is by invitation only. Please ask Adept for a new invite link." },
      { status: 403 },
    );
  }
  const res = await handle(request);
  if (res.ok) await consumeInvite(invite);
  return res;
}
