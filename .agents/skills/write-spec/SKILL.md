---
name: write-spec
description: Turn a ticket, issue or idea into a feature spec under specs/NNNN-slug/ (requirements, design, tasks) before any code is written. Use when asked to spec, plan or scope a feature, or when start-task finds no spec for non-trivial work.
---

# write-spec: ticket in, spec out

Write the spec only. Do not change code, config or infrastructure in this skill.

1. Read `AGENTS.md`, `docs/PRODUCT.md` and the ADRs in `docs/adr/` that touch the area. Read the code you will
   describe; do not spec from memory.
2. Pick the folder: `specs/NNNN-short-slug/`, where NNNN is the highest existing number plus one (start at `0001`),
   and the slug is a few lowercase words joined by `-`.
3. Write three files:
   - `requirements.md`: the problem and who has it (link the ticket), what changes for them, **acceptance
     criteria** as a numbered list of checks a reviewer can verify, and what is explicitly out of scope.
   - `design.md`: how it will work (components, data, contracts, config), **alternatives rejected and why**, risks,
     rollout and rollback, and every path of `.agents/protected-paths.txt` the work will touch (those need a human).
   - `tasks.md`: a checklist of small steps (`- [ ] 1. ...`), each one finishable in a single session and pull
     request, each naming the gate that proves it done (a test, a command from AGENTS.md "Gates", a manual check).
4. Mark anything you could not decide as an open question at the end of `requirements.md` or `design.md`, rather
   than guessing.
5. Stop. Show the human the three files and wait for review before any implementation starts.
