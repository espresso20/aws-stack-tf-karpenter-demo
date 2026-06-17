#!/usr/bin/env bash
# =============================================================================
#  bootstrap-state.sh — one-time creation of the S3 bucket that holds TF state.
#
#  Chicken-and-egg: the bucket storing Terraform state can't be managed by that
#  same state. So we create it here, out-of-band, before the first `make init`.
#  Idempotent — safe to re-run.
#
#  Usage:  ./scripts/bootstrap-state.sh <aws-profile> [region]
#  Pass the SSO profile that matches terraform/env/dev/dev.backend.tfvars.
# =============================================================================
set -euo pipefail

PROFILE="${1:-your-aws-sso-profile}"
REGION="${2:-us-east-1}"

# Resolve repo paths relative to this script, so it works from any CWD.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_TFVARS="${SCRIPT_DIR}/../terraform/env/dev/dev.backend.tfvars"

echo "» Verifying credentials for profile '${PROFILE}'..."
if ! ACCOUNT_ID="$(aws sts get-caller-identity --profile "${PROFILE}" --query Account --output text 2>/dev/null)"; then
  echo "✗ No valid session. Run: aws sso login --profile ${PROFILE}" >&2
  exit 1
fi
echo "  account: ${ACCOUNT_ID}  region: ${REGION}"

# Globally-unique, deterministic name — account id + region keeps it collision-free.
BUCKET="karpenter-demo-tfstate-${ACCOUNT_ID}-${REGION}"
echo "» State bucket: ${BUCKET}"

if aws s3api head-bucket --bucket "${BUCKET}" --profile "${PROFILE}" 2>/dev/null; then
  echo "  already exists — skipping create."
else
  echo "  creating..."
  # us-east-1 is special: the API rejects a LocationConstraint for it.
  if [ "${REGION}" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "${BUCKET}" --profile "${PROFILE}" >/dev/null
  else
    aws s3api create-bucket --bucket "${BUCKET}" --profile "${PROFILE}" \
      --create-bucket-configuration "LocationConstraint=${REGION}" >/dev/null
  fi
fi

echo "» Enabling versioning (lets us recover a clobbered state file)..."
aws s3api put-bucket-versioning --bucket "${BUCKET}" --profile "${PROFILE}" \
  --versioning-configuration Status=Enabled

echo "» Enabling default encryption (SSE-S3 / AES256)..."
aws s3api put-bucket-encryption --bucket "${BUCKET}" --profile "${PROFILE}" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

echo "» Blocking all public access..."
aws s3api put-public-access-block --bucket "${BUCKET}" --profile "${PROFILE}" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

# Write the resolved bucket name back into the backend config so `make init`
# picks it up without manual editing.
if [ -f "${BACKEND_TFVARS}" ]; then
  echo "» Writing bucket name into $(basename "${BACKEND_TFVARS}")..."
  sed -i '' "s|^bucket .*|bucket  = \"${BUCKET}\"|" "${BACKEND_TFVARS}"
fi

echo ""
echo "✓ State backend ready. Next:"
echo "    make init dev"
