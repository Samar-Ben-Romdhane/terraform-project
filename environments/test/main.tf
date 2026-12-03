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

module "compute" {
  source = "../../modules/compute"

  name                  = local.name_prefix
  private_subnet_ids    = module.network.private_app_subnet_ids
  app_security_group_id = module.security.app_security_group_id
  target_group_arn      = module.load_balancer.target_group_arn

  app_source  = file("${path.module}/../../app/server.py")
  app_port    = var.app_port
  app_version = var.app_version

  instance_type         = var.instance_type
  min_size              = var.min_size
  max_size              = var.max_size
  instance_profile_name = var.instance_profile_name

  tags = local.common_tags
}

module "database" {
  source = "../../modules/database"

  name                  = local.name_prefix
  private_db_subnet_ids = module.network.private_db_subnet_ids
  db_security_group_id  = module.security.db_security_group_id
  port                  = var.db_port

  instance_class    = var.db_instance_class
  engine_version    = var.db_engine_version
  multi_az          = var.db_multi_az
  storage_encrypted = var.db_storage_encrypted
}

module "storage" {
  source = "../../modules/storage"

  name       = local.name_prefix
  aws_region = var.aws_region
  tags       = local.common_tags
}
