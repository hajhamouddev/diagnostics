#!/usr/bin/env bash
# Checks that the output shown in README.md is still what Bash and Python print.
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

expect() { # name, wanted, got
  if [ "$2" != "$3" ]; then
    echo "FAIL $1: expected $2, got $3" >&2
    exit 1
  fi
  echo "ok   $1"
}

# 1. Reproduce the bug: missing input still exits 0 and writes a valid empty .gz
set +e
out=$(bash backup.sh "$tmp/missing.csv" "$tmp/broken.gz" 2>&1)
rc=$?
set -e
expect "bug exit code" "0" "$rc"
expect "bug claims saved" "Backup saved: $tmp/broken.gz" "$(printf '%s\n' "$out" | tail -n 1)"
gzip -t "$tmp/broken.gz"
expect "empty payload inside gzip" "0" "$(gzip -dc "$tmp/broken.gz" | wc -c | tr -d ' ')"
test -s "$tmp/broken.gz" && echo "ok   non-empty gzip header fools -s"

# 2. Prove the cause: export.py exits 1, PIPESTATUS is "1 0"
set +e
python3 export.py "$tmp/missing.csv" >/dev/null 2>&1
rc_export=$?
set -e
expect "export alone fails" "1" "$rc_export"

pipe_status=$(bash -c 'python3 "$1" "$2" 2>/dev/null | gzip > "$3"; echo "${PIPESTATUS[*]}"' _ "$PWD/export.py" "$tmp/missing.csv" "$tmp/pipe.gz")
expect "PIPESTATUS hides failure" "1 0" "$pipe_status"

# 3. Verify the 1-line fix: fails on missing input, succeeds on valid input
sed 's/^set -e$/set -eo pipefail/' backup.sh > "$tmp/fixed.sh"
cp export.py "$tmp/export.py"

set +e
fixed_out=$(bash "$tmp/fixed.sh" "$tmp/missing.csv" "$tmp/fail.gz" 2>&1)
rc_fixed=$?
set -e
expect "fix exits non-zero" "1" "$rc_fixed"
if printf '%s\n' "$fixed_out" | grep -q "Backup saved:"; then
  echo "FAIL fix still printed Backup saved" >&2
  exit 1
fi
echo "ok   fix stops before success message"

printf 'id,amount\n1,42\n' > "$tmp/good.csv"
bash "$tmp/fixed.sh" "$tmp/good.csv" "$tmp/good.gz" >/dev/null
expect "fix compresses valid input" "$(cat "$tmp/good.csv")" "$(gzip -dc "$tmp/good.gz")"
