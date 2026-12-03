#!/usr/bin/env bash
# Creates or deletes an S3 bucket with the AWS CLI.
#
# Why a script: in the AWS Learner Lab an organisation policy denies
# s3:GetBucketObjectLockConfiguration, which the Terraform AWS provider calls whenever it reads an
# aws_s3_bucket resource. The storage module therefore creates the bucket through this script
# (called by a local-exec provisioner) and manages everything else about the bucket in Terraform.
#
# Usage:
#   s3-bucket.sh create BUCKET REGION [TAGS]   TAGS = "Key=Value,Key=Value" (no comma inside values)
#   s3-bucket.sh delete BUCKET REGION          empties the bucket (all versions) then deletes it
#
# Both actions are idempotent.

set -euo pipefail

usage() {
  echo "usage: $0 create BUCKET REGION [TAGS] | $0 delete BUCKET REGION" >&2
  exit 2
}

action="${1:-}"
bucket="${2:-}"
region="${3:-us-east-1}"
tags="${4:-}"
[ -n "$action" ] && [ -n "$bucket" ] || usage

exists() {
  aws s3api head-bucket --bucket "$bucket" --region "$region" >/dev/null 2>&1
}

create() {
  if exists; then
    echo "bucket ${bucket} already exists"
  else
    if [ "$region" = "us-east-1" ]; then
      aws s3api create-bucket --bucket "$bucket" --region "$region" >/dev/null
    else
      aws s3api create-bucket --bucket "$bucket" --region "$region" \
        --create-bucket-configuration "LocationConstraint=${region}" >/dev/null
    fi
    aws s3api wait bucket-exists --bucket "$bucket" --region "$region"
    echo "bucket ${bucket} created"
  fi

  if [ -n "$tags" ]; then
    local tagset="" pair
    IFS=',' read -ra pairs <<<"$tags"
    for pair in "${pairs[@]}"; do
      tagset+="{Key=${pair%%=*},Value=${pair#*=}},"
    done
    aws s3api put-bucket-tagging --bucket "$bucket" --region "$region" \
      --tagging "TagSet=[${tagset%,}]" || echo "warning: could not tag the bucket" >&2
  fi
}

# Deletes every object version (list name: Versions or DeleteMarkers)
purge() {
  local key version
  while IFS=$'\t' read -r key version; do
    [ -n "$key" ] && [ "$key" != "None" ] || continue
    aws s3api delete-object --bucket "$bucket" --region "$region" \
      --key "$key" --version-id "$version" >/dev/null
  done < <(aws s3api list-object-versions --bucket "$bucket" --region "$region" \
    --query "$1[].[Key,VersionId]" --output text)
}

delete() {
  if ! exists; then
    echo "bucket ${bucket} does not exist, nothing to delete"
    return 0
  fi
  purge Versions
  purge DeleteMarkers
  aws s3api delete-bucket --bucket "$bucket" --region "$region"
  echo "bucket ${bucket} deleted"
}

case "$action" in
  create) create ;;
  delete) delete ;;
  *) usage ;;
esac
