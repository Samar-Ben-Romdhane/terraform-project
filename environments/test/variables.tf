variable "project_name" {
  description = "Short project name used as a prefix in resource names"
  type        = string
  default     = "cloud5"
}

variable "environment" {
  description = "Environment name: dev, test or prod"
  type        = string

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "owner" {
  description = "Owner of the resources (your name or team), used in the Owner tag"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "az_count" {
  description = "Number of Availability Zones (2 or 3)"
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Create NAT Gateway(s) for private subnets (costs money)"
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "One shared NAT Gateway (true) or one per AZ (false)"
  type        = bool
  default     = true
}

variable "enable_s3_endpoint" {
  description = "Create the free S3 gateway endpoint"
  type        = bool
  default     = true
}

variable "app_port" {
  description = "Port the application listens on (Load Balancer to instances)"
  type        = number
  default     = 80
}

variable "db_port" {
  description = "Database port (3306 MySQL/MariaDB, 5432 PostgreSQL)"
  type        = number
  default     = 3306
}

variable "alb_ingress_cidrs" {
  description = "CIDR blocks allowed to reach the Load Balancer over HTTP"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "health_check_path" {
  description = "HTTP path used by the target group health check"
  type        = string
  default     = "/"
}

variable "instance_type" {
  description = "EC2 instance type of the application servers"
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum (and initial) number of instances in the Auto Scaling Group"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of instances in the Auto Scaling Group"
  type        = number
  default     = 4
}

variable "instance_profile_name" {
  description = "Existing IAM instance profile for the instances (the Learner Lab forbids creating IAM roles)"
  type        = string
  default     = "LabInstanceProfile"
}

variable "app_version" {
  description = "Version label of the demo application; changing it rolls out new instances"
  type        = string
  default     = "1.0.0"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_engine_version" {
  description = "MySQL version of the database (major.minor)"
  type        = string
  default     = "8.4"
}

variable "db_multi_az" {
  description = "Standby database replica in a second Availability Zone"
  type        = bool
  default     = false
}

variable "db_storage_encrypted" {
  description = "Encrypt the database storage at rest"
  type        = bool
  default     = true
}
