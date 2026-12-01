module "network" {
  source = "../../modules/network"

  name       = local.name_prefix
  aws_region = var.aws_region
  vpc_cidr   = var.vpc_cidr
  az_count   = var.az_count

  enable_nat_gateway = var.enable_nat_gateway
  single_nat_gateway = var.single_nat_gateway
  enable_s3_endpoint = var.enable_s3_endpoint
}

module "security" {
  source = "../../modules/security"

  name              = local.name_prefix
  vpc_id            = module.network.vpc_id
  app_port          = var.app_port
  db_port           = var.db_port
  alb_ingress_cidrs = var.alb_ingress_cidrs
}

module "load_balancer" {
  source = "../../modules/load-balancer"

  name                  = local.name_prefix
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  app_port              = var.app_port
  health_check_path     = var.health_check_path
}
