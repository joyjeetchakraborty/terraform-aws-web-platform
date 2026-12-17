variable "region" {
  description = "AWS region."
  type        = string
  default     = "us-east-1"
}

variable "project" {
  description = "Project name for tags."
  type        = string
  default     = "terraform-aws-web-platform"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Owner tag value."
  type        = string
  default     = "joyjeet"
}

variable "name_prefix" {
  description = "Short prefix for resource names."
  type        = string
  default     = "twp"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "enable_nat_gateway" {
  description = "Create a NAT gateway (costs money while it exists)."
  type        = bool
  default     = false
}

variable "app_ingress_cidrs" {
  description = "IPv4 CIDRs allowed to reach the app port."
  type        = list(string)
  default     = []
}

variable "instance_type" {
  description = "EC2 instance type for the app host."
  type        = string
  default     = "t3.micro"
}

variable "snapshot_time" {
  description = "Daily DLM snapshot time in UTC (HH:MM)."
  type        = string
  default     = "03:00"
}

variable "alarm_email" {
  description = "Alarm notification email. Set via TF_VAR_alarm_email; never commit it."
  type        = string
  default     = null
  sensitive   = true
}
