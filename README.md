# terraform-aws-web-platform

Modular, reusable Terraform that provisions a secure, low-cost AWS environment for a small containerised web application.

**Status:** 🚧 In progress — Phase 0 (repository setup)

## Planned features
- Separate `dev` and `prod` environments built from the same modules
- S3 remote state with native locking (no DynamoDB)
- VPC across two AZs; NAT gateway and ALB behind cost flags (off by default)
- EC2 access through SSM Session Manager — no SSH keys, no port 22
- EBS snapshot lifecycle, CloudWatch alarms and cost guardrails
- GitHub Actions CI: fmt, validate, TFLint, security scan, plan on PR, approval-gated apply — authenticated with OIDC, no stored AWS keys

## License
MIT
