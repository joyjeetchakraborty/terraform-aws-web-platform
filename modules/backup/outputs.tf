output "dlm_policy_id" {
  description = "ID of the DLM lifecycle policy."
  value       = aws_dlm_lifecycle_policy.daily.id
}

output "backup_bucket_name" {
  description = "Name of the S3 backup bucket."
  value       = aws_s3_bucket.backup.id
}
