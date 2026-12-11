"use client";

import { createAuthClient } from "better-auth/react";
import { adminClient, emailOTPClient, organizationClient } from "better-auth/client/plugins";

// Self-hosted Better Auth client, replacing @neon/auth/next.
// The plugin list mirrors the server so the call shapes used across the app stay
// identical: signIn.email, signUp.email, signOut, emailOtp.sendVerificationOtp
// and emailOtp.resetPassword.
export const authClient = createAuthClient({
  // Same origin as the app; the route handler lives at /api/auth/[...path].
  basePath: "/api/auth",
  plugins: [emailOTPClient(), organizationClient(), adminClient()],
});
