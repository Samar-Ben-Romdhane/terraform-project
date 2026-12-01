#!/usr/bin/env bash
# Creates and hardens the S3 bucket used as the Terraform remote backend.
#
# Why a script and not Terraform: in this AWS Learner Lab an organisation SCP
# denies s3:GetBucketObjectLockConfiguration, which the Terraform AWS provider
# calls every time it reads an aws_s3_bucket resource. Terraform therefore
# cannot manage S3 buckets here. The Terraform S3 *backend* only reads/writes
# state objects and is not affected.
#
# The script is idempotent: running it again on an existing bucket simply
# re-applies the settings.
#
# Usage:
#   ./scripts/bootstrap-state.sh          create / harden the bucket
#   ./scripts/bootstrap-state.sh --name   only print the bucket name
#
# Optional environment variables:
#   AWS_DEFAULT_REGION (default us-east-1)   PROJECT_NAME (default cloud5)
#   BUCKET_SUFFIX (default -samar)           OWNER_TAG (default samar)

set -uo pipefail

PROJECT_NAME="${PROJECT_NAME:-cloud5}"
REGION="${AWS_DEFAULT_REGION:-us-east-1}"
BUCKET_SUFFIX="${BUCKET_SUFFIX:--samar}"
OWNER_TAG="${OWNER_TAG:-samar}"

ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)" || {
  echo "Cannot read the AWS identity: check your credentials (key, secret AND session token)." >&2
  exit 1
}
BUCKET="${PROJECT_NAME}-tfstate-${ACCOUNT_ID}${BUCKET_SUFFIX}"

if [ "${1:-}" = "--name" ]; then
  echo "$BUCKET"
  exit 0
fi

FAILED=0

# Runs a command, prints [ok] or [FAILED] (with the AWS error message).
step() {
  local label="$1"
  shift
  local out
  if out="$("$@" 2>&1)"; then
    echo "  [ok]      ${label}"
  else
    echo "  [FAILED]  ${label}"
    echo "${out}" | sed 's/^/            /'
    FAILED=1
  fi
}

echo "Bucket: ${BUCKET} (region ${REGION})"

# 1. Create the bucket (skipped if it already exists and belongs to this account)
if aws s3api head-bucket --bucket "$BUCKET" >/dev/null 2>&1; then
  echo "  [ok]      bucket already exists and is yours"
elif [ "$REGION" = "us-east-1" ]; then
  step "create bucket" aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
else
  step "create bucket" aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
    --create-bucket-configuration "LocationConstraint=${REGION}"
fi

if [ "$FAILED" -ne 0 ]; then
  echo
  echo "The bucket could not be created. If the error says BucketAlreadyExists, the name is"
  echo "taken by another account: run again with a different BUCKET_SUFFIX."
  exit 1
fi

# 2. Versioning: keep every version of the state file
step "versioning enabled" aws s3api put-bucket-versioning --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled

# 3. Encryption at rest
step "default encryption (AES256)" aws s3api put-bucket-encryption --bucket "$BUCKET" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

# 4. No public access
step "public access blocked" aws s3api put-public-access-block --bucket "$BUCKET" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

# 5. Refuse any request that does not use TLS
POLICY="$(
  cat <<EOF
{"Version":"2012-10-17","Statement":[{"Sid":"DenyInsecureTransport","Effect":"Deny","Principal":"*","Action":"s3:*","Resource":["arn:aws:s3:::${BUCKET}","arn:aws:s3:::${BUCKET}/*"],"Condition":{"Bool":{"aws:SecureTransport":"false"}}}]}
EOF
)"
step "TLS-only bucket policy" aws s3api put-bucket-policy --bucket "$BUCKET" --policy "$POLICY"

# 6. Tags (same keys as the project convention)
step "tags" aws s3api put-bucket-tagging --bucket "$BUCKET" --tagging \
  "TagSet=[{Key=Project,Value=${PROJECT_NAME}},{Key=Environment,Value=shared},{Key=ManagedBy,Value=Script},{Key=Owner,Value=${OWNER_TAG}}]"

status="$(aws s3api get-bucket-versioning --bucket "$BUCKET" --query Status --output text 2>/dev/null || true)"
echo
echo "  versioning status: ${status:-unknown}"
echo

if [ "$FAILED" -eq 0 ]; then
  echo "Done. Next:  export TF_STATE_BUCKET=\"${BUCKET}\""
else
  echo "Some settings failed (see the messages above)."
  exit 1
fi
