variable "aws_region" {
  description = "AWS region (set to the region your lab allows)"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Short project name, used as a prefix in resource names (lowercase letters, digits, hyphens)"
  type        = string
  default     = "cloud5"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project_name))
    error_message = "project_name must be 3-20 characters: lowercase letters, digits and hyphens only."
  }
}

variable "owner" {
  description = "Owner of the resources (your name or team), used in the Owner tag"
  type        = string
  default     = "samar"
}

variable "bucket_suffix" {
  description = "Suffix that makes the state bucket name globally unique"
  type        = string
  default     = "-samar"
}
