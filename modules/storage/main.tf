# S3 bucket for application resources, logs and backups.
#
# The bucket itself is created by scripts/s3-bucket.sh, because an organisation policy of the
# Learner Lab blocks the Terraform aws_s3_bucket resource (see the README of this module).
# Everything else (versioning, encryption, public access block, TLS-only policy, lifecycle rules)
# is regular Terraform and works on the bucket by name. `terraform destroy` empties and deletes it.

data "aws_caller_identity" "current" {}

locals {
  # The account ID keeps the (global) bucket name unique
  bucket_name = "${var.name}-assets-${data.aws_caller_identity.current.account_id}"
  tag_list    = join(",", [for key, value in var.tags : "${key}=${value}"])
}

resource "terraform_data" "bucket" {
  triggers_replace = [local.bucket_name]

  input = {
    name   = local.bucket_name
    region = var.aws_region
    script = "${path.module}/../../scripts/s3-bucket.sh"
  }

  provisioner "local-exec" {
    command = "bash '${self.input.script}' create '${self.input.name}' '${self.input.region}' '${local.tag_list}'"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "bash '${self.input.script}' delete '${self.input.name}' '${self.input.region}'"
  }
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = local.bucket_name

  versioning_configuration {
    status = "Enabled"
  }

  depends_on = [terraform_data.bucket]
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = local.bucket_name

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }

  depends_on = [terraform_data.bucket]
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = local.bucket_name
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [terraform_data.bucket]
}

# Refuse any request that does not use TLS
resource "aws_s3_bucket_policy" "tls_only" {
  bucket = local.bucket_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource  = ["arn:aws:s3:::${local.bucket_name}", "arn:aws:s3:::${local.bucket_name}/*"]
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })

  depends_on = [aws_s3_bucket_public_access_block.this]
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = local.bucket_name

  rule {
    id     = "expire-old-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }
  }

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  rule {
    id     = "expire-logs"
    status = "Enabled"

    filter {
      prefix = "logs/"
    }

    expiration {
      days = var.logs_expiration_days
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]
}
