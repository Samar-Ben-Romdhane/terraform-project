output "state_bucket_name" {
  description = "Name of the S3 bucket that stores the Terraform state"
  value       = aws_s3_bucket.state.id
}

output "aws_region" {
  description = "Region of the state bucket"
  value       = var.aws_region
}
