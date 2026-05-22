#!/usr/bin/env bash
# Backup to Azure Blob Storage
CONTAINER="${AZURE_CONTAINER:?Set AZURE_CONTAINER}"
ACCOUNT="${AZURE_STORAGE_ACCOUNT:?Set AZURE_STORAGE_ACCOUNT}"
SOURCE_DIR="${1:-/backup}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="/tmp/backup_${TIMESTAMP}.tar.gz"

tar -czf "$ARCHIVE" "$SOURCE_DIR"
if command -v az &>/dev/null; then
    az storage blob upload         --account-name "$ACCOUNT"         --container-name "$CONTAINER"         --name "$(hostname)/$(basename $ARCHIVE)"         --file "$ARCHIVE"         --auth-mode login
    echo "✅ Uploaded to Azure: $CONTAINER/$(hostname)/$(basename $ARCHIVE)"
else
    echo "❌ az CLI not found. Install: https://docs.microsoft.com/cli/azure/"
fi
rm -f "$ARCHIVE"
