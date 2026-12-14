variable "name" {
  description = "Name prefix for resources, e.g. twp-dev."
  type        = string
}

variable "vpc_id" {
  description = "VPC in which to create the application security group."
  type        = string
}

variable "app_port" {
  description = "TCP port the application listens on."
  type        = number
  default     = 80

  validation {
    condition     = var.app_port > 0 && var.app_port < 65536 && var.app_port != 22
    error_message = "app_port must be a valid TCP port and must not be 22."
  }
}

variable "app_ingress_cidrs" {
  description = "IPv4 CIDRs allowed to reach app_port. Empty means no inbound access."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.app_ingress_cidrs : can(cidrhost(c, 0))])
    error_message = "Every entry in app_ingress_cidrs must be a valid IPv4 CIDR."
  }
}
