# iac-aws-ecr-pipeline

Reusable Terraform module for the Docker image build & push pipeline to
AWS ECR via GitHub Actions, used by any product in the `cmoreira-dev` org —
not specific to one repo/product. Creates:

- An **ECR repository creation template** (`CREATE_ON_PUSH`) per product —
  components (`api`, `ui`, `worker`, ...) under a product are created
  automatically by AWS on first push, without needing an
  `aws_ecr_repository` per component.
- A **lifecycle policy** (keep the N most recent tagged images, expire untagged
  ones after X days), on the creation template and on existing repositories under the product prefixes.
- The registry's **scanning configuration** (scan on push, `BASIC` or
  `ENHANCED` level).
- The GitHub Actions **OIDC identity provider** (`token.actions.githubusercontent.com`).
- An **IAM role** assumable via OIDC by the GitHub repos listed in
  `github_repos`, with push permission scoped by product-prefix wildcard
  (includes `ecr:CreateRepository`, required for create-on-push).

Decision details (why OIDC instead of access keys, why create-on-push
instead of a repo per component, why not Crossplane) are in
the project's design notes.

## Requirements

`CREATE_ON_PUSH` in `aws_ecr_repository_creation_template` only exists from
the `hashicorp/aws` provider **v6.28.0** onward (it was
`PULL_THROUGH_CACHE`/`REPLICATION` before that) — the module already pins
this in `providers.tf` (`>= 6.28.0, < 7.0.0`). Validated with `tofu init` +
`tofu validate` (OpenTofu, compatible with the same HCL syntax).

## Usage

This module is meant to be consumed via Terragrunt from
`<live-infra-repo>`, pointing `source` at this repo:

```hcl
# <live-infra-repo>/aws/<account>/<region>/ecr/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("terragrunt.hcl")
}

terraform {
  source = "git::git@github.com:cmoreira-dev/iac-aws-ecr-pipeline.git//module?ref=v0.1.0"
}

inputs = {
  ecr_products = ["app-a"]

  github_repos = [
    "<org>/<app-a-api>",
    "<org>/<app-a-ui>",
  ]
}
```

`aws_region` already comes from the `inputs` of live-infra's root
`terragrunt.hcl`.

## Releases

Consumers pin a semver tag (`?ref=vX.Y.Z`), never `main`: an unpinned ref
rolls out on whatever run of the consumer comes next, without a plan of its
own.

1. Merge the change to `main` through a PR.
2. Tag the merge commit and push the tag: `git tag vX.Y.Z && git push origin vX.Y.Z`.
   Use semver: patch for fixes and docs, minor for new inputs or resources,
   major for breaking input changes or destroys.
3. Renovate (terragrunt manager, `github-tags` datasource) opens the bump PR
   in live-infra. It only detects tag refs, not branches or commit SHAs.
   Merging that PR runs the apply, so read its plan first.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `aws_region` | yes | — | AWS region |
| `ecr_products` | yes | — | Product prefixes (folders) in ECR |
| `github_repos` | yes | — | `"org/repo"` repos authorized to assume the role, restricted to `main` |
| `image_tag_mutability` | no | `IMMUTABLE` | Tag mutability on repos created via template |
| `lifecycle_keep_tagged_count` | no | `2` | Most recent tagged images kept per repository; older ones expire. Must cover every tag still deployed |
| `lifecycle_untagged_expire_days` | no | `14` | Expiration for untagged images |
| `lifecycle_manage_existing_repos` | no | `true` | Also attach the lifecycle policy to repositories that already exist (the template only covers new ones) |
| `ecr_scan_type` | no | `BASIC` | `BASIC` (Inspector Classic, free) or `ENHANCED` (Inspector v2, cost per image) |
| `github_oidc_thumbprint` | no | current GitHub thumbprint | Only change if GitHub rotates the certificate |
| `iam_role_name` | no | `gha-cmoreira-dev-ecr-push` | IAM role name |

## Outputs

| Name | Use |
|---|---|
| `role_arn` | Set as `AWS_ROLE_ARN` in Actions Variables (org level, if possible) |
| `oidc_provider_arn` | Reference, rarely needs to be consumed |
| `ecr_products` | Echo of the configured prefixes |

## Pending / things to validate before considering this done

- [ ] If a GitHub Actions OIDC provider already exists in the account
      (created manually or by another stack), import it instead of applying
      directly — see the comment in `module/oidc.tf`.
- [ ] Validate end-to-end that `ecr:CreateRepository` scoped by prefix
      wildcard is enough for `CREATE_ON_PUSH` to work — AWS's docs don't make
      it 100% explicit that this is the exact permission the pushing
      principal needs.
- [ ] Decide `BASIC` vs `ENHANCED` for `ecr_scan_type`.
- [x] Release tag convention: `vX.Y.Z` (see [Releases](#releases)).
