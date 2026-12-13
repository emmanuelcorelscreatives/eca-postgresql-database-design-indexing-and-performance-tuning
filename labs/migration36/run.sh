#!/usr/bin/env bash
# Future learner exercise only. Does not start a server. Never use shared DBs.
set -euo pipefail
: "${SOCKET_DIR:?private absolute Unix socket directory}"
: "${SOCKET_PORT:?explicit socket port}" "${LAB_USER:?disposable owner}" "${LAB_DB:?empty disposable DB}"
[[ $SOCKET_DIR = /* && -S "$SOCKET_DIR/.s.PGSQL.$SOCKET_PORT" ]] || exit 1
command -v psql >/dev/null
command -v timeout >/dev/null
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# Isolate password/service/address selectors, and bound each client process.
unset PGSERVICE PGHOSTADDR PGPASSWORD
export LC_ALL=C
export PGSERVICEFILE=/dev/null PGPASSFILE="$here/nonexistent-password-file"
export PGCONNECT_TIMEOUT=3 PGOPTIONS='-c statement_timeout=10000 -c lock_timeout=2000 -c timezone=UTC'
client=(timeout --signal=TERM --kill-after=2s 25s psql -X -q -A -t -v ON_ERROR_STOP=1 -v VERBOSITY=verbose
 -h "$SOCKET_DIR" -p "$SOCKET_PORT" -U "$LAB_USER" -d "$LAB_DB")
out=$(mktemp -d)
printf 'Evidence: %s\n' "$out"
cd "$out"
check=$("${client[@]}" -c "SELECT inet_server_addr() IS NULL AND current_setting('server_version_num')::int BETWEEN 160000 AND 169999 AND to_regnamespace('migration36') IS NULL")
[[ $check = t ]] || exit 1
# copy reads cwd, not the directory of the -f script. Preserve exact raw bytes.
cp -- "$here/batch.csv" batch.csv
step() {
 "${client[@]}" -f "$here/$2.sql" > "$1.log" 2> "$1.err"
}
step 01-baseline-setup setup
step 02-baseline-check check_before
step 03-expand 01_expand
step 04-expanded-check check_before
step 05-transition 02_transition
step 06-transition-check check_before
# Repeated source line ID causes COPY to fail and abort the whole import.
# Keep this evidence separate from the untouched successful input copy.
mkdir duplicate-line
{ cat "$here/batch.csv"; sed -n '2p' "$here/batch.csv"; } > duplicate-line/batch.csv
if (cd duplicate-line && "${client[@]}" -f "$here/03_import.sql") > negative-copy.log 2>negative-copy.err; then
 printf 'Duplicate source line unexpectedly succeeded\n' >&2; exit 1
fi
grep -F '23505:' negative-copy.err >/dev/null
clean_import=$("${client[@]}" -c "SELECT to_regclass('migration36.import_stage') IS NULL AND to_regclass('migration36.import_decisions') IS NULL")
[[ $clean_import = t ]] || exit 1
step 07-post-failed-import-check check_before
step 08-import 03_import
step 09-verify 04_verify
step 10-exact-acceptance assert_expected
"${client[@]}" -f "$here/report.sql" > actual-report.txt 2>report.err
diff -u "$here/expected-report.txt" actual-report.txt > report.diff
for case in channel null-channel unexpected-order missing-decision; do
 case $case in channel) state=23514;; null-channel) state=23502;; *) state=P0001;; esac
 if "${client[@]}" -f "$here/negative/$case.sql" > "$case.log" 2> "$case.err"; then
  printf 'Negative unexpectedly succeeded: %s\n' "$case" >&2; exit 1
 fi
 grep -F "$state:" "$case.err" >/dev/null
 # Failed psql must close/rollback; confirm acceptance after every negative.
 "${client[@]}" -f "$here/assert_expected.sql" > "$case-restored.log" 2> "$case-restored.err"
done
"${client[@]}" -f "$here/report.sql" > final-report.txt 2>final-report.err
diff -u actual-report.txt final-report.txt > negative-rollback.diff
printf 'Retain schema and evidence for inspection; no automatic drop: %s\n' "$out"
