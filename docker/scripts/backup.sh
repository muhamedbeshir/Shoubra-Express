#!/bin/bash
# =============================================================================
# Shoubra Express - Database Backup Script
# =============================================================================
# Creates a timestamped PostgreSQL dump, compresses it, and cleans up old backups.
# Designed to run as a cron job or Docker scheduled task.
# =============================================================================
#
# Usage:
#   ./backup.sh                          # Uses default .env vars
#   DB_HOST=... ./backup.sh              # Override specific vars
#
# Restore:
#   gunzip -c backup_2024-01-01_120000.sql.gz | psql -h $DB_HOST -U $DB_USER $DB_NAME
# =============================================================================

set -e

# --- Configuration (with env var overrides) ---
DB_HOST="${DB_HOST:-postgres}"
DB_PORT="${DB_PORT:-5432}"
DB_NAME="${DB_NAME:-shoubra_express}"
DB_USER="${DB_USER:-shoubra}"
DB_PASSWORD="${DB_PASSWORD:-shoubra_secret}"
BACKUP_DIR="${BACKUP_DIR:-/backups}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"
TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql"
COMPRESSED_FILE="${BACKUP_FILE}.gz"

# --- Create backup directory ---
mkdir -p "$BACKUP_DIR"

echo "=== Shoubra Express - Database Backup ==="
echo "Database: $DB_NAME@$DB_HOST:$DB_PORT"
echo "Backup:   $COMPRESSED_FILE"

# --- Perform backup ---
export PGPASSWORD="$DB_PASSWORD"
pg_dump \
    --host="$DB_HOST" \
    --port="$DB_PORT" \
    --username="$DB_USER" \
    --dbname="$DB_NAME" \
    --format=plain \
    --no-owner \
    --no-acl \
    --verbose \
    > "$BACKUP_FILE" 2>> "${BACKUP_DIR}/backup.log"

# --- Compress ---
gzip -f "$BACKUP_FILE"
echo "Compressed: $(du -h "$COMPRESSED_FILE" | cut -f1)"

# --- Validate ---
gunzip -t "$COMPRESSED_FILE"
echo "Backup integrity check: PASSED"

# --- Cleanup old backups ---
find "$BACKUP_DIR" -name "${DB_NAME}_*.sql.gz" -mtime +$RETENTION_DAYS -delete
echo "Cleaned up backups older than $RETENTION_DAYS days."

echo "=== Backup Complete ==="
echo ""
