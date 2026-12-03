variable "name" {
  description = "Name prefix for all resources, following <project>-<environment> (e.g. cloud5-dev)"
  type        = string
}

variable "private_db_subnet_ids" {
  description = "Private subnets dedicated to the database (at least 2, in different AZs)"
  type        = list(string)

  validation {
    condition     = length(var.private_db_subnet_ids) >= 2
    error_message = "A DB subnet group needs at least 2 subnets in different Availability Zones."
  }
}

variable "db_security_group_id" {
  description = "Security group of the database (accepts connections from the application tier only)"
  type        = string
}

variable "engine_version" {
  description = "MySQL version, major.minor (e.g. 8.4) or full (e.g. 8.4.3); also selects the parameter group family"
  type        = string
  default     = "8.4"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+(\\.[0-9]+)?$", var.engine_version))
    error_message = "engine_version must look like 8.4 or 8.4.3."
  }
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = startswith(var.instance_class, "db.")
    error_message = "instance_class must start with db. (for example db.t3.micro)."
  }
}

variable "allocated_storage" {
  description = "Storage in GiB"
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20 && var.allocated_storage <= 100
    error_message = "allocated_storage must be between 20 and 100 GiB."
  }
}

variable "db_name" {
  description = "Name of the initial database"
  type        = string
  default     = "appdb"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,63}$", var.db_name))
    error_message = "db_name must start with a letter and contain only letters, digits and underscores."
  }
}

variable "username" {
  description = "Master user name (the password is generated, never written in the code)"
  type        = string
  default     = "dbadmin"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,15}$", var.username))
    error_message = "username must start with a letter and contain at most 16 letters, digits or underscores."
  }
}

variable "port" {
  description = "Database port (must match the security group rule)"
  type        = number
  default     = 3306
}

variable "multi_az" {
  description = "Standby replica in a second AZ (higher availability, doubles the cost; may be refused by the Learner Lab)"
  type        = bool
  default     = false
}

variable "storage_encrypted" {
  description = "Encrypt the database storage at rest"
  type        = bool
  default     = true
}

variable "backup_retention_days" {
  description = "Days of automated backups (0 disables them)"
  type        = number
  default     = 1

  validation {
    condition     = var.backup_retention_days >= 0 && var.backup_retention_days <= 35
    error_message = "backup_retention_days must be between 0 and 35."
  }
}

variable "skip_final_snapshot" {
  description = "Do not take a final snapshot when the database is destroyed (keeps terraform destroy simple in a lab)"
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Protect the database against deletion (keep false so terraform destroy works)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags applied to every resource of the module (on top of the provider default_tags)"
  type        = map(string)
  default     = {}
}
