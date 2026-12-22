# Product: iac-aws-ecr-pipeline

**What:** Reusable OpenTofu/Terraform module for the image build-and-push pipeline to AWS ECR via GitHub Actions: an ECR repository creation template (`CREATE_ON_PUSH`) per product, lifecycle policies, the registry scanning configuration, the GitHub Actions OIDC identity provider, and the IAM role the listed repos assume to push.

**For whom:** the platform owner and every product repo of the org that builds images in GitHub Actions; applied by the live-infra repository.

**What good looks like:**
- a new component of a product pushes its first image without any Terraform change (create-on-push);
- only the listed repos, on `main`, can assume the push role;
- registries keep only the images still needed, so storage stays within budget.

**Out of scope:** building the images (the reusable build-and-push workflow) and deploying them.
