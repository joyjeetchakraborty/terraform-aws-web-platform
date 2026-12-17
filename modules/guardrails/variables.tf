variable "name" {
  description = "Prefix for resource names, e.g. twp-dev."
  type        = string
}

variable "instance_id" {
  description = "EC2 instance to watch."
  type        = string
}

variable "alarm_email" {
  description = "Email address subscribed to alarm notifications. Null = no subscription."
  type        = string
  default     = null
  sensitive   = true
}

variable "cpu_high_threshold" {
  description = "Average CPU % that triggers the high-CPU alarm."
  type        = number
  default     = 80
}

variable "cpu_credit_low_threshold" {
  description = "CPU credit balance below which the low-credit alarm fires (t3 standard mode throttles at 0)."
  type        = number
  default     = 20
}

variable "cpu_baseline_percent" {
  description = "Baseline CPU % of the instance type (t3.micro = 10, t3.small/medium = 20). Above it, credits are spent."
  type        = number
  default     = 10
}
