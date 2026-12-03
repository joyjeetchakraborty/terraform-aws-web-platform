# CLAUDE.md — terraform-aws-web-platform

## Hard constraints (never break these)
- Never run `terraform apply` or `terraform destroy` without explicit approval in the conversation.
- Never commit state files, plans, credentials, access keys or secret tfvars.
- No SSH key pairs and no inbound port 22. Instance access is through SSM Session Manager only.
- Costly resources stay behind flags that default to off: `enable_nat_gateway = false`, `enable_alb = false`.
- No hardcoded account IDs, regions or AMI IDs. Region is a variable (default `us-east-1`).
- Pin Terraform (`~> 1.17`) and the AWS provider versions; commit `.terraform.lock.hcl`.
- Encrypt EBS and S3 (SSE-S3, not customer-managed KMS). Block S3 public access. Require IMDSv2.
- Every resource is tagged through provider `default_tags`.
- Never add links to Claude conversation or session histories in commits, PRs, issues, release notes or docs.

## Workflow
- Branches: `feature/*` → PR to `develop` → PR to `main`. No direct pushes to `main` or `develop`.
- Before every commit: `terraform fmt -recursive`, `terraform validate`, `tflint`.
- Releases are tagged from `main` (v1.0.0, v1.1.0, ...).
- Every apply session ends with destroy the same day.

## Layout
- `bootstrap/` — S3 state bucket (applied once, local state)
- `modules/` — network, security, compute, backup, edge, guardrails
- `envs/dev`, `envs/prod` — call the modules with different settings
- `tests/` — `terraform test` files
- `.github/workflows/` — CI, apply, destroy
