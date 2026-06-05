#!/bin/bash
# ==============================================
# init.sh - Initialize Terraform before applying
# Usage: sh scripts/init.sh [environment]
# Example: sh scripts/init.sh development
# ==============================================

ENVIRONMENT=${1:-development}
ENV_DIR="environments/$ENVIRONMENT"

if [ ! -d "$ENV_DIR" ]; then
  echo "❌ Environment '$ENVIRONMENT' not found. Available: development, staging, production"
  exit 1
fi

echo "=============================================="
echo "  Initializing Terraform for: $ENVIRONMENT"
echo "=============================================="

cd "$ENV_DIR" || exit

echo ""
echo "📦 Running terraform init..."
terraform init

echo ""
echo "✅ Validating configuration..."
terraform validate

echo ""
echo "📋 Planning changes..."
terraform plan -var-file="terraform.tfvars"

echo ""
echo "✅ Init complete for '$ENVIRONMENT'. Run 'terraform apply' from $ENV_DIR to deploy."
