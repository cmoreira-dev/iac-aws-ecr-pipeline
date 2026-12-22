---
name: finish-task
description: Finish a change by running the repo's gates, updating the docs and the log, and opening the pull request. Use when the implementation is done and before asking for review or merge.
---

# finish-task: run the gates, update the docs

1. Run every command of the "Gates" section of `AGENTS.md` that applies to what changed (the same checks CI runs in
   `.github/workflows/ci.yml`). All must pass. Fix failures; if one cannot be fixed, stop and report it with its
   output. Never skip, disable or weaken a gate or a test to get green.
2. Update the memory of the repo in the same change:
   - `docs/`: any behaviour, contract, config, runbook or command that changed;
   - `specs/NNNN-*/tasks.md`: tick the tasks done; note anything left over;
   - `docs/adr/`: a new `NNNN-title.md` if a significant decision was made (context, decision, consequences,
     alternatives);
   - `docs/LOG.md`: one entry at the top: date, what shipped, how it was checked (gates, manual checks), and the
     pull request.
   - `AGENTS.md`: only when a convention, command or gotcha every agent needs has changed.
3. Commit on a feature branch, never on `main`, with an English conventional-commit message.
4. Open the pull request: what and why, the gates you ran and their result, and the protected paths touched (they
   need a human; add the `hold` label if the change must not merge on its own).
