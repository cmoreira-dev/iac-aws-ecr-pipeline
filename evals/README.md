# Evals

Prompts are code, so they are tested. This repo ships no prompt and no model instructions: it is a Terraform module.
What steers agents here is `AGENTS.md`, the shared skills and `.agents/protected-paths.txt`; the `agent-guard`
workflow's layout job checks them on every pull request (the eval of the agent setup, `scripts/agent_guard.py` in the
org `.github` repo).

The behavioural checks of the module are `ci.yml` (`tofu fmt`, `tofu validate`) and the consumer's plan when a new tag
is rolled out. Add `tofu test` files under the module when a rule (a guard, a condition) deserves a regression test.
