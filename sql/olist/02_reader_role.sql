-- The role the text-to-SQL system and the public demo connect as.
-- It can read the olist schema and nothing else, cannot write, and cannot run long queries.
-- Run through scripts/create_reader.sh, which passes the password as :'reader_password'.

DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'text_to_sql_reader') THEN
        CREATE ROLE text_to_sql_reader LOGIN;
    END IF;
END $$;

-- SUPERUSER, REPLICATION and BYPASSRLS are off by default on a new role, and on Supabase
-- (where postgres is not a superuser) they cannot even be named here; the check below
-- verifies them instead.
ALTER ROLE text_to_sql_reader WITH LOGIN PASSWORD :'reader_password'
    NOCREATEDB NOCREATEROLE NOINHERIT CONNECTION LIMIT 10;
ALTER ROLE text_to_sql_reader SET default_transaction_read_only = on;
ALTER ROLE text_to_sql_reader SET statement_timeout = '10s';
ALTER ROLE text_to_sql_reader SET idle_in_transaction_session_timeout = '30s';
ALTER ROLE text_to_sql_reader SET search_path = olist;

REVOKE ALL ON SCHEMA public FROM text_to_sql_reader;
GRANT USAGE ON SCHEMA olist TO text_to_sql_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA olist TO text_to_sql_reader;

DO $$
BEGIN
    IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'text_to_sql_reader'
               AND (rolsuper OR rolreplication OR rolbypassrls OR rolcreatedb OR rolcreaterole OR rolinherit)) THEN
        RAISE EXCEPTION 'text_to_sql_reader has a privileged attribute';
    END IF;
    IF EXISTS (SELECT FROM pg_auth_members m JOIN pg_roles r ON r.oid = m.member
               WHERE r.rolname = 'text_to_sql_reader') THEN
        RAISE EXCEPTION 'text_to_sql_reader is a member of another role';
    END IF;
END $$;
