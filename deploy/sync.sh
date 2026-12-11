#!/usr/bin/env bash
# Pushes the working tree to the VPS. Run from the repo root on the Mac.
#
# --inplace is REQUIRED, not an optimisation. nginx's config files are bind
# mounted into the container as individual files. Without --inplace, rsync
# writes a temp file and renames it, which gives the file a new inode; the
# running container keeps the old one and silently serves stale config, so a
# `nginx -s reload` appears to succeed while changing nothing. With --inplace
# the inode survives and a reload is enough.
#
# Secrets are never synced: .env lives only in /opt/adept/infra on the server.
set -euo pipefail
cd "$(dirname "$0")/.."
REMOTE=${REMOTE:-adept-vps}

rsync -az --inplace --delete \
  --exclude 'node_modules' --exclude '.next' --exclude '.git' \
  --exclude 'BACKUPS' --exclude '.env' --exclude '.env.*' \
  --exclude '.DS_Store' --exclude 'tsconfig.tsbuildinfo' --exclude '.neon' \
  -e 'ssh -o BatchMode=yes' ./ "$REMOTE":/opt/adept/app/

echo "synced to $REMOTE:/opt/adept/app"
echo "  app changes   -> ssh $REMOTE '/opt/adept/app/deploy/build.sh && /opt/adept/app/deploy/up.sh up -d'"
echo "  nginx changes -> ssh $REMOTE 'docker exec adept-nginx nginx -t && docker exec adept-nginx nginx -s reload'"
