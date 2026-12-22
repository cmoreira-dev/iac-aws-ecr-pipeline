# 1. Adopt the AI-native repo layout

- **Status:** accepted
- **Date:** 2026-12-22

## Context

The org adopted one layout for every repo so any agent finds the same brief, skills and guardrails
([org ADR](https://github.com/cmoreira-dev/.github/blob/main/docs/adr/0001-ai-native-repo-layout.md)).

## Decision

`AGENTS.md` is the one brief (`CLAUDE.md` and `.github/copilot-instructions.md` point at it); shared skills live in
`.agents/skills/` (symlinked to `.claude/skills`); `.agents/protected-paths.txt` and `CODEOWNERS` send every change to
`module/`, CI and the agent files to a human; `ci.yml` runs `tofu fmt` and an offline `tofu validate` on every pull
request; `docs/PRODUCT.md`, `docs/adr/` and `docs/LOG.md` hold the memory.

## Consequences

- The module is a protected path: a change to it never merges without a human, because consumers apply it.
- Pull requests now get a validate in CI, where before the module was only checked by hand.
