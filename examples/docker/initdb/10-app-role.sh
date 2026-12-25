#!/bin/sh
# Postgres runs this once, on an empty data volume, as the owner (foya_owner): the app's role,
# which only reads and writes rows. Foya grants it its tables on every start.
set -eu
pw=$(cat /run/secrets/pg_app_password)
psql -v ON_ERROR_STOP=1 -v pw="$pw" --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<'SQL'
CREATE ROLE foya_app LOGIN PASSWORD :'pw' NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE;
SQL
