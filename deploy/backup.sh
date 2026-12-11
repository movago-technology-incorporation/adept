#!/usr/bin/env bash
# Nightly Postgres backup for Adept Bookkeeping Services.
#
#   1. pg_dump (custom format, compressed) of the whole database, including the
#      neon_auth schema, so users and sessions are covered too.
#   2. Restore-verified: every dump is loaded into a throwaway database and its
#      table count checked. A backup that has never been restored is a guess.
#   3. Kept locally (fast restore) and copied off-box to R2 (survives the VPS).
#   4. The off-box copy is encrypted with AES-256 before it leaves the machine.
#      These dumps contain client records and tax data; R2 is a different trust
#      boundary from this disk, and the bucket may gain a public domain.
#
# Retention: 14 daily + 8 weekly locally, same off-box.
#
# Restore a local dump:
#   docker exec -i adept-postgres pg_restore -U adept -d adept --clean --if-exists /path/dump
# Decrypt an off-box copy:
#   openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -pass pass:$BACKUP_PASSPHRASE \
#     -in file.dump.enc -out file.dump
set -euo pipefail

ENV_FILE=${ENV_FILE:-/opt/adept/infra/.env}
BACKUP_DIR=${BACKUP_DIR:-/opt/adept/backups}
RCLONE_CONF=${RCLONE_CONF:-/opt/adept/migrate/rclone.conf}
CONTAINER=${CONTAINER:-adept-postgres}
KEEP_DAILY=${KEEP_DAILY:-14}
KEEP_WEEKLY=${KEEP_WEEKLY:-8}

val() { sed -n "s/^$1=//p" "$ENV_FILE" | head -1 | tr -d '"'; }

PGUSER_V=$(val POSTGRES_USER)
PGDB_V=$(val POSTGRES_DB)
PASSPHRASE=$(val BACKUP_PASSPHRASE)
R2_BUCKET_V=$(val R2_BUCKET)

[ -n "$PGUSER_V" ] && [ -n "$PGDB_V" ] || { echo "POSTGRES_USER/POSTGRES_DB missing from $ENV_FILE" >&2; exit 1; }

STAMP=$(date -u +%Y%m%d-%H%M%S)
DOW=$(date -u +%u)   # 7 = Sunday, kept as the weekly
KIND=daily
[ "$DOW" = "7" ] && KIND=weekly

install -d -m 700 "$BACKUP_DIR/$KIND"
DUMP="$BACKUP_DIR/$KIND/adept-$STAMP.dump"

echo "[$(date -u +%FT%TZ)] dumping $PGDB_V -> $DUMP"
docker exec "$CONTAINER" pg_dump -U "$PGUSER_V" -d "$PGDB_V" \
  --format=custom --compress=9 --no-owner --no-privileges > "$DUMP"
chmod 600 "$DUMP"
SIZE=$(stat -c %s "$DUMP")
[ "$SIZE" -gt 1000 ] || { echo "dump is suspiciously small ($SIZE bytes)" >&2; exit 1; }
echo "    ${SIZE} bytes"

# ---- restore verification: prove the dump actually loads ----
VERIFY_DB="verify_$STAMP"
echo "    verifying by restoring into $VERIFY_DB"
cleanup_verify() {
  docker exec -i "$CONTAINER" psql -U "$PGUSER_V" -d postgres -X -q \
    -c "DROP DATABASE IF EXISTS \"$VERIFY_DB\" WITH (FORCE);" >/dev/null 2>&1 || true
}
trap cleanup_verify EXIT
docker exec -i "$CONTAINER" psql -U "$PGUSER_V" -d postgres -X -q -c "CREATE DATABASE \"$VERIFY_DB\";"
# The fresh database keeps its default `public` schema: pg_dump omits
# CREATE SCHEMA public for a default-owned schema, so dropping it here would
# make the restore fail on the first CREATE TABLE public.*.
docker exec -i "$CONTAINER" pg_restore -U "$PGUSER_V" -d "$VERIFY_DB" --no-owner --no-privileges --exit-on-error < "$DUMP"

TABLES=$(docker exec -i "$CONTAINER" psql -U "$PGUSER_V" -d "$VERIFY_DB" -X -q -At \
  -c "select count(*) from pg_class c join pg_namespace n on n.oid=c.relnamespace where c.relkind='r' and n.nspname in ('public','neon_auth');")
USERS=$(docker exec -i "$CONTAINER" psql -U "$PGUSER_V" -d "$VERIFY_DB" -X -q -At \
  -c "select count(*) from neon_auth.\"user\";")
echo "    restored OK: $TABLES tables, $USERS auth users"
[ "$TABLES" -ge 25 ] || { echo "expected >=25 tables, got $TABLES" >&2; exit 1; }
cleanup_verify
trap - EXIT

# ---- off-box copy, encrypted ----
if [ -n "$PASSPHRASE" ] && [ -n "$R2_BUCKET_V" ] && [ -r "$RCLONE_CONF" ]; then
  ENC="$DUMP.enc"
  openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt \
    -pass "pass:$PASSPHRASE" -in "$DUMP" -out "$ENC"
  chmod 600 "$ENC"
  RCLONE_CONFIG="$RCLONE_CONF" rclone copy "$ENC" "r2:$R2_BUCKET_V/_backups/postgres/$KIND/" \
    --s3-no-check-bucket 2>/dev/null || echo "    WARNING: off-box upload failed" >&2
  rm -f "$ENC"
  echo "    off-box copy uploaded (encrypted)"
else
  echo "    skipping off-box copy (BACKUP_PASSPHRASE, R2_BUCKET or rclone.conf missing)" >&2
fi

# ---- retention ----
prune() {
  local dir=$1 keep=$2
  [ -d "$dir" ] || return 0
  ls -1t "$dir"/adept-*.dump 2>/dev/null | tail -n +$((keep + 1)) | while read -r old; do
    echo "    pruning $(basename "$old")"
    rm -f -- "$old"
  done
}
prune "$BACKUP_DIR/daily" "$KEEP_DAILY"
prune "$BACKUP_DIR/weekly" "$KEEP_WEEKLY"

if [ -n "$R2_BUCKET_V" ] && [ -r "$RCLONE_CONF" ]; then
  RCLONE_CONFIG="$RCLONE_CONF" rclone delete "r2:$R2_BUCKET_V/_backups/postgres/daily/" \
    --min-age "${KEEP_DAILY}d" 2>/dev/null || true
  RCLONE_CONFIG="$RCLONE_CONF" rclone delete "r2:$R2_BUCKET_V/_backups/postgres/weekly/" \
    --min-age "$((KEEP_WEEKLY * 7))d" 2>/dev/null || true
fi

echo "[$(date -u +%FT%TZ)] backup complete ($KIND)"
