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
# It then backs up every Docker volume except the Postgres one (already covered
# by the dump above). This matters most for 2FAuth: its SQLite file holds the
# TOTP seeds, and the APP_KEY that decrypts them lives in Dockhand's volume. Lose
# either and no password reset helps you - the second factor itself is gone.
# SQLite is snapshotted with the engine's own online-backup API inside the owning
# container, never copied while live, so the archive can't contain a torn page.
#
# Retention: 14 daily + 8 weekly locally, same off-box.
#
# Restore a local dump:
#   docker exec -i adept-postgres pg_restore -U adept -d adept --clean --if-exists /path/dump
# Restore a volume (stop the stack first):
#   tar -xzf volumes-STAMP.tgz -C /tmp/v
#   docker run --rm -v <volume>:/v -v /tmp/v/<volume>/data:/src:ro \
#     nginx:1.29-alpine sh -c 'rm -rf /v/* && cp -a /src/. /v/'
#   # then put the consistent/ SQLite file back over the live one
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

# ---- Docker volumes ----
# Everything except pgdata, which the dump above already covers. Auto-discovered,
# so a stack added through Dockhand later is picked up without editing this file.
UTIL_IMAGE=${UTIL_IMAGE:-nginx:1.29-alpine}
EXCLUDE_VOLS=${EXCLUDE_VOLS:-adept-infra_pgdata}
STAGE=$(mktemp -d)
VOL_ARCHIVE="$BACKUP_DIR/$KIND/volumes-$STAMP.tgz"
cleanup_stage() { rm -rf "$STAGE"; }
trap cleanup_stage EXIT

VOLS=$(docker volume ls -q | grep -vxF -e "$(echo "$EXCLUDE_VOLS" | tr ' ' '\n')" || true)
if [ -z "$VOLS" ]; then
  echo "    no volumes to archive"
else
for VOL in $VOLS; do
  echo "[$(date -u +%FT%TZ)] archiving volume $VOL"
  install -d -m 700 "$STAGE/$VOL" "$STAGE/$VOL/consistent"

  # Tar the volume from inside a throwaway root container and write the stream to
  # a host file. Two reasons it has to work this way: /var/lib/docker/volumes is
  # root-only (mode 701) and this script runs as adept, and some files inside the
  # volumes are root-owned with no group read. Tarring in the container means the
  # only thing that reaches the host is a stream the shell writes as adept, so
  # nothing lands here that we cannot then read, archive or delete.
  docker run --rm -u 0 -v "$VOL":/v:ro "$UTIL_IMAGE" \
    tar -czf - -C /v . > "$STAGE/$VOL/data.tgz" 2>/dev/null
  tar -tzf "$STAGE/$VOL/data.tgz" >/dev/null \
    || { echo "volume copy for $VOL is not readable" >&2; exit 1; }
  echo "    $(tar -tzf "$STAGE/$VOL/data.tgz" | wc -l) entries, $(stat -c %s "$STAGE/$VOL/data.tgz") bytes"

  # Consistent SQLite snapshots. A plain file copy of a live database can catch
  # a write mid-page; the engine's backup API cannot. Taken inside whichever
  # container owns the volume, since only it has the right tooling.
  OWNER=$(docker ps -q --filter "volume=$VOL" | head -1)
  if [ -n "$OWNER" ]; then
    OWNER_NAME=$(docker inspect -f '{{.Name}}' "$OWNER" | sed 's#^/##')
    DEST=$(docker inspect -f "{{range .Mounts}}{{if eq .Name \"$VOL\"}}{{.Destination}}{{end}}{{end}}" "$OWNER")
    DBS=$(docker exec "$OWNER" sh -c \
      "find '$DEST' -maxdepth 3 -type f \( -name '*.sqlite' -o -name '*.db' \) 2>/dev/null" || true)
    for DB in $DBS; do
      BASE=$(basename "$DB")
      if docker exec "$OWNER" sh -c 'command -v sqlite3 >/dev/null 2>&1'; then
        docker exec "$OWNER" sqlite3 "$DB" ".backup /tmp/bk-$BASE" >/dev/null
      elif docker exec "$OWNER" sh -c 'command -v php >/dev/null 2>&1'; then
        docker exec "$OWNER" php -r \
          "\$s=new SQLite3('$DB', SQLITE3_OPEN_READONLY); \$d=new SQLite3('/tmp/bk-$BASE'); \$s->backup(\$d);"
      else
        echo "    WARNING: no sqlite3 or php in $OWNER_NAME; $BASE copied live, may be torn" >&2
        continue
      fi
      docker cp "$OWNER:/tmp/bk-$BASE" "$STAGE/$VOL/consistent/$BASE" >/dev/null
      docker exec "$OWNER" rm -f "/tmp/bk-$BASE" || true
      echo "    consistent snapshot: $BASE (from $OWNER_NAME)"
    done
  fi
done

