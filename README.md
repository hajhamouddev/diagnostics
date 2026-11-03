<div align="center">

# Diagnostics

**An evidence-first triage workbench for AI coding agents**

![License: MIT](https://img.shields.io/badge/License-MIT-green)
![Agents](https://img.shields.io/badge/works_with-Claude_Code%20%7C%20Gemini_CLI%20%7C%20Codex-555)

</div>

## What it is

A drop-in workspace that turns any AI coding agent into a strict diagnostic engineer.
Put a broken app, a stack trace or a screenshot in `inbox/`. The agent sorts it into the right branch and must prove the root cause before it edits any code.

## Triage routing

| Branch | Triggers | Approach |
|--------|----------|----------|
| **Design / Layout** | broken alignment, horizontal scroll, contrast failures, responsive bugs | 8px grid, 60-30-10 color balance, WCAG AA, CSS logical properties |
| **Logic / Runtime** | tracebacks, crashes, freezes, build failures, platform-specific bugs | bottom-up root-cause trace to the exact file, line and condition |

## Verification rules

1. **Evidence first.** No fix without logs, terminal output or code context.
2. **Hypothesis elimination.** List 2–3 candidate causes, define the check that separates them, then confirm the guilty line.
3. **Minimal surgical edit.** Before/after diffs of changed lines only.
4. **Reproducible proof.** Every fix ships with the exact command that shows it works.

## Usage

```bash
git clone https://github.com/hajhamouddev/diagnostics
cd diagnostics
# drop logs / code into inbox/, then start your agent here
claude      # or: gemini, codex
```

The triage protocol lives in [`AGENTS.md`](AGENTS.md); Gemini CLI also reads the working agreement in [`GEMINI.md`](GEMINI.md).

## License

[MIT](LICENSE) © 2026 [hajhamouddev](https://github.com/hajhamouddev)
