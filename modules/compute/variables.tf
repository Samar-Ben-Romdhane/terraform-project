variable "name" {
  description = "Name prefix for all resources, following <project>-<environment> (e.g. cloud5-dev)"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnets of the application tier (at least 2, in different AZs)"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "At least 2 private subnets in different Availability Zones are required."
  }
}

variable "app_security_group_id" {
  description = "Security group of the application instances"
  type        = string
}

variable "target_group_arn" {
  description = "ARN of the Load Balancer target group the instances register in"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum (and initial) number of instances"
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 1
    error_message = "min_size must be at least 1."
  }
}

variable "max_size" {
  description = "Maximum number of instances"
  type        = number
  default     = 4

  validation {
    condition     = var.max_size >= var.min_size
    error_message = "max_size must be greater than or equal to min_size."
  }
}

variable "instance_profile_name" {
  description = "Existing IAM instance profile attached to the instances (the Learner Lab forbids creating IAM roles, use LabInstanceProfile)"
  type        = string
  default     = "LabInstanceProfile"
}

variable "health_check_grace_period" {
  description = "Seconds before the Auto Scaling Group starts judging a new instance by the Load Balancer health check"
  type        = number
  default     = 120
}

variable "cpu_target_percent" {
  description = "Average CPU utilisation the Auto Scaling Group tries to maintain"
  type        = number
  default     = 60

  validation {
    condition     = var.cpu_target_percent >= 1 && var.cpu_target_percent <= 100
    error_message = "cpu_target_percent must be between 1 and 100."
  }
}

variable "tags" {
  description = "Tags applied to the instances and volumes (provider default_tags do not reach instances launched by an Auto Scaling Group)"
  type        = map(string)
  default     = {}
}
