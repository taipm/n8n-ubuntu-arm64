#!/bin/bash
# ===========================================
# N8N Backup Script
# ===========================================
# Usage: ./scripts/backup.sh

set -e

BACKUP_DIR="./backups"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_NAME="n8n_backup_${TIMESTAMP}"

echo "Starting n8n backup..."

# Create backup directory if not exists
mkdir -p "${BACKUP_DIR}"

# Backup PostgreSQL database
echo "Backing up PostgreSQL database..."
docker exec n8n-postgres pg_dump -U n8n n8n > "${BACKUP_DIR}/${BACKUP_NAME}_db.sql"

# Backup n8n data volume
echo "Backing up n8n data volume..."
docker run --rm \
    -v n8n_data:/source:ro \
    -v "$(pwd)/${BACKUP_DIR}":/backup \
    alpine tar czf "/backup/${BACKUP_NAME}_data.tar.gz" -C /source .

# Backup local files
if [ -d "./local-files" ] && [ "$(ls -A ./local-files 2>/dev/null)" ]; then
    echo "Backing up local files..."
    tar czf "${BACKUP_DIR}/${BACKUP_NAME}_files.tar.gz" -C ./local-files .
fi

echo "Backup completed: ${BACKUP_DIR}/${BACKUP_NAME}_*"
echo ""
echo "Files created:"
ls -la "${BACKUP_DIR}/${BACKUP_NAME}"* 2>/dev/null || echo "No backup files found"
