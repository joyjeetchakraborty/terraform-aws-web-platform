data "aws_partition" "current" {}

# --- IAM role for EC2 (SSM Session Manager, no SSH keys) ---------------------

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    sid     = "EC2AssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ec2" {
  name               = "${var.name}-ec2-role"
  description        = "EC2 instance role for ${var.name}: SSM Session Manager access."
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.name}-ec2-profile"
  role = aws_iam_role.ec2.name
}

# --- Application security group ----------------------------------------------

resource "aws_security_group" "app" {
  #checkov:skip=CKV2_AWS_5:False positive - attached to the instance in the compute module; Checkov cannot follow cross-module references.
  name        = "${var.name}-app-sg"
  description = "Application instances: inbound on the app port only, no SSH."
  vpc_id      = var.vpc_id

  tags = { Name = "${var.name}-app-sg" }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "app" {
  for_each = toset(var.app_ingress_cidrs)

  security_group_id = aws_security_group.app.id
  description       = "App port from ${each.value}"
  ip_protocol       = "tcp"
  from_port         = var.app_port
  to_port           = var.app_port
  cidr_ipv4         = each.value
}

resource "aws_vpc_security_group_egress_rule" "all" {
  security_group_id = aws_security_group.app.id
  description       = "All outbound (SSM endpoints, OS and container registries)"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
