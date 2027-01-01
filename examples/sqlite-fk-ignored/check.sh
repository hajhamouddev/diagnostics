#!/usr/bin/env bash
# Checks that the output shown in README.md is still what Python and SQLite print.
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

# 1. Reproduce the bug: parent row is deleted, child rows remain orphaned
bug_out=$(python3 delete_order.py "$tmp/bug.db")
expect "bug leaves orphan items" "orders=0 items=2" "$bug_out"

# 2. Prove the cause: schema has ON DELETE CASCADE, but PRAGMA foreign_keys is 0
fk_flag=$(python3 -c 'import sqlite3; print(sqlite3.connect(":memory:").execute("PRAGMA foreign_keys").fetchone()[0])')
expect "foreign_keys default is off" "0" "$fk_flag"

schema_has_cascade=$(python3 -c '
import sqlite3, sys
sql = sqlite3.connect(sys.argv[1]).execute(
    "SELECT sql FROM sqlite_master WHERE type=\"table\" AND name=\"order_items\""
).fetchone()[0]
print("ON DELETE CASCADE" in sql)
' "$tmp/bug.db")
expect "schema contains ON DELETE CASCADE" "True" "$schema_has_cascade"

# 3. Verify the 1-line fix in connect(): cascade deletes child rows cleanly
cp schema.sql "$tmp/schema.sql"
python3 -c '
from pathlib import Path
src = Path("delete_order.py").read_text(encoding="utf-8")
old = "    return sqlite3.connect(db_path)\n"
new = "    conn = sqlite3.connect(db_path)\n    conn.execute(\"PRAGMA foreign_keys = ON\")\n    return conn\n"
assert old in src
Path(r"'"$tmp"'/delete_order.py").write_text(src.replace(old, new, 1), encoding="utf-8")
'
fixed_out=$(python3 "$tmp/delete_order.py" "$tmp/fixed.db")
expect "fix cascades delete to items" "orders=0 items=0" "$fixed_out"
