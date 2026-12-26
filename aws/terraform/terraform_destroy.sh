#!/bin/bash

set -euo pipefail

# =========================================================================================
# TERRAFORM DESTROY SCRIPT 
# =========================================================================================
START_TIME=$(date +%s)

# Navigate to the directory containing this script
cd "$(dirname "$0")"

echo "Printing terraform version..."
terraform version

echo "Starting Terraform destroy..."
terraform destroy -auto-approve

END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))
SECONDS=$((DURATION % 60))

echo ""
echo "========================================="
echo "Terraform Destroy process completed!"
echo "Total apply time: ${HOURS}h ${MINUTES}m ${SECONDS}s"
echo "========================================="