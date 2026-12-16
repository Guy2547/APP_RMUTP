#!/bin/sh
set -eu

APP_USER="${APP_DB_USER:-rmutp_app_user}"
APP_PASS="${APP_DB_PASSWORD:-rmutp_app_dev_password}"

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  -v app_user="$APP_USER" \
  -v app_pass="$APP_PASS" <<'EOSQL'
SELECT format(
    'ALTER ROLE %I WITH LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOREPLICATION PASSWORD %L',
    :'app_user',
    :'app_pass'
) \gexec
EOSQL
