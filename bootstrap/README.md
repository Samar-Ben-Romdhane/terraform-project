# Bootstrap (remote state bucket)

This Terraform configuration creates the S3 bucket that stores the state of all environments.

**Not usable in the AWS Learner Lab of this project.** An organisation SCP denies
`s3:GetBucketObjectLockConfiguration`, which the Terraform AWS provider calls when it reads an
`aws_s3_bucket`. `terraform apply` therefore fails right after creating the bucket with
`explicit deny in a service control policy`. In the lab, create the bucket with
`scripts/bootstrap-state.sh` instead, which applies the same settings (versioning, encryption,
public access block, TLS-only policy). Use this Terraform configuration on any account
without that restriction.
