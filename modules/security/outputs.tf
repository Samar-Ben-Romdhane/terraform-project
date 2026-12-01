output "alb_security_group_id" {
  description = "ID of the Load Balancer security group"
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "ID of the application instances security group (for the Launch Template)"
  value       = aws_security_group.app.id
}

output "db_security_group_id" {
  description = "ID of the database security group (for RDS)"
  value       = aws_security_group.db.id
}
