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
  default     = "eu-west-2"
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
