#!/usr/bin/env bash
# Triggers the queued follow-up emails.
#
# src/app/api/cron/follow-ups/route.ts expects a GET with
# `Authorization: Bearer $CRON_SECRET`. On Vercel this was Vercel Cron; after
# moving to the VPS nothing was calling it and queued follow-ups sat unsent.
# A systemd timer now does it (see adept-follow-ups.timer).
#
# It calls nginx on loopback, so the request takes the same path as real traffic
# but never leaves the box.
set -euo pipefail

ENV_FILE=${ENV_FILE:-/opt/adept/infra/.env}
URL=${URL:-http://127.0.0.1/api/cron/follow-ups}

SECRET=$(sed -n 's/^CRON_SECRET=//p' "$ENV_FILE" | head -1 | tr -d '"')
[ -n "$SECRET" ] || { echo "CRON_SECRET missing from $ENV_FILE" >&2; exit 1; }

# --fail-with-body so a non-2xx is an error but we still see what it said.
BODY=$(curl -sS --fail-with-body --max-time 120 \
  -H "Authorization: Bearer ${SECRET}" \
  -H 'Accept: application/json' \
  "$URL") || {
    echo "follow-up trigger FAILED: ${BODY:-no response}" >&2
    exit 1
  }

echo "follow-ups: $BODY"
