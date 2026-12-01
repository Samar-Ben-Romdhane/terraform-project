# Partial backend configuration. Backend blocks cannot use variables, so the
# bucket name (unique per AWS account) is passed at init time:
#
#   terraform init -backend-config="bucket=${TF_STATE_BUCKET}"
#
# use_lockfile = native S3 state locking (no DynamoDB table needed).
terraform {
  backend "s3" {
    key          = "prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
