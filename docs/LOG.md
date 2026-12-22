# Log

What shipped and how it was checked, newest first. The `finish-task` skill adds an entry per change; say which tag
was cut and which consumer plan was read.

Releases before this log: `v0.1.0`.

## 2026-12-22: AI-native repo layout

- **Shipped:** `AGENTS.md`, `CLAUDE.md` pointer, `.github/copilot-instructions.md`, shared skills,
  `.agents/protected-paths.txt`, `CODEOWNERS`, `ci.yml` (fmt + validate), `agent-guard`, PRODUCT, ADR 0001, this
  log, `specs/`, `evals/`. No module change, so no new tag.
- **Checked:** `tofu fmt -check -recursive`, `tofu init -backend=false && tofu validate` and the `agent_guard.py
  layout` check, all locally.
