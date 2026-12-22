# iac-aws-ecr-pipeline: ECR and the GitHub Actions OIDC role for image build and push

Reusable OpenTofu/Terraform module for the image build-and-push pipeline to AWS ECR via GitHub Actions: an ECR repository creation template (`CREATE_ON_PUSH`) per product, lifecycle policies, the registry scanning configuration, the GitHub Actions OIDC identity provider, and the IAM role the listed repos assume to push.

This repo is PUBLIC: no IPs, hostnames, domains, account or client ids, node names, secret paths or private repo
names in code, docs or commits. Environment values live in the consumer's Terragrunt inputs, never here.

## Map

| Path | What |
|---|---|
| `module/` | the module (inputs in `variables.tf`) |
| `docs/` | module docs (Backstage TechDocs, `mkdocs.yml`), product, decisions, log |
| `.github/workflows/ci.yml` | the gates below on every pull request |
| `renovate.json` | provider bumps |

Providers: `hashicorp/aws` `>= 6.28.0, < 7.0.0` (`CREATE_ON_PUSH` needs 6.28.0); OpenTofu `>= 1.5.0`.

## Gates

```bash
tofu fmt -check -recursive
(cd module && tofu init -backend=false -input=false && tofu validate)
```

CI runs the same in `.github/workflows/ci.yml`. Do not commit `.terraform/`; a `.terraform.lock.hcl` changed only
by a local `init` is not part of the change.

## Conventions

- Consumers pin a semver tag (`?ref=vX.Y.Z`), never `main`. Release: merge to `main` through a pull request, then tag
  the merge commit (`git tag vX.Y.Z && git push origin vX.Y.Z`): patch for fixes and docs, minor for new inputs or
  resources, major for breaking input changes or anything that destroys. Renovate opens the bump in the consumer,
  and merging that bump applies it, so its plan is the real review.
- Every input documented in [docs/index.md](docs/index.md) when it is added or changed.
- Code, comments, docs and commit messages in English.

## Guardrails

- The IAM role trust (`module/iam.tf`) and the OIDC provider (`module/oidc.tf`) decide who can push images: keep the trust scoped to the listed repos on `main`, and push permissions scoped to the product prefixes. Never widen a condition to a wildcard repo or branch.
- No static access keys: OIDC only.
- Lifecycle rules delete images: `lifecycle_keep_tagged_count` must cover every tag still deployed.
- If an OIDC provider already exists in the account, import it instead of creating a second one (see the comment in `module/oidc.tf`).
- Paths in `.agents/protected-paths.txt` need a human sign-off: the module itself (a consumer applies it), CI and
  the agent files. `agent-guard` fails on them and ai-review sends the pull request to a human.

## Docs and memory

- [docs/index.md](docs/index.md): inputs, rules, adoption. [docs/PRODUCT.md](docs/PRODUCT.md): what it is for.
- [docs/adr/](docs/adr/): decisions. [docs/LOG.md](docs/LOG.md): what shipped and how it was checked.
- [specs/](specs/README.md) for features; [evals/](evals/README.md).
- Skills: `.agents/skills/` (`write-spec`, `start-task`, `finish-task`).
