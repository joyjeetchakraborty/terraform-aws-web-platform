output "app_security_group_id" {
  description = "ID of the application security group."
  value       = aws_security_group.app.id
}

output "instance_profile_name" {
  description = "Name of the EC2 instance profile."
  value       = aws_iam_instance_profile.ec2.name
}

output "instance_role_name" {
  description = "Name of the EC2 IAM role (attach extra policies to this)."
  value       = aws_iam_role.ec2.name
}
