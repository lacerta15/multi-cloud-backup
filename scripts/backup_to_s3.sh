#!/usr/bin/env bash
# Backup and upload to AWS S3
set -euo pipefail
BUCKET="${S3_BUCKET:?Set S3_BUCKET}"
PREFIX="${S3_PREFIX:-backups/$(hostname)}"
SOURCE_DIR="${1:-/backup}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
ARCHIVE="/tmp/backup_${TIMESTAMP}.tar.gz"

echo "[$(date)] Creating archive from $SOURCE_DIR..."
tar -czf "$ARCHIVE" "$SOURCE_DIR"
SIZE=$(du -sh "$ARCHIVE" | cut -f1)

echo "[$(date)] Uploading to s3://${BUCKET}/${PREFIX}/ ($SIZE)..."
if command -v aws &>/dev/null; then
    aws s3 cp "$ARCHIVE" "s3://${BUCKET}/${PREFIX}/$(basename $ARCHIVE)"         --storage-class STANDARD_IA
    echo "✅ Upload complete: s3://${BUCKET}/${PREFIX}/$(basename $ARCHIVE)"
else
    echo "❌ aws CLI not found. Install: pip install awscli"
    exit 1
fi
rm -f "$ARCHIVE"

# List and cleanup old backups (keep 30 days)
echo "Cleaning backups older than 30 days..."
aws s3 ls "s3://${BUCKET}/${PREFIX}/" | awk '{print $4}' |     while read key; do
        date_str=$(echo "$key" | grep -oE '[0-9]{8}')
        if [ -n "$date_str" ]; then
            age_days=$(( ($(date +%s) - $(date -d "$date_str" +%s)) / 86400 ))
            [ "$age_days" -gt 30 ] && aws s3 rm "s3://${BUCKET}/${PREFIX}/$key"
        fi
    done
