output "db_endpoint" {
  description = "Address of the database (resolves to a private IP, reachable only from the application tier)"
  value       = aws_db_instance.this.address
}

output "db_port" {
  description = "Port of the database"
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Name of the initial database"
  value       = aws_db_instance.this.db_name
}

output "db_username" {
  description = "Master user name"
  value       = aws_db_instance.this.username
}

output "db_password" {
  description = "Generated master password (sensitive)"
  value       = random_password.master.result
  sensitive   = true
}

output "db_subnet_group_name" {
  description = "Name of the DB subnet group"
  value       = aws_db_subnet_group.this.name
}
