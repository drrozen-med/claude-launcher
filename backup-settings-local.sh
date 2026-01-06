#!/bin/bash
# Quick backup script for .claude/settings.local.json
# Usage: ./backup-settings-local.sh [description]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../../.." && pwd)"
SETTINGS_FILE="$PROJECT_ROOT/.claude/settings.local.json"
BACKUP_DIR="$PROJECT_ROOT/.claude/backups"
DESCRIPTION="${1:-Manual backup}"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if settings file exists
if [ ! -f "$SETTINGS_FILE" ]; then
    echo -e "${YELLOW}⚠️  Settings file not found: $SETTINGS_FILE${NC}"
    echo "Nothing to backup."
    exit 0
fi

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

# Generate timestamp
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_FILE="$BACKUP_DIR/settings.local-${TIMESTAMP}.json"

# Create backup
cp "$SETTINGS_FILE" "$BACKUP_FILE"

# Validate JSON
if ! python3 -m json.tool "$BACKUP_FILE" > /dev/null 2>&1; then
    echo "❌ Error: Backup file is not valid JSON"
    rm "$BACKUP_FILE"
    exit 1
fi

# Get file size
FILE_SIZE=$(stat -f%z "$BACKUP_FILE" 2>/dev/null || stat -c%s "$BACKUP_FILE" 2>/dev/null)

# Create manifest entry
MANIFEST_FILE="$BACKUP_DIR/manifest.json"
if [ ! -f "$MANIFEST_FILE" ]; then
    echo '{"backups":[]}' > "$MANIFEST_FILE"
fi

# Add to manifest (using Python for JSON manipulation)
python3 << EOF
import json
import os
from datetime import datetime

manifest_file = "$MANIFEST_FILE"
backup_file = "$BACKUP_FILE"
description = "$DESCRIPTION"
timestamp = "$TIMESTAMP"
file_size = int("$FILE_SIZE")

# Read manifest
with open(manifest_file, 'r') as f:
    manifest = json.load(f)

# Add backup entry
backup_entry = {
    "filename": os.path.basename(backup_file),
    "timestamp": datetime.now().isoformat(),
    "description": description,
    "size": file_size,
    "path": backup_file
}

manifest["backups"].append(backup_entry)
manifest["latest"] = os.path.basename(backup_file)
manifest["total_backups"] = len(manifest["backups"])
manifest["last_updated"] = datetime.now().isoformat()

# Write manifest
with open(manifest_file, 'w') as f:
    json.dump(manifest, f, indent=2)

print(f"✅ Backup created: {os.path.basename(backup_file)}")
print(f"   Description: {description}")
print(f"   Size: {file_size} bytes")
EOF

echo -e "${GREEN}✅ Backup complete: $(basename "$BACKUP_FILE")${NC}"
echo "   Location: $BACKUP_FILE"
echo "   Description: $DESCRIPTION"

