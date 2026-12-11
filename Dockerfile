# Adept Bookkeeping Services - production image.
# Multi-stage: deps -> builder -> runner. The runner carries only the traced
# standalone output, so there is no node_modules install at runtime.
# Next 16.4.6 requires Node >=20.9.
#
# No environment values appear in this file and none are baked into the image.
# `next build` prerenders routes that read Postgres and Cal.com, so the builder
# needs the real values - they arrive through a BuildKit secret mount, which is
# visible only for the duration of that RUN and never written to a layer.
# Build it with deploy/build.sh, which supplies the secret and the network.

# ---------- deps ----------
FROM node:24-alpine AS deps
# sharp (next/image optimisation) needs glibc shims on Alpine.
RUN apk add --no-cache libc6-compat
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

# ---------- builder ----------
FROM node:24-alpine AS builder
RUN apk add --no-cache libc6-compat
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# The secret is a shell-quoted file of `export KEY='value'` lines.
RUN --mount=type=secret,id=buildenv \
    set -a && . /run/secrets/buildenv && set +a && npm run build

# ---------- runner ----------
FROM node:24-alpine AS runner
RUN apk add --no-cache libc6-compat
WORKDIR /app

ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    PORT=3000 \
    HOSTNAME=0.0.0.0

# Run unprivileged. node:alpine already ships uid/gid 1000 as `node`.
# standalone/server.js does not serve public/ or .next/static by itself, so both
# are copied in alongside it (per the Next self-hosting docs).
COPY --from=builder --chown=node:node /app/.next/standalone ./
COPY --from=builder --chown=node:node /app/.next/static ./.next/static
COPY --from=builder --chown=node:node /app/public ./public

USER node
EXPOSE 3000

# after() callbacks and in-flight requests need a drain window on SIGTERM;
# compose grants it with stop_grace_period.
CMD ["node", "server.js"]
