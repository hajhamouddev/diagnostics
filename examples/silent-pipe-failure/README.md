# Example: a backup script that exits 0 on failure

`backup.sh` exports a file with `export.py` and pipes the output into `gzip`. Even with `set -e`, a missing source file prints an error, exits `0`, prints `Backup saved`, and leaves a non-empty `.gz` archive behind. All output below is real: run it yourself, or run `./check.sh` to compare it all at once.

```console
$ bash backup.sh missing.csv /tmp/out.gz; echo "exit=$?"
error: source file not found: missing.csv
Backup saved: /tmp/out.gz
exit=0
```

## 1. Sort the problem

A silent exit-0 failure in a shell pipeline: logic and runtime.

## 2. Compare causes

| Possible cause | Check | Result |
|---|---|---|
| `gzip` wrote a broken archive | test the archive and count its uncompressed bytes | `gzip -t` passes, `gzip -dc \| wc -c` prints `0`, file size is `20` bytes (empty gzip header) |
| `export.py` exited `0` despite the error | run `export.py` by itself and check `$?` | exits `1` |
| `set -e` ignores non-zero exit codes before a pipe | run the pipeline in Bash and inspect `PIPESTATUS` | `PIPESTATUS` is `1 0`, so the pipeline's exit code is `0` (`pipefail` is off) |

```console
$ python3 export.py missing.csv >/dev/null; echo "exit=$?"
error: source file not found: missing.csv
exit=1
$ bash -c 'python3 export.py missing.csv | gzip > /tmp/out.gz; echo "${PIPESTATUS[@]}"'
error: source file not found: missing.csv
1 0
```

## 3. Report

- **Cause:** `backup.sh` line 2. `set -e` without `pipefail` takes the exit status of the last command in the pipeline (`gzip`, which succeeds on 0 bytes of stdin and exits `0`), hiding `export.py`'s exit code `1`.
- **Proof:** `export.py` exits `1` alone, `PIPESTATUS` is `1 0`, and `gzip -dc /tmp/out.gz | wc -c` is `0` while the archive itself is 20 bytes.
- **Fix:**

```diff
-set -e
+set -eo pipefail
```

- **Check:** `bash backup.sh missing.csv /tmp/out.gz` exits `1` without printing `Backup saved`, and a real source file still produces a valid archive with its full contents.

A symptom patch would have been `[ -s "$archive" ]` after the pipe: an empty gzip stream still writes a 20-byte header, so `-s` still passes.
