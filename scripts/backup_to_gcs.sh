#!/usr/bin/env bash
# Backup to Google Cloud Storage
BUCKET="${GCS_BUCKET:?Set GCS_BUCKET}"
PREFIX="${GCS_PREFIX:-backups/$(hostname)}"
SOURCE_DIR="${1:-/backup}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="/tmp/backup_${TIMESTAMP}.tar.gz"

tar -czf "$ARCHIVE" "$SOURCE_DIR"
if command -v gsutil &>/dev/null; then
    gsutil cp "$ARCHIVE" "gs://${BUCKET}/${PREFIX}/$(basename $ARCHIVE)"
    echo "✅ Uploaded to gs://${BUCKET}/${PREFIX}/$(basename $ARCHIVE)"
    # Cleanup
    gsutil ls "gs://${BUCKET}/${PREFIX}/" | sort | head -n -30 |         xargs -r gsutil rm
else
    echo "❌ gsutil not found. Install Google Cloud SDK"
fi
rm -f "$ARCHIVE"
