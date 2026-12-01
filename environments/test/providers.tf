terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Project, Environment, Owner and ManagedBy on every taggable resource.
  default_tags {
    tags = local.common_tags
  }
}
