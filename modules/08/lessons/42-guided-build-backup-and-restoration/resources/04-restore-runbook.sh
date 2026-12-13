PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 42: Guided Build: Backup and Restoration
Resource: restore-runbook.sh
Purpose: Executable Bash runbook for the disposable example, including inputs, environment and timing records, restore, access setup, and acceptance checks.

#!/usr/bin/env bash
# Run from a directory containing fixture.sql, checks.sql, and assertions.sql.
# Requires Docker, Bash, sha256sum, and diff. Uses disposable local containers.
# Stop if either container name already exists; never delete an existing database to make this script run.
set -euo pipefail
mkdir -p artifacts evidence
docker image inspect postgres:17.11 >/dev/null 2>&1 || docker pull postgres:17.11
docker image inspect postgres:17.11 --format '{{.Id}}' > evidence/image_id.txt

# Prepare the demonstration source. For a project restore, substitute the
# already documented source and its reference results; do not reseed it.
docker run --rm --name orders-source --network none \
  -e POSTGRES_PASSWORD='disposable-lab-only' -d postgres:17.11
until docker exec orders-source pg_isready -U postgres -d postgres >/dev/null 2>&1; do sleep 1; done
docker exec orders-source createdb -U postgres -T template0 orders_project
docker exec -i orders-source psql -X -v ON_ERROR_STOP=1 -U postgres \
  -d orders_project < fixture.sql
docker exec orders-source psql -X -v ON_ERROR_STOP=1 -U postgres \
  -d postgres -c "ALTER DATABASE orders_project SET TimeZone TO 'UTC';"
docker exec orders-source psql -X -A -t -v ON_ERROR_STOP=1 -U postgres \
  -d orders_project \
  -c "SELECT current_setting('server_version'), current_setting('server_encoding'), current_setting('TimeZone');" \
  > evidence/source_environment.txt
docker exec -i orders-source psql -X --csv -v ON_ERROR_STOP=1 -U postgres \
  -d orders_project < checks.sql > evidence/source_checks.csv

# Keep the source unchanged between reference capture and the dump.
docker exec orders-source pg_dump -U postgres -Fc -d orders_project \
  > artifacts/orders_project.dump
sha256sum artifacts/orders_project.dump > evidence/archive.sha256
sha256sum -c evidence/archive.sha256 > evidence/archive_digest_check.txt

# Recovery clock includes target startup, archive transfer, restore, and checks.
start_utc=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
start_seconds=$(date +%s)
docker run --rm --name orders-restore --network none \
  -e POSTGRES_PASSWORD='disposable-lab-only' -d postgres:17.11
until docker exec orders-restore pg_isready -U postgres -d postgres >/dev/null 2>&1; do sleep 1; done
docker cp artifacts/orders_project.dump orders-restore:/tmp/orders_project.dump
docker exec orders-restore pg_restore --list /tmp/orders_project.dump \
  > evidence/archive_toc.txt
docker exec orders-restore createdb -U postgres -T template0 orders_restore
docker exec orders-restore pg_restore -U postgres --no-owner --no-acl \
  --single-transaction --exit-on-error -d orders_restore \
  /tmp/orders_project.dump 2> evidence/restore.stderr

# Dependencies deliberately excluded from this database-only, no-ACL restore:
# source roles and passwords; original ownership and grants; server settings;
# extension binaries or external services, if the project requires them.
# This role tests only the read access required by the supplied checks.
docker exec -i orders-restore psql -X -v ON_ERROR_STOP=1 -U postgres \
  -d orders_restore <<'SQL'
ALTER DATABASE orders_restore SET TimeZone TO 'UTC';
CREATE ROLE order_check NOLOGIN;
GRANT CONNECT ON DATABASE orders_restore TO order_check;
GRANT USAGE ON SCHEMA public TO order_check;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO order_check;
SQL
docker exec orders-restore psql -X -v ON_ERROR_STOP=1 -U postgres \
  -d orders_restore \
  -c 'SET ROLE order_check; SELECT count(*) AS visible_orders FROM public.orders;' \
  > evidence/role_check.txt

docker exec -i orders-restore psql -X -v ON_ERROR_STOP=1 -U postgres \
  -d orders_restore < assertions.sql > evidence/integrity.txt
docker exec -i orders-restore psql -X --csv -v ON_ERROR_STOP=1 -U postgres \
  -d orders_restore < checks.sql > evidence/target_checks.csv
diff -u evidence/source_checks.csv evidence/target_checks.csv \
  > evidence/query_diff.txt
docker exec orders-restore psql -X -A -t -v ON_ERROR_STOP=1 -U postgres \
  -d orders_restore \
  -c "SELECT current_setting('server_version'), current_setting('server_encoding'), current_setting('TimeZone');" \
  > evidence/target_environment.txt
diff -u evidence/source_environment.txt evidence/target_environment.txt \
  > evidence/environment_diff.txt
end_seconds=$(date +%s)
end_utc=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
{
  printf 'source_database=orders_project\n'
  printf 'target_database=orders_restore\n'
  printf 'archive=artifacts/orders_project.dump\n'
  printf 'reference=evidence/source_checks.csv; captured before dump with no intervening writes\n'
  printf 'start_utc=%s\nend_utc=%s\nelapsed_seconds=%s\n' \
    "$start_utc" "$end_utc" "$((end_seconds - start_seconds))"
  printf 'archive_digest=verified\nrestore_exit=0\nintegrity_exit=0\n'
  printf 'query_diff_exit=0\nenvironment_diff_exit=0\nrole_check_exit=0\n'
  printf 'application_role=not recreated by this fixture; apply and test the project role record before application use\n'
  printf 'other_exclusions=original owners/grants, source roles/passwords, server configuration, extension binaries, external services as applicable\n'
} > evidence/run_record.txt
cat evidence/run_record.txt

# Acceptance: the commands above completed without error, both diff files are
# empty, integrity and role checks succeeded, and project-specific dependencies
# have been supplied and checked before declaring the application usable.
# On failure: retain stderr and evidence; identify the missing dependency or
# mismatch; correct it; create a NEW empty target; rerun restore and every check.
# Stop containers after saving evidence: docker stop orders-source orders-restore

Verified course plan date: 2026-11-04