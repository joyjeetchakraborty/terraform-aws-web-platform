variable "name" {
  description = "Name prefix for resources, e.g. twp-dev."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC. Prefix length must be /16 to /20."
  type        = string
  default     = "10.20.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && tonumber(split("/", var.vpc_cidr)[1]) >= 16 && tonumber(split("/", var.vpc_cidr)[1]) <= 20
    error_message = "vpc_cidr must be a valid IPv4 CIDR with a prefix length between /16 and /20."
  }
}

variable "az_count" {
  description = "Number of Availability Zones to use (one public and one private subnet each)."
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "enable_nat_gateway" {
  description = "Create a single NAT gateway for private subnets. Costs about $33/month while it exists."
  type        = bool
  default     = false
}

variable "enable_flow_logs" {
  description = "Send VPC flow logs to a dedicated S3 bucket."
  type        = bool
  default     = true
}

variable "flow_logs_traffic_type" {
  description = "Which traffic to log: ACCEPT, REJECT or ALL."
  type        = string
  default     = "ALL"

  validation {
    condition     = contains(["ACCEPT", "REJECT", "ALL"], var.flow_logs_traffic_type)
    error_message = "flow_logs_traffic_type must be ACCEPT, REJECT or ALL."
  }
}

variable "flow_logs_retention_days" {
  description = "Days to keep flow log objects before they expire."
  type        = number
  default     = 30

  validation {
    condition     = var.flow_logs_retention_days >= 1
    error_message = "flow_logs_retention_days must be at least 1."
  }
}

variable "flow_logs_force_destroy" {
  description = "Allow destroy to empty the flow logs bucket. true only in non-production."
  type        = bool
  default     = false
}
