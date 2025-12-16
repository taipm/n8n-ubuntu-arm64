#!/bin/bash
# ===========================================
# N8N Restore Script
# ===========================================
# Usage: ./scripts/restore.sh <backup_timestamp>
# Example: ./scripts/restore.sh 20241216_120000

set -e

if [ -z "$1" ]; then
    echo "Usage: $0 <backup_timestamp>"
    echo "Example: $0 20241216_120000"
    echo ""
    echo "Available backups:"
    ls -la ./backups/*.sql 2>/dev/null | sed 's/.*n8n_backup_/  /' | sed 's/_db.sql//'
    exit 1
fi

BACKUP_DIR="./backups"
TIMESTAMP=$1
BACKUP_NAME="n8n_backup_${TIMESTAMP}"

echo "WARNING: This will overwrite current n8n data!"
read -p "Are you sure you want to restore from ${TIMESTAMP}? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Restore cancelled."
    exit 0
fi

# Stop n8n container
echo "Stopping n8n..."
docker stop n8n || true

# Restore PostgreSQL database
if [ -f "${BACKUP_DIR}/${BACKUP_NAME}_db.sql" ]; then
    echo "Restoring PostgreSQL database..."
    docker exec -i n8n-postgres psql -U n8n -d n8n < "${BACKUP_DIR}/${BACKUP_NAME}_db.sql"
else
    echo "Warning: Database backup not found"
fi

# Restore n8n data volume
if [ -f "${BACKUP_DIR}/${BACKUP_NAME}_data.tar.gz" ]; then
    echo "Restoring n8n data volume..."
    docker run --rm \
        -v n8n_data:/target \
        -v "$(pwd)/${BACKUP_DIR}":/backup \
        alpine sh -c "rm -rf /target/* && tar xzf /backup/${BACKUP_NAME}_data.tar.gz -C /target"
else
    echo "Warning: Data backup not found"
fi

# Restore local files
if [ -f "${BACKUP_DIR}/${BACKUP_NAME}_files.tar.gz" ]; then
    echo "Restoring local files..."
    mkdir -p ./local-files
    tar xzf "${BACKUP_DIR}/${BACKUP_NAME}_files.tar.gz" -C ./local-files
else
    echo "Info: No local files backup found"
fi

# Start n8n container
echo "Starting n8n..."
docker start n8n

echo "Restore completed!"
