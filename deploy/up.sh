#!/usr/bin/env bash
# Starts (or updates) the application stack.
#
# --env-file matters: Compose interpolates ${VAR} in compose.yml from the shell or
# from a .env beside the compose file, NOT from a service's env_file. Without it,
# DATABASE_URL's ${POSTGRES_USER}/${POSTGRES_PASSWORD} expand to empty and
# Postgres rejects the connection with "no PostgreSQL user name specified".
set -euo pipefail

ENV_FILE=${ENV_FILE:-/opt/adept/infra/.env}
APP_DIR=${APP_DIR:-/opt/adept/app}

cd "$APP_DIR"
exec docker compose --env-file "$ENV_FILE" -f deploy/compose.yml "${@:-up -d}"
