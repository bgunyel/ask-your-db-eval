#!/usr/bin/env bash
# Create (or re-key) the read-only text_to_sql_reader role and write READER_DB_URL to .env.
# The password is generated here and goes only into .env; it is never printed.
# Run after scripts/load_olist.sh (the grants cover the tables that exist).
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ -z "${DB_URL:-}" && -f .env ]]; then
    DB_URL=$(grep -E '^DB_URL=' .env | cut -d= -f2- || true)
fi
: "${DB_URL:?DB_URL is not set (put it in .env)}"

PW=$(openssl rand -hex 24)
psql "$DB_URL" -v ON_ERROR_STOP=1 -q -v reader_password="$PW" -f sql/olist/02_reader_role.sql

# Same host and database as DB_URL, different user. On Supabase's pooler the user is
# "<role>.<project_ref>", so the ".<project_ref>" suffix of the admin user is kept.
READER_URL=$(DB_URL="$DB_URL" PW="$PW" python3 -I -c '
import os, urllib.parse as u
p = u.urlsplit(os.environ["DB_URL"])
suffix = p.username.partition(".")[2]
user = "text_to_sql_reader" + ("." + suffix if suffix else "")
host = p.hostname + (":" + str(p.port) if p.port else "")
netloc = user + ":" + os.environ["PW"] + "@" + host
print(u.urlunsplit((p.scheme, netloc, p.path, p.query, "")))
')
touch .env && chmod 600 .env
grep -v '^READER_DB_URL=' .env > .env.tmp || true
echo "READER_DB_URL=$READER_URL" >> .env.tmp && mv .env.tmp .env && chmod 600 .env
echo "text_to_sql_reader ready; READER_DB_URL written to .env"
