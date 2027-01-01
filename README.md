# Diagnostics

A small workspace that makes an AI coding agent prove the cause of a bug before it edits any code.

[![Checks](https://github.com/hajhamouddev/diagnostics/actions/workflows/checks.yml/badge.svg)](https://github.com/hajhamouddev/diagnostics/actions/workflows/checks.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue)](LICENSE)

## Why

Coding agents often patch the symptom. Here the agent has to sort the problem, compare possible causes, show the evidence, then make the smallest fix and prove it.

## Use

```bash
git clone https://github.com/hajhamouddev/diagnostics
cd diagnostics
```

1. Put logs, a stack trace, a screenshot or the broken code in `inbox/`.
2. Start your agent in this folder. Agents that read `AGENTS.md` pick up the protocol by themselves; with any other, ask it to read the file first.
3. Ask it to diagnose what is in `inbox/`.

You get back the cause, the proof, a before-and-after fix and the command that checks it.

Worked examples, from the error to the proven fix:
- [examples/csv-keyerror](examples/csv-keyerror) — a CSV column that is there and "missing" (UTF-8 BOM)
- [examples/silent-pipe-failure](examples/silent-pipe-failure) — a backup script that exits `0` when the export fails (`pipefail`)
- [examples/sqlite-fk-ignored](examples/sqlite-fk-ignored) — `ON DELETE CASCADE` that leaves orphan rows (`PRAGMA foreign_keys`)

## The rules

1. **Evidence first:** no fix without logs, output or code.
2. **Compare causes:** two or three candidates, and a check that tells them apart.
3. **Smallest edit:** only the lines that need to change.
4. **Repeatable check:** every fix comes with the command that proves it.

The full protocol is in [AGENTS.md](AGENTS.md).

## Licence

[MIT](LICENSE) © 2026 Ahmad Haj Hamoud
