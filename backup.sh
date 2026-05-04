#!/usr/bin/env bash
# backup.sh - Create timestamped backups of directories

set -euo pipefail

usage() {
    cat <<EOF
Usage: $0 [options] <source_directory> [destination_directory]

Options:
  -h, --help        Show this help message
  -c, --compress    Compress backup with gzip (default: true)
  -n, --no-compress Do not compress backup
  -k, --keep N      Keep N most recent backups (default: 7)
  -v, --verbose     Verbose output
  -d, --dry-run     Show what would be done without actually doing it

Arguments:
  source_directory  Directory to backup (required)
  destination_directory  Where to store backups (default: ./backups)

Examples:
  $0 ~/Documents
  $0 /var/www/html /mnt/backup/sites -k 30
  $0 --no-compress ~/projects /tmp/backups
EOF
    exit 0
}

# Default values
COMPRESS=true
KEEP=7
VERBOSE=false
DRY_RUN=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            usage
            ;;
        -c|--compress)
            COMPRESS=true
            shift
            ;;
        -n|--no-compress)
            COMPRESS=false
            shift
            ;;
        -k|--keep)
            KEEP="$2"
            shift 2
            ;;
        -v|--verbose)
            VERBOSE=true
            shift
            ;;
        -d|--dry-run)
            DRY_RUN=true
            shift
            ;;
        *)
            break
            ;;
    esac
done

# Check required arguments
if [[ $# -lt 1 ]]; then
    echo "Error: Source directory is required"
    usage
fi

SOURCE_DIR="$1"
DEST_DIR="${2:-./backups}"

# Validate source directory
if [[ ! -d "$SOURCE_DIR" ]]; then
    echo "Error: Source directory '$SOURCE_DIR' does not exist"
    exit 1
fi

# Create destination directory if it doesn't exist
if [[ ! -d "$DEST_DIR" ]]; then
    if [[ "$DRY_RUN" = false ]]; then
        mkdir -p "$DEST_DIR"
    fi
    [[ "$VERBOSE" = true ]] && echo "Created destination directory: $DEST_DIR"
fi

# Generate timestamp
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BASE_NAME=$(basename "$(realpath "$SOURCE_DIR")")

if [[ "$COMPRESS" = true ]]; then
    BACKUP_FILE="${DEST_DIR}/${BASE_NAME}_${TIMESTAMP}.tar.gz"
    ARCHIVE_CMD="tar -czf"
else
    BACKUP_FILE="${DEST_DIR}/${BASE_NAME}_${TIMESTAMP}.tar"
    ARCHIVE_CMD="tar -cf"
fi

# Verbose output
[[ "$VERBOSE" = true ]] && echo "Source: $SOURCE_DIR"
[[ "$VERBOSE" = true ]] && echo "Destination: $DEST_DIR"
[[ "$VERBOSE" = true ]] && echo "Backup file: $BACKUP_FILE"
[[ "$VERBOSE" = true ]] && echo "Compress: $COMPRESS"
[[ "$VERBOSE" = true ]] && echo "Keep: $KEEP most recent"

# Perform dry run or actual backup
if [[ "$DRY_RUN" = true ]]; then
    echo "[DRY RUN] Would run: $ARCHIVE_CMD '$BACKUP_FILE' -C '$(dirname "$SOURCE_DIR")' '$(basename "$SOURCE_DIR")'"
else
    echo "Creating backup..."
    $ARCHIVE_CMD "$BACKUP_FILE" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"
    echo "Backup created: $BACKUP_FILE"
fi

# Cleanup old backups (only if not dry run)
if [[ "$DRY_RUN" = false ]]; then
    echo "Cleaning up old backups (keeping $KEEP most recent)..."
    cd "$DEST_DIR"
    # List backup files sorted by modification time (newest first)
    ls -1t ${BASE_NAME}_*.tar* 2>/dev/null | tail -n +$((KEEP + 1)) | while read -r old_backup; do
        echo "Removing old backup: $old_backup"
        rm -f "$old_backup"
    done
fi

echo "Backup process completed."