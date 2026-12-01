variable "name" {
  description = "Name prefix for all resources, following <project>-<environment> (e.g. cloud5-dev)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC the security groups belong to"
  type        = string
}

variable "app_port" {
  description = "Port the application listens on (traffic from the Load Balancer to the instances)"
  type        = number
  default     = 80

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "app_port must be between 1 and 65535."
  }
}

variable "db_port" {
  description = "Database port (3306 for MySQL/MariaDB, 5432 for PostgreSQL)"
  type        = number
  default     = 3306

  validation {
    condition     = var.db_port >= 1 && var.db_port <= 65535
    error_message = "db_port must be between 1 and 65535."
  }
}

variable "alb_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the Load Balancer over HTTP (the project requires the whole Internet)"
  type        = list(string)
  default     = ["0.0.0.0/0"]

  validation {
    condition     = length(var.alb_ingress_cidrs) > 0 && alltrue([for c in var.alb_ingress_cidrs : can(cidrnetmask(c))])
    error_message = "alb_ingress_cidrs must be a non-empty list of valid IPv4 CIDR blocks."
  }
}

variable "tags" {
  description = "Extra tags applied to every resource of the module (on top of the provider default_tags)"
  type        = map(string)
  default     = {}
}
