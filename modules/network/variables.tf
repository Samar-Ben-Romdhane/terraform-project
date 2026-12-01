variable "name" {
  description = "Name prefix for all resources, following <project>-<environment> (e.g. cloud5-dev)"
  type        = string
}

variable "aws_region" {
  description = "Region of the VPC, used to build the S3 endpoint service name"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC (a /16 is expected)"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block, e.g. 10.20.0.0/16."
  }
}

variable "az_count" {
  description = "Number of Availability Zones to use (the project requires at least 2)"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "subnet_newbits" {
  description = "Extra prefix bits for each subnet (8 on a /16 gives /24 subnets)"
  type        = number
  default     = 8
}

variable "enable_nat_gateway" {
  description = "Create NAT Gateway(s) so private app subnets can reach the Internet. COSTS MONEY (hourly + data)."
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "Use one shared NAT Gateway (cheaper) instead of one per AZ (highly available). Only used if enable_nat_gateway = true."
  type        = bool
  default     = true
}

variable "enable_s3_endpoint" {
  description = "Create a free S3 Gateway VPC endpoint so private subnets reach S3 (and Amazon Linux package repos) without a NAT Gateway"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags applied to every resource of the module (on top of the provider default_tags)"
  type        = map(string)
  default     = {}
}
