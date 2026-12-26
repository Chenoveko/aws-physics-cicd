#!/bin/bash

set -euo pipefail

# =========================================================================================
# TERRAFORM CREATE SCRIPT 
# =========================================================================================
START_TIME=$(date +%s)

# Navigate to the directory containing this script
cd "$(dirname "$0")"

echo "Printing terraform version..."
terraform version

echo "Initializing Terraform..."
terraform init

echo "Formatting Terraform files..."
terraform fmt

echo "Validating Terraform configuration..."
terraform validate

echo "Starting Terraform apply..."
terraform apply -auto-approve

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))
SECONDS=$((DURATION % 60))

echo ""
echo "========================================="
echo "Terraform Apply process completed!"
echo "Total apply time: ${HOURS}h ${MINUTES}m ${SECONDS}s"
echo "========================================="