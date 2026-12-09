variable "name" {
  description = "Name prefix for resources, e.g. twp-dev."
  type        = string
}

variable "subnet_id" {
  description = "Subnet to launch the instance in."
  type        = string
}

variable "security_group_ids" {
  description = "Security groups to attach to the instance."
  type        = list(string)
}

variable "instance_profile_name" {
  description = "IAM instance profile (must allow SSM)."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t3.micro", "t3.small", "t3.medium"], var.instance_type)
    error_message = "instance_type must be t3.micro, t3.small or t3.medium (cost control)."
  }
}

variable "root_volume_size" {
  description = "Root volume size in GiB."
  type        = number
  default     = 10

  validation {
    condition     = var.root_volume_size >= 8 && var.root_volume_size <= 30
    error_message = "root_volume_size must be between 8 and 30 GiB."
  }
}

variable "associate_public_ip" {
  description = "Give the instance a public IPv4 address (costs $0.005/hr). Needed in a public subnet without NAT."
  type        = bool
  default     = true
}

variable "app_image" {
  description = "Container image for the demo web app."
  type        = string
  default     = "public.ecr.aws/nginx/nginx:stable-alpine"
}

variable "environment" {
  description = "Environment name shown on the demo page."
  type        = string
}

variable "root_volume_tags" {
  description = "Extra tags for the root volume, e.g. { Backup = \"daily\" } to opt into DLM snapshots."
  type        = map(string)
  default     = {}
}
