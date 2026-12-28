#!/usr/bin/env bash
# Checks that the output shown in README.md is still what Python prints.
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

expect "the bug" "KeyError: 'price'" "$(python3 total.py orders.csv 2>&1 | tail -n 1)"
expect "the proof" "['\\ufeffprice', 'item']" \
  "$(python3 -c 'import csv; print(next(csv.reader(open("orders.csv", newline=""))))')"

tail -c +4 orders.csv > "$tmp/no-mark.csv"
expect "without the mark" "30.5" "$(python3 total.py "$tmp/no-mark.csv")"

sed 's/newline=""/newline="", encoding="utf-8-sig"/' total.py > "$tmp/fixed.py"
expect "the fix" "30.5" "$(python3 "$tmp/fixed.py" orders.csv)"
expect "the fix, without the mark" "30.5" "$(python3 "$tmp/fixed.py" "$tmp/no-mark.csv")"
