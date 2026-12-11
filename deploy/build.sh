#!/usr/bin/env bash
# Builds the app image on the VPS.
#
# `next build` prerenders routes that query Postgres and Cal.com, so the builder
# needs the real environment and a route to the database. Both are provided here
# rather than in the Dockerfile:
#
#   * values come from /opt/adept/infra/.env through a BuildKit secret mount, so
#     they never land in an image layer or in `docker history`;
#   * --network=host gives the builder the host's network, where DATABASE_URL's
#     Tailscale address resolves. A build does not join the compose network.
#
# The shell-quoted copy of the env lives in a private tmpdir and is removed on
# exit, including on failure.
set -euo pipefail

ENV_FILE=${ENV_FILE:-/opt/adept/infra/.env}
APP_DIR=${APP_DIR:-/opt/adept/app}
IMAGE=${IMAGE:-adept-app:latest}

[ -r "$ENV_FILE" ] || { echo "cannot read $ENV_FILE" >&2; exit 1; }

WORK=$(mktemp -d)
trap 'rm -rf -- "$WORK"' EXIT
chmod 700 "$WORK"
BUILD_ENV="$WORK/buildenv"

# Emit `export KEY='value'`. Sourcing the raw .env would break on values that
# contain spaces, such as EMAIL_FROM_NAME.
python3 - "$ENV_FILE" "$BUILD_ENV" <<'PY'
import re, sys
src, dst = sys.argv[1], sys.argv[2]
out = []
for line in open(src):
    m = re.match(r"^([A-Za-z_][A-Za-z0-9_]*)=(.*)$", line.rstrip("\n"))
    if not m:
        continue
    key, val = m.group(1), m.group(2)
    if val[:1] == '"' and val[-1:] == '"':
        val = val[1:-1]
    out.append("export %s='%s'" % (key, val.replace("'", "'\\''")))
open(dst, "w").write("\n".join(out) + "\n")
print("  build env prepared: %d values" % len(out))
PY

chmod 600 "$BUILD_ENV"

echo "--- building $IMAGE ---"
cd "$APP_DIR"
DOCKER_BUILDKIT=1 docker build \
  --network=host \
  --secret "id=buildenv,src=$BUILD_ENV" \
  --tag "$IMAGE" \
  --file Dockerfile \
  .

echo "--- confirming no secrets were baked into the image ---"
if docker history --no-trunc "$IMAGE" | grep -qiE "SMTP_PASS|BETTER_AUTH_SECRET|POSTGRES_PASSWORD|AWS_SECRET"; then
  echo "!! a secret appears in the image history" >&2
  exit 1
fi
echo "    clean"
docker images "$IMAGE" --format "    built: {{.Repository}}:{{.Tag}} ({{.Size}})"