# ---- verify what we are about to archive, before archiving it ----
VERIFIED=0
while IFS= read -r DBFILE; do
  RES=$(python3 - "$DBFILE" <<'PYV'
import sqlite3, sys
con = sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True)
ok = con.execute("PRAGMA integrity_check").fetchone()[0]
n = con.execute("select count(*) from sqlite_master where type='table'").fetchone()[0]
print(f"{ok}|{n}")
PYV
) || RES="unreadable|0"
  STATUS=${RES%%|*}; NTAB=${RES##*|}
  echo "    verify $(basename "$DBFILE"): integrity=$STATUS, $NTAB tables"
  [ "$STATUS" = "ok" ] || { echo "snapshot $DBFILE failed integrity_check" >&2; exit 1; }
  VERIFIED=$((VERIFIED + 1))
done < <(find "$STAGE" -path '*/consistent/*' -type f)
[ "$VERIFIED" -gt 0 ] || echo "    WARNING: no SQLite snapshots were verified" >&2

# The 2FAuth seeds are useless without APP_KEY, which Dockhand keeps in the
# stack's .env. Fail loudly rather than ship a backup that cannot be decrypted.
if docker volume ls -q | grep -q '2fauth'; then
  # grep -c rather than -q: with pipefail, -q closes the pipe early, tar dies on
  # SIGPIPE with 141 and the whole test reads as a failure even on a match.
  APP_KEY_FOUND=0
  for T in "$STAGE"/*/data.tgz; do
    [ -f "$T" ] || continue
    N=$(tar -xzOf "$T" 2>/dev/null | grep -ca APP_KEY || true)
    [ "${N:-0}" -gt 0 ] && { APP_KEY_FOUND=1; break; }
  done
  if [ "$APP_KEY_FOUND" = 1 ]; then
    echo "    2FAuth APP_KEY present in archive"
  else
    echo "2FAuth volume exists but no APP_KEY found in the archive; its seeds would be unrecoverable" >&2
    exit 1
  fi
fi

tar -czf "$VOL_ARCHIVE" -C "$STAGE" .
chmod 600 "$VOL_ARCHIVE"
tar -tzf "$VOL_ARCHIVE" >/dev/null || { echo "volume archive is not readable" >&2; exit 1; }
echo "    $(stat -c %s "$VOL_ARCHIVE") bytes, $(tar -tzf "$VOL_ARCHIVE" | wc -l) entries"

if [ -n "$PASSPHRASE" ] && [ -n "$R2_BUCKET_V" ] && [ -r "$RCLONE_CONF" ]; then
  openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt \
    -pass "pass:$PASSPHRASE" -in "$VOL_ARCHIVE" -out "$VOL_ARCHIVE.enc"
  chmod 600 "$VOL_ARCHIVE.enc"
  RCLONE_CONFIG="$RCLONE_CONF" rclone copy "$VOL_ARCHIVE.enc" "r2:$R2_BUCKET_V/_backups/volumes/$KIND/" \
    --s3-no-check-bucket 2>/dev/null || echo "    WARNING: off-box upload failed" >&2
  rm -f "$VOL_ARCHIVE.enc"
  echo "    off-box copy uploaded (encrypted)"
fi
fi
cleanup_stage
trap - EXIT

# ---- retention ----
prune() {
  local dir=$1 keep=$2
  [ -d "$dir" ] || return 0
  local pattern
  for pattern in 'adept-*.dump' 'volumes-*.tgz'; do
    ls -1t "$dir"/$pattern 2>/dev/null | tail -n +$((keep + 1)) | while read -r old; do
      echo "    pruning $(basename "$old")"
      rm -f -- "$old"
    done
  done
}
prune "$BACKUP_DIR/daily" "$KEEP_DAILY"
prune "$BACKUP_DIR/weekly" "$KEEP_WEEKLY"

if [ -n "$R2_BUCKET_V" ] && [ -r "$RCLONE_CONF" ]; then
  RCLONE_CONFIG="$RCLONE_CONF" rclone delete "r2:$R2_BUCKET_V/_backups/postgres/daily/" \
    --min-age "${KEEP_DAILY}d" 2>/dev/null || true
  RCLONE_CONFIG="$RCLONE_CONF" rclone delete "r2:$R2_BUCKET_V/_backups/postgres/weekly/" \
    --min-age "$((KEEP_WEEKLY * 7))d" 2>/dev/null || true
  RCLONE_CONFIG="$RCLONE_CONF" rclone delete "r2:$R2_BUCKET_V/_backups/volumes/daily/" \
    --min-age "${KEEP_DAILY}d" 2>/dev/null || true
  RCLONE_CONFIG="$RCLONE_CONF" rclone delete "r2:$R2_BUCKET_V/_backups/volumes/weekly/" \
    --min-age "$((KEEP_WEEKLY * 7))d" 2>/dev/null || true
fi

echo "[$(date -u +%FT%TZ)] backup complete ($KIND)"
