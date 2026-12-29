locals {
  name = "${var.name_prefix}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name                    = local.name
  vpc_cidr                = var.vpc_cidr
  az_count                = 2
  enable_nat_gateway      = var.enable_nat_gateway
  flow_logs_force_destroy = true # dev only: lets destroy empty the bucket
}

module "security" {
  source = "../../modules/security"

  name              = local.name
  vpc_id            = module.network.vpc_id
  app_port          = 80
  app_ingress_cidrs = var.app_ingress_cidrs
}

module "compute" {
  source = "../../modules/compute"

  name                  = local.name
  environment           = var.environment
  subnet_id             = module.network.public_subnet_ids[0]
  security_group_ids    = [module.security.app_security_group_id]
  instance_profile_name = module.security.instance_profile_name
  instance_type         = var.instance_type
  root_volume_tags      = { Backup = "daily" }
}

module "backup" {
  source = "../../modules/backup"

  name                 = local.name
  target_tags          = { Backup = "daily" }
  snapshot_time        = var.snapshot_time
  retain_count         = 7
  bucket_force_destroy = true # dev only: lets destroy empty the bucket
}

module "guardrails" {
  source = "../../modules/guardrails"

  name        = local.name
  instance_id = module.compute.instance_id
  alarm_email = var.alarm_email
}
