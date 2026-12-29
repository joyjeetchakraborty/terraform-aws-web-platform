output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "azs" {
  description = "Availability Zones in use."
  value       = local.azs
}

output "public_subnet_ids" {
  description = "IDs of the public subnets, one per AZ."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets, one per AZ."
  value       = aws_subnet.private[*].id
}

output "nat_gateway_id" {
  description = "ID of the NAT gateway, or null when disabled."
  value       = try(aws_nat_gateway.this[0].id, null)
}

output "flow_logs_bucket_name" {
  description = "S3 bucket receiving VPC flow logs (null when disabled)."
  value       = try(aws_s3_bucket.flow_logs[0].bucket, null)
}

output "flow_log_id" {
  description = "VPC flow log ID (null when disabled)."
  value       = try(aws_flow_log.this[0].id, null)
}
