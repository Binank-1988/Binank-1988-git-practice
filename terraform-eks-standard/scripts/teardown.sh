#!/bin/bash
# ==============================================
# teardown.sh - Destroy Terraform-managed infrastructure
# Usage: sh scripts/teardown.sh [environment]
# Example: sh scripts/teardown.sh development
# WARNING: This will DESTROY all resources in the specified environment!
# ==============================================

ENVIRONMENT=${1:-development}
ENV_DIR="environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
  echo "❌ Environment '$ENVIRONMENT' not found. Available: development, staging, production"
  exit 1
fi

echo "=============================================="
echo "  ⚠️  TEARDOWN for environment: $ENVIRONMENT"
echo "=============================================="
echo ""
echo "⚠️  WARNING: This will DESTROY all infrastructure in '$ENVIRONMENT'!"
echo ""
read -p "Type '$ENVIRONMENT' to confirm destruction: " CONFIRM

if [ "$CONFIRM" != "$ENVIRONMENT" ]; then
  echo "❌ Confirmation did not match. Aborting."
  exit 1
fi

cd "$ENV_DIR" || exit

echo ""
echo "🔥 Destroying Terraform infrastructure..."
terraform destroy -var-file="terraform.tfvars" -auto-approve

echo ""
echo "✅ Teardown complete for '$ENVIRONMENT'."
