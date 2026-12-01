output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.this.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.this.cidr_block
}

output "availability_zones" {
  description = "Availability Zones in use"
  value       = local.azs
}

output "public_subnet_ids" {
  description = "Public subnet IDs (for the Load Balancer), ordered like availability_zones"
  value       = [for az in local.azs : aws_subnet.public[az].id]
}

output "private_app_subnet_ids" {
  description = "Private subnet IDs for the application instances (Auto Scaling Group)"
  value       = [for az in local.azs : aws_subnet.private_app[az].id]
}

output "private_db_subnet_ids" {
  description = "Private subnet IDs dedicated to the database (used by the database module's subnet group)"
  value       = [for az in local.azs : aws_subnet.private_db[az].id]
}

output "nat_public_ips" {
  description = "Public IPs of the NAT Gateway(s) (empty if NAT is disabled)"
  value       = [for eip in aws_eip.nat : eip.public_ip]
}
