output "state_bucket_name" {
  description = "Name of the Terraform state bucket."
  value       = aws_s3_bucket.state.id
}

output "state_bucket_region" {
  description = "Region of the Terraform state bucket."
  value       = var.region
}

output "backend_config_example" {
  description = "Backend block to use in envs/<env>/backend.tf."
  value       = <<-EOT
    terraform {
      backend "s3" {
        bucket       = "${aws_s3_bucket.state.id}"
        key          = "<env>/terraform.tfstate"
        region       = "${var.region}"
        encrypt      = true
        use_lockfile = true
      }
    }
  EOT
}

output "github_plan_role_arn" {
  description = "Role assumed by GitHub Actions for terraform plan."
  value       = aws_iam_role.gh_plan.arn
}

output "github_apply_role_arn" {
  description = "Role assumed by GitHub Actions for apply/destroy (protected environment only)."
  value       = aws_iam_role.gh_apply.arn
}
