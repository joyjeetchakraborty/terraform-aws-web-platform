output "vpc_id" {
  description = "VPC ID."
  value       = module.network.vpc_id
}

output "azs" {
  description = "Availability Zones in use."
  value       = module.network.azs
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs."
  value       = module.network.private_subnet_ids
}

output "nat_gateway_id" {
  description = "NAT gateway ID (null when disabled)."
  value       = module.network.nat_gateway_id
}

output "app_security_group_id" {
  description = "Application security group ID."
  value       = module.security.app_security_group_id
}

output "instance_profile_name" {
  description = "EC2 instance profile name."
  value       = module.security.instance_profile_name
}

output "instance_id" {
  description = "App instance ID (use with aws ssm start-session --target)."
  value       = module.compute.instance_id
}

output "app_url" {
  description = "URL of the demo page."
  value       = "http://${module.compute.public_dns}"
}

output "dlm_policy_id" {
  description = "DLM lifecycle policy ID."
  value       = module.backup.dlm_policy_id
}

output "backup_bucket_name" {
  description = "S3 backup bucket name."
  value       = module.backup.backup_bucket_name
}

output "alarm_topic_arn" {
  description = "SNS topic for alarm notifications."
  value       = module.guardrails.alarm_topic_arn
}

output "flow_logs_bucket_name" {
  description = "S3 bucket receiving VPC flow logs."
  value       = module.network.flow_logs_bucket_name
}
