output "instance_id" {
  description = "ID of the application instance."
  value       = aws_instance.app.id
}

output "public_ip" {
  description = "Public IPv4 address (null if none)."
  value       = aws_instance.app.public_ip
}

output "public_dns" {
  description = "Public DNS name (empty if none)."
  value       = aws_instance.app.public_dns
}

output "ami_id" {
  description = "AMI the instance was launched from."
  value       = aws_instance.app.ami
}
