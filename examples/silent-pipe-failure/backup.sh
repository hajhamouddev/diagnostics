#!/usr/bin/env bash
set -e

source_file="$1"
archive="$2"

python3 "$(dirname "$0")/export.py" "$source_file" | gzip > "$archive"
echo "Backup saved: $archive"
