import { NextResponse } from "next/server";
import type { NextRequest } from "next/server";
import { getSessionCookie } from "better-auth/cookies";

// Replaces Neon Auth's `auth.middleware({ loginUrl, publicRoutes })`.
//
// Signed-out visitors can browse the marketing site and book; everything else
// (Studio, client portal, file storage, ops endpoints) requires a session.
// Role checks (staff vs client) happen in the layouts and server actions.
//
// This only checks that a session cookie is present - it does no database work
// and imports no shared modules, per the proxy limitations. getViewer() does the
// real validation on every request that matters, so a forged or stale cookie
// gets no further than this redirect being skipped.

const LOGIN_URL = "/login";

/** Paths reachable without a session. Matched exactly, or as a path prefix. */
const PUBLIC_ROUTES = [
  "/about",
  "/bookkeeping",
  "/tax",
  "/payroll",
  "/services",
  "/testimonials",
  "/book",
  "/contact",
  "/ask",
  "/login",
  "/register",
  "/proposal",
  "/portal",
  "/adept-logo.png",
  "/logo-email.png",
  "/icon.png",
  "/robots.txt",
  "/sitemap.xml",
  "/manifest.webmanifest",
  "/opengraph-image",
  "/icon-192.png",
  "/icon-512.png",
  "/icon-maskable-512.png",
  "/apple-icon.png",
  "/api/cron",
  "/api/revalidate",
  // Better Auth's own endpoints must stay open, or sign-in could never complete.
  "/api/auth",
];

function isPublic(pathname: string) {
  if (pathname === "/") return true; // exact only: as a prefix it would match everything
  return PUBLIC_ROUTES.some((route) => pathname === route || pathname.startsWith(`${route}/`));
}

export default function proxy(request: NextRequest) {
  const { pathname } = request.nextUrl;
  if (isPublic(pathname)) return NextResponse.next();

  if (getSessionCookie(request)) return NextResponse.next();

  const login = new URL(LOGIN_URL, request.url);
  // Send people back where they were headed once they sign in.
  login.searchParams.set("next", pathname + request.nextUrl.search);
  return NextResponse.redirect(login);
}

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico).*)"],
};
