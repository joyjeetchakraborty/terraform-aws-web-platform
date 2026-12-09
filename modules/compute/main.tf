# Latest Amazon Linux 2023 AMI, published by AWS as a public SSM parameter.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "app" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = var.security_group_ids
  iam_instance_profile        = var.instance_profile_name
  associate_public_ip_address = var.associate_public_ip
  monitoring                  = false # detailed monitoring costs extra

  credit_specification {
    cpu_credits = "standard" # cap at baseline instead of billing surplus burst credits
  }

  user_data = templatefile("${path.module}/templates/user_data.sh.tftpl", {
    name        = var.name
    environment = var.environment
    app_image   = var.app_image
  })
  user_data_replace_on_change = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 only
    http_put_response_hop_limit = 2          # allows containers to reach IMDS
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
    tags                  = merge({ Name = "${var.name}-app-root" }, var.root_volume_tags)
  }

  tags = { Name = "${var.name}-app" }

  lifecycle {
    # A new AMI release should not replace a running instance on the next plan.
    ignore_changes = [ami]
  }
}
