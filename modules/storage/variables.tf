variable "name" {
  description = "Name prefix for the bucket, following <project>-<environment> (e.g. cloud5-dev)"
  type        = string
}

variable "aws_region" {
  description = "Region of the bucket"
  type        = string
}

variable "noncurrent_version_expiration_days" {
  description = "Days after which old (non-current) object versions are deleted"
  type        = number
  default     = 30

  validation {
    condition     = var.noncurrent_version_expiration_days >= 1
    error_message = "noncurrent_version_expiration_days must be at least 1."
  }
}

variable "logs_expiration_days" {
  description = "Days after which objects under logs/ are deleted"
  type        = number
  default     = 90

  validation {
    condition     = var.logs_expiration_days >= 1
    error_message = "logs_expiration_days must be at least 1."
  }
}

variable "tags" {
  description = "Tags put on the bucket (values must not contain commas)"
  type        = map(string)
  default     = {}
}
