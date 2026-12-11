import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  // Emits .next/standalone: a self-contained server with only the traced
  // runtime files, so the Docker image needs no node_modules install.
  output: "standalone",
  cacheComponents: true,
  // PDF rendering runs in Node on the server; keep it out of the bundle.
  serverExternalPackages: ["@react-pdf/renderer"],
  partialPrefetching: true,
  experimental: {
    agentUpgrade: "security",
  },
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
