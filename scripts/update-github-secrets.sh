#!/usr/bin/env bash
# Uploads the current AWS credentials to the GitHub Actions secrets of this repository.
#
# Learner Lab credentials change every session: run this each time you start the lab, before
# using the pipeline. Needs the GitHub CLI, logged in once with:  gh auth login
#
# Credentials are read from the environment (AWS_ACCESS_KEY_ID, ...) or from the AWS CLI
# configuration (aws configure). They are sent to GitHub through stdin and never printed.
#
# Usage: ./scripts/update-github-secrets.sh [owner/repo]

set -euo pipefail

if ! command -v gh >/dev/null 2>&1; then
  echo "GitHub CLI (gh) not found. Install it (sudo apt install gh), or add the three secrets by hand:" >&2
  echo "GitHub > Settings > Secrets and variables > Actions > New repository secret:" >&2
  echo "AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_SESSION_TOKEN" >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "Not logged in to GitHub. Run:  gh auth login" >&2
  exit 1
fi

profile="${AWS_PROFILE:-default}"

# Value of a credential: environment variable first, then the AWS CLI configuration
credential() {
  local env_name="$1" conf_name="$2" value
  value="${!env_name:-}"
  if [ -z "$value" ]; then
    value="$(aws configure get "$conf_name" --profile "$profile" 2>/dev/null || true)"
  fi
  printf '%s' "$value"
}

key_id="$(credential AWS_ACCESS_KEY_ID aws_access_key_id)"
secret="$(credential AWS_SECRET_ACCESS_KEY aws_secret_access_key)"
token="$(credential AWS_SESSION_TOKEN aws_session_token)"

if [ -z "$key_id" ] || [ -z "$secret" ] || [ -z "$token" ]; then
  echo "Missing credentials: the access key, the secret key AND the session token are all needed." >&2
  exit 1
fi

# Do not upload credentials that are already expired
if ! account="$(AWS_ACCESS_KEY_ID="$key_id" AWS_SECRET_ACCESS_KEY="$secret" AWS_SESSION_TOKEN="$token" \
  aws sts get-caller-identity --query Account --output text 2>/dev/null)"; then
  echo "These credentials are invalid or expired: copy fresh ones from the Learner Lab first." >&2
  exit 1
fi

repo="${1:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}"

printf '%s' "$key_id" | gh secret set AWS_ACCESS_KEY_ID --repo "$repo"
printf '%s' "$secret" | gh secret set AWS_SECRET_ACCESS_KEY --repo "$repo"
printf '%s' "$token" | gh secret set AWS_SESSION_TOKEN --repo "$repo"

echo "Secrets updated in ${repo} (AWS account ${account})."
