output "vpc_id" {
  description = "ID of the VPC"
  value       = module.network.vpc_id
}

output "availability_zones" {
  description = "Availability Zones in use"
  value       = module.network.availability_zones
}

output "public_subnet_ids" {
  description = "Public subnet IDs (Load Balancer)"
  value       = module.network.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Private subnet IDs (application instances)"
  value       = module.network.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Private subnet IDs (database)"
  value       = module.network.private_db_subnet_ids
}

output "nat_public_ips" {
  description = "NAT Gateway public IPs (empty if disabled)"
  value       = module.network.nat_public_ips
}

output "alb_dns_name" {
  description = "Public DNS name of the Load Balancer"
  value       = module.load_balancer.alb_dns_name
}

output "alb_url" {
  description = "URL of the application (HTTP)"
  value       = "http://${module.load_balancer.alb_dns_name}"
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group"
  value       = module.compute.autoscaling_group_name
}

output "db_endpoint" {
  description = "Address of the database (private, reachable only from the application tier)"
  value       = module.database.db_endpoint
}

output "db_name" {
  description = "Name of the initial database"
  value       = module.database.db_name
}

output "db_username" {
  description = "Master user of the database"
  value       = module.database.db_username
}

output "db_password" {
  description = "Generated master password of the database (sensitive; also stored in the encrypted state)"
  value       = module.database.db_password
  sensitive   = true
}

output "assets_bucket_name" {
  description = "Name of the S3 bucket for resources, logs and backups"
  value       = module.storage.bucket_name
}
