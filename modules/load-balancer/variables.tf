variable "name" {
  description = "Name prefix for all resources, following <project>-<environment> (e.g. cloud5-dev)"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC of the target group"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets in which the Load Balancer is placed (at least 2, in different AZs)"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "An Application Load Balancer needs at least 2 subnets in different Availability Zones."
  }
}

variable "alb_security_group_id" {
  description = "Security group attached to the Load Balancer"
  type        = string
}

variable "app_port" {
  description = "Port the application listens on (target group port)"
  type        = number
  default     = 80

  validation {
    condition     = var.app_port >= 1 && var.app_port <= 65535
    error_message = "app_port must be between 1 and 65535."
  }
}

variable "health_check_path" {
  description = "HTTP path used by the target group health check (must return 200-399)"
  type        = string
  default     = "/"

  validation {
    condition     = startswith(var.health_check_path, "/")
    error_message = "health_check_path must start with a slash."
  }
}

variable "enable_deletion_protection" {
  description = "Protect the Load Balancer against deletion (keep false so terraform destroy works)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Extra tags applied to every resource of the module (on top of the provider default_tags)"
  type        = map(string)
  default     = {}
}
