#!/bin/bash

set -euo pipefail

# =========================================================================================
# PACKER BUILD SCRIPT 
# =========================================================================================
START_TIME=$(date +%s)

PACKER_FILE=""

usage() {
    echo "Usage: $0 -f <packer-file>"
}

while getopts "f:h" option; do
    case "$option" in
        f)
            PACKER_FILE="$OPTARG"
            ;;
        h)
            usage
            exit 0
            ;;
        *)
            usage
            exit 1
            ;;
    esac
done

if [[ -z "$PACKER_FILE" ]]; then
    echo "Error: missing required option -f <packer-file>" >&2
    usage >&2
    exit 1
fi

# Navigate to the directory containing this script
cd "$(dirname "$0")"

if [[ ! -f "$PACKER_FILE" ]]; then
    echo "Error: Packer file '$PACKER_FILE' not found in $(pwd)" >&2
    exit 1
fi

echo "Printing Packer version..."
packer version

echo "Formatting Packer scripts..."
packer fmt *.hcl

echo "Validating Packer script: $PACKER_FILE"
packer validate "$PACKER_FILE"

echo "Initializing Packer plugins..."
packer init "$PACKER_FILE"

echo "Starting Packer build..."
packer build --force -on-error=cleanup -parallel-builds=1 "$PACKER_FILE"


END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
HOURS=$((DURATION / 3600))
MINUTES=$(((DURATION % 3600) / 60))
SECONDS=$((DURATION % 60))

echo ""
echo "========================================="
echo "Packer Build process completed!"
echo "Total build time: ${HOURS}h ${MINUTES}m ${SECONDS}s"
echo "========================================="