locals {
  # Naming convention: <project>-<environment>-<resource>
  name_prefix = "${var.project_name}-${var.environment}"

  # Mandatory tags: Project, Environment, Owner, ManagedBy
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }
}
