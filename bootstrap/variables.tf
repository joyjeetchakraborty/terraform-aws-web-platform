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
