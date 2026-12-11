locals {
  # Shared by the creation template (new repos) and the per-repo policies below (existing repos).
  # Tagged images are the commit-SHA tags pushed by CI; their per-platform/attestation manifests are
  # untagged children that ECR keeps while the parent index is kept, and expires afterwards via rule 2.
  ecr_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep only the ${var.lifecycle_keep_tagged_count} most recent tagged images"
        selection = {
          tagStatus      = "tagged"
          tagPatternList = ["*"]
          countType      = "imageCountMoreThan"
          countNumber    = var.lifecycle_keep_tagged_count
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Expire untagged images after ${var.lifecycle_untagged_expire_days} days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = var.lifecycle_untagged_expire_days
        }
        action = { type = "expire" }
      },
    ]
  })
}

resource "aws_ecr_repository_creation_template" "product" {
  for_each = toset(var.ecr_products)

  prefix               = each.value
  description          = "Create-on-push for product ${each.value}"
  image_tag_mutability = var.image_tag_mutability
  applied_for          = ["CREATE_ON_PUSH"]

  encryption_configuration {
    encryption_type = "AES256"
  }

  lifecycle_policy = local.ecr_lifecycle_policy
}

resource "aws_ecr_registry_scanning_configuration" "this" {
  scan_type = var.ecr_scan_type

  rule {
    scan_frequency = "SCAN_ON_PUSH"
    repository_filter {
      filter      = "*"
      filter_type = "WILDCARD"
    }
  }
}

# The creation template only applies to repositories created after it changes, so existing
# repositories (created on push, outside Terraform) get the same policy attached here.
data "aws_ecr_repositories" "all" {}

resource "aws_ecr_lifecycle_policy" "existing" {
  # Only repositories under the product prefixes this module manages.
  for_each = var.lifecycle_manage_existing_repos ? toset([
    for n in data.aws_ecr_repositories.all.names : n
    if anytrue([for p in var.ecr_products : startswith(n, "${p}/")])
  ]) : toset([])

  repository = each.value
  policy     = local.ecr_lifecycle_policy
}
