variable "region" {
  description = "AWS region for the state bucket."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name, used in resource names and tags."
  type        = string
  default     = "terraform-aws-web-platform"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project))
    error_message = "Project must contain only lowercase letters, numbers and hyphens."
  }
}

variable "owner" {
  description = "Owner tag value."
  type        = string
  default     = "joyjeet"
}

variable "noncurrent_version_days" {
  description = "Days to keep old versions of state files before they expire."
  type        = number
  default     = 90
}

variable "github_repository" {
  description = "GitHub repository (owner/name) allowed to assume the CI roles."
  type        = string
  default     = "joyjeetchakraborty/terraform-aws-web-platform"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$", var.github_repository))
    error_message = "github_repository must look like owner/name."
  }
}

variable "ci_apply_environment" {
  description = "GitHub environment whose jobs may assume the apply role (protected by required reviewers)."
  type        = string
  default     = "dev"
}

variable "github_owner_id" {
  description = "Numeric ID of the GitHub repository owner (used in GitHub's immutable OIDC subject)."
  type        = string
  default     = "52000442"

  validation {
    condition     = can(regex("^[0-9]+$", var.github_owner_id))
    error_message = "github_owner_id must be numeric."
  }
}

variable "github_repository_id" {
  description = "Numeric ID of the GitHub repository (used in GitHub's immutable OIDC subject)."
  type        = string
  default     = "1481593885"

  validation {
    condition     = can(regex("^[0-9]+$", var.github_repository_id))
    error_message = "github_repository_id must be numeric."
  }
}
