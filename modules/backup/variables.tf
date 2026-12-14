variable "name" {
  description = "Name prefix for resources, e.g. twp-dev."
  type        = string
}

variable "target_tags" {
  description = "Volumes carrying all of these tags are snapshotted by DLM."
  type        = map(string)
  default     = { Backup = "daily" }
}

variable "snapshot_time" {
  description = "Daily snapshot start time in UTC (HH:MM). DLM starts within one hour of this time."
  type        = string
  default     = "03:00"

  validation {
    condition     = can(regex("^([01][0-9]|2[0-3]):[0-5][0-9]$", var.snapshot_time))
    error_message = "snapshot_time must be HH:MM in 24-hour UTC, e.g. 03:00."
  }
}

variable "retain_count" {
  description = "Number of daily snapshots to keep per volume."
  type        = number
  default     = 7

  validation {
    condition     = var.retain_count >= 1 && var.retain_count <= 30
    error_message = "retain_count must be between 1 and 30."
  }
}

variable "bucket_force_destroy" {
  description = "Allow terraform destroy to delete the backup bucket even if it holds objects. Use true only in non-production environments."
  type        = bool
  default     = false
}

variable "noncurrent_version_days" {
  description = "Days to keep old object versions in the backup bucket."
  type        = number
  default     = 30
}
