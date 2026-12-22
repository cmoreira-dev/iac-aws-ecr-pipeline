# Specs

One folder per feature, numbered in order: `specs/NNNN-short-slug/`.

| File | Holds |
|---|---|
| `requirements.md` | what and why, who it is for, acceptance criteria, out of scope |
| `design.md` | how it works, alternatives rejected and why, risks, protected paths touched |
| `tasks.md` | small steps an agent can finish in one session, each with the gate that proves it |

Write one with the `write-spec` skill (`.agents/skills/write-spec/`). Small fixes and dependency bumps need no spec.
When a spec ships, keep the folder: it records why the code looks the way it does. Shipped work is logged in
`docs/LOG.md`.
