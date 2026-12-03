# Module `storage`

An S3 bucket `<name>-assets-<account id>` for application resources, logs and backups, with:

- **versioning** enabled;
- **encryption** at rest (SSE-S3, AES256);
- **public access blocked** (all four settings) and a policy that refuses non-TLS requests;
- **lifecycle rules**: old versions deleted after 30 days, incomplete uploads aborted after 7 days,
  objects under `logs/` deleted after 90 days.

## Why the bucket is created by a script

In the AWS Learner Lab an organisation policy (SCP) denies `s3:GetBucketObjectLockConfiguration`,
which the Terraform AWS provider calls every time it reads an `aws_s3_bucket` resource, so that
resource cannot be used. This module therefore creates the bucket with `scripts/s3-bucket.sh`, run
by a `terraform_data` resource (`local-exec` provisioner, needs the AWS CLI), and manages all the
settings above as regular Terraform resources that work on the bucket by name.

`terraform destroy` removes the settings, then runs the script again to empty (all versions) and
delete the bucket. Outside a restricted account, replace the `terraform_data` resource by a plain
`aws_s3_bucket`.

## Usage

```hcl
module "storage" {
  source = "../../modules/storage"

  name       = "cloud5-dev"
  aws_region = "us-east-1"
  tags       = local.common_tags
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | string | n/a | Name prefix `<project>-<environment>` |
| `aws_region` | string | n/a | Region of the bucket |
| `noncurrent_version_expiration_days` | number | `30` | Retention of old versions |
| `logs_expiration_days` | number | `90` | Retention under `logs/` |
| `tags` | map(string) | `{}` | Tags on the bucket (no commas in values) |

## Outputs

| Name | Description |
|---|---|
| `bucket_name` | Bucket name |
| `bucket_arn` | Bucket ARN |
