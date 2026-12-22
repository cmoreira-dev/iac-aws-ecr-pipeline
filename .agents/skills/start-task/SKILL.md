---
name: start-task
description: Start any non-trivial change by reading the repo brief and spec, then proposing a plan and waiting for approval before editing. Use at the start of a feature, fix or refactor in this repo.
---

# start-task: propose the plan, then wait

Do not edit files in this skill.

1. Read `AGENTS.md` (map, gates, guardrails), then the spec in `specs/NNNN-*/` if the task has one, and the ADRs and
   `docs/` pages for the area. If the work is non-trivial and has no spec, suggest running `write-spec` first.
2. Check `docs/LOG.md` for recent work on the same area and the open items it mentions.
3. Read the code you will change. Confirm current behaviour rather than assuming it.
4. Propose the plan to the human:
   - the goal in one sentence, and which task of `tasks.md` it covers;
   - the files you will change, grouped by step;
   - every match in `.agents/protected-paths.txt` (CI, deploy, infra, auth, secrets...): those need a human sign-off
     and the `agent-guard` check will fail on them by design;
   - the gates from AGENTS.md you will run to prove it works;
   - open questions and risks.
5. Stop and wait. Start editing only after the human approves the plan, and keep to it; if it has to change, say so
   and wait again.
