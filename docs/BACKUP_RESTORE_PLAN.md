# Backup & Restore Plan for Claude Code Settings

**Created:** 2025-01-13  
**Purpose:** Define robust backup and restore strategy for `~/.claude/settings.json` modifications  
**Status:** Design Phase

---

## 🎯 Overview

When modifying `~/.claude/settings.json` (either manually or via extension), we need a robust backup and restore system to:
1. **Prevent data loss** if modifications go wrong
2. **Enable rollback** to previous configurations
3. **Maintain history** of configuration changes
4. **Provide safety net** for users experimenting with different providers

**Note:** `~/.claude/settings.json` is in the user's home directory and **cannot** be tracked in project Git. We need a local backup solution.

---

## 📋 Backup Strategy

### Location: `~/.claude/backups/`

**Directory Structure:**
```
~/.claude/
├── settings.json              # Current active settings
├── settings.json.backup       # Most recent backup (symlink to latest)
└── backups/                   # Backup directory
    ├── settings-20250113-143022.json    # Timestamped backups
    ├── settings-20250113-150534.json
    ├── settings-20250112-091500.json
    └── manifest.json          # Backup metadata/index
```

### Backup Naming Convention

**Format:** `settings-YYYYMMDD-HHMMSS.json`

**Examples:**
- `settings-20250113-143022.json` - Created Jan 13, 2025 at 14:30:22
- `settings-20250113-150534.json` - Created Jan 13, 2025 at 15:05:34

**Rationale:**
- Sortable chronologically
- Human-readable timestamps
- Prevents naming conflicts
- Easy to identify recent backups

### Backup Trigger Points

**Automatic Backups:**
1. ✅ **Before any modification** (extension or script)
2. ✅ **Before switching providers** (Anthropic → GLM, etc.)
3. ✅ **Daily automatic backup** (optional, via cron/scheduled task)
4. ✅ **Before manual edits** (via helper script)

**Manual Backups:**
- User can trigger backup via command/extension
- Before major configuration changes
- Before testing new provider configurations

---

## 🔧 Implementation Components

### 1. Backup Script (`backup-settings.sh`)

**Location:** `Uri-and-Dror-common-repo-toolkit/tools/claude-launcher/backup-settings.sh`

**Features:**
- Creates timestamped backup
- Updates manifest.json
- Maintains symlink to latest backup
- Rotates old backups (keep last N backups)
- Validates backup integrity
- Safe to run multiple times (idempotent)

**Usage:**
```bash
# Automatic backup before modification
./backup-settings.sh

# Backup with custom description
./backup-settings.sh --description "Before switching to GLM-4.7"

# Keep only last 10 backups
./backup-settings.sh --keep 10
```

### 2. Restore Script (`restore-settings.sh`)

**Location:** `Uri-and-Dror-common-repo-toolkit/tools/claude-launcher/restore-settings.sh`

**Features:**
- Lists available backups
- Restores from specific backup
- Restores from latest backup
- Interactive mode for user selection
- Creates backup of current settings before restore
- Validates restore integrity

**Usage:**
```bash
# List available backups
./restore-settings.sh --list

# Restore latest backup
./restore-settings.sh --latest

# Restore specific backup
./restore-settings.sh --backup settings-20250113-143022.json

# Interactive restore (pick from list)
./restore-settings.sh
```

### 3. Manifest File (`manifest.json`)

**Location:** `~/.claude/backups/manifest.json`

**Purpose:** Index of all backups with metadata

**Structure:**
```json
{
  "backups": [
    {
      "filename": "settings-20250113-143022.json",
      "timestamp": "2025-01-13T14:30:22Z",
      "description": "Before switching to GLM-4.6",
      "provider": "anthropic",
      "model": "claude-3.5-sonnet",
      "size": 1024,
      "sha256": "abc123...",
      "created_by": "backup-settings.sh"
    },
    {
      "filename": "settings-20250113-150534.json",
      "timestamp": "2025-01-13T15:05:34Z",
      "description": "After switching to GLM-4.6",
      "provider": "zai",
      "model": "glm-4.6",
      "size": 1156,
      "sha256": "def456...",
      "created_by": "extension"
    }
  ],
  "latest": "settings-20250113-150534.json",
  "total_backups": 2,
  "created": "2025-01-13T14:30:22Z",
  "last_updated": "2025-01-13T15:05:34Z"
}
```

**Benefits:**
- Fast lookup without scanning files
- Metadata for filtering/searching
- Integrity verification (SHA256)
- Backup history tracking

### 4. Extension Integration (Future)

**For VS Code Extension:**
- Call backup script before modifications
- Show backup status in UI
- Provide restore functionality in extension
- Display backup history
- Auto-backup before provider switches

---

## 📐 Detailed Specifications

### Backup Process Flow

```
1. Check if ~/.claude/settings.json exists
   ├─ NO:  Exit with error (nothing to backup)
   └─ YES: Continue

2. Create ~/.claude/backups/ directory if missing

3. Generate backup filename with timestamp

4. Copy settings.json to backup location
   └─ Verify copy succeeded (compare checksums)

5. Extract metadata from settings.json
   ├─ Provider (anthropic/zai/router)
   ├─ Model name
   ├─ File size
   └─ Compute SHA256 checksum

6. Update manifest.json
   ├─ Add backup entry
   ├─ Update "latest" pointer
   ├─ Update "last_updated" timestamp
   └─ Increment "total_backups"

7. Update symlink ~/.claude/settings.json.backup
   └─ Point to latest backup

8. Rotate old backups (if limit exceeded)
   ├─ List backups by timestamp
   ├─ Keep last N backups
   └─ Delete oldest backups

9. Validate backup integrity
   └─ Verify file exists and is readable

10. Log backup operation
    └─ Return success/failure
```

### Restore Process Flow

```
1. List available backups
   ├─ Read manifest.json
   └─ Display to user (if interactive)

2. User selects backup (or use --latest flag)

3. Validate selected backup exists
   └─ Check file exists and is readable

4. Verify backup integrity
   ├─ Check SHA256 checksum
   └─ Validate JSON structure

5. Create backup of current settings.json
   └─ Safety backup before restore

6. Copy backup file to settings.json
   └─ Verify copy succeeded

7. Validate restored settings.json
   ├─ JSON syntax validation
   └─ Basic structure validation

8. Update manifest.json
   └─ Record restore operation

9. Log restore operation
   └─ Return success/failure
```

---

## 🔒 Safety Features

### Integrity Checks

**SHA256 Checksums:**
- Compute for every backup
- Verify on restore
- Detect corruption or tampering

**JSON Validation:**
- Validate JSON syntax before backup
- Validate JSON syntax after restore
- Reject invalid configurations

**File Permissions:**
- Preserve original file permissions
- Secure backup directory (700 permissions)
- Prevent unauthorized access

### Error Handling

**Backup Failures:**
- Don't proceed with modification if backup fails
- Return error code for script chaining
- Log error details

**Restore Failures:**
- Keep current settings.json intact
- Restore from safety backup if needed
- Clear error messages

**Corrupted Backups:**
- Skip corrupted backups in listings
- Warn user about integrity issues
- Offer to repair or delete

---

## 📊 Retention Policy

### Default: Keep Last 30 Backups

**Rationale:**
- ~1 month of history (if 1 backup/day)
- Covers most rollback scenarios
- Manageable disk space

### Configuration Options

**Keep Last N Backups:**
```bash
./backup-settings.sh --keep 10   # Keep only 10 most recent
./backup-settings.sh --keep 100  # Keep 100 most recent
```

**Time-Based Retention:**
```bash
./backup-settings.sh --keep-days 7    # Keep backups from last 7 days
./backup-settings.sh --keep-days 30   # Keep backups from last 30 days
```

**Size-Based Retention:**
```bash
./backup-settings.sh --max-size 10M   # Keep backups up to 10MB total
```

### Automatic Cleanup

**Run on:**
- After each backup (if limit exceeded)
- Daily via cron (optional)
- Manual cleanup command

**Cleanup Process:**
1. List all backups
2. Sort by timestamp (oldest first)
3. Keep last N backups
4. Delete older backups
5. Update manifest.json

---

## 🛠️ Utility Functions

### List Backups (`list-backups.sh`)

**Features:**
- Pretty-print backup list
- Show metadata (provider, model, description)
- Sort by date (newest/oldest)
- Filter by provider/model
- Show backup sizes

**Usage:**
```bash
./list-backups.sh
./list-backups.sh --provider zai
./list-backups.sh --sort oldest
./list-backups.sh --format json
```

### Compare Backups (`compare-backups.sh`)

**Features:**
- Compare two backups
- Show diff between backups
- Highlight differences
- Useful for debugging configuration issues

**Usage:**
```bash
./compare-backups.sh settings-20250113-143022.json settings-20250113-150534.json
```

### Validate Backup (`validate-backup.sh`)

**Features:**
- Validate backup file integrity
- Check JSON syntax
- Verify checksum
- Test restore (dry-run)

**Usage:**
```bash
./validate-backup.sh settings-20250113-143022.json
```

---

## 📝 Integration Points

### Extension Integration

**Before Modifying Settings:**
```typescript
// In VS Code extension
import { exec } from 'child_process';
import { promisify } from 'util';

const execAsync = promisify(exec);

async function backupBeforeModify() {
    const backupScript = path.join(__dirname, '../../backup-settings.sh');
    try {
        await execAsync(`bash ${backupScript}`);
        return true;
    } catch (error) {
        vscode.window.showErrorMessage('Backup failed. Aborting modification.');
        return false;
    }
}
```

**Restore Functionality:**
```typescript
async function restoreFromBackup() {
    // List backups
    const backups = await listBackups();
    
    // Show picker
    const selected = await vscode.window.showQuickPick(
        backups.map(b => ({
            label: b.description || b.filename,
            detail: `${b.provider} - ${b.model} - ${b.timestamp}`,
            backup: b
        }))
    );
    
    if (selected) {
        await execAsync(`bash restore-settings.sh --backup ${selected.backup.filename}`);
        vscode.window.showInformationMessage('Settings restored. Please restart Cursor.');
    }
}
```

### Script Integration

**In `cc-launch.sh` (Future Enhancement):**
```bash
# Before switching providers, create backup
if [ "$PROVIDER" != "anthropic" ]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    "$SCRIPT_DIR/backup-settings.sh" --description "Before switching to $PROVIDER"
fi
```

---

## 🧪 Testing Strategy

### Unit Tests

**Backup Script:**
- ✅ Creates backup directory if missing
- ✅ Generates correct backup filename
- ✅ Copies file correctly
- ✅ Updates manifest.json
- ✅ Handles missing settings.json gracefully
- ✅ Handles permission errors
- ✅ Validates JSON before backup

**Restore Script:**
- ✅ Lists backups correctly
- ✅ Restores from latest backup
- ✅ Restores from specific backup
- ✅ Creates safety backup before restore
- ✅ Validates restored file
- ✅ Handles corrupted backups
- ✅ Handles missing backups

### Integration Tests

**Full Workflow:**
1. Create initial backup
2. Modify settings.json
3. Create another backup
4. Restore from first backup
5. Verify settings restored correctly
6. Restore from second backup
7. Verify settings restored correctly

**Error Scenarios:**
1. Backup with missing settings.json (should fail gracefully)
2. Restore with corrupted backup (should detect and warn)
3. Restore with missing backup (should show error)
4. Backup with full disk (should handle gracefully)

---

## 📋 Checklist for Implementation

### Phase 1: Core Backup/Restore
- [ ] Create `backup-settings.sh` script
- [ ] Create `restore-settings.sh` script
- [ ] Implement manifest.json structure
- [ ] Add SHA256 checksum validation
- [ ] Add JSON validation
- [ ] Test backup process
- [ ] Test restore process
- [ ] Add error handling

### Phase 2: Retention & Cleanup
- [ ] Implement backup rotation
- [ ] Add cleanup functionality
- [ ] Add retention policies
- [ ] Test retention limits
- [ ] Test cleanup process

### Phase 3: Utilities
- [ ] Create `list-backups.sh`
- [ ] Create `compare-backups.sh`
- [ ] Create `validate-backup.sh`
- [ ] Add pretty-print formatting
- [ ] Test utility functions

### Phase 4: Integration
- [ ] Integrate with extension (when built)
- [ ] Integrate with cc-launch.sh (optional)
- [ ] Add documentation
- [ ] Create usage examples
- [ ] Add to README

---

## 📚 Usage Examples

### Manual Backup Before Experimentation

```bash
# Backup current settings
cd Uri-and-Dror-common-repo-toolkit/tools/claude-launcher
./backup-settings.sh --description "Before testing GLM-4.7"

# Edit settings.json manually or via extension
# ... make changes ...

# If something goes wrong, restore
./restore-settings.sh --latest
```

### Automated Backup Before Provider Switch

```bash
# In extension or script
BACKUP_SCRIPT="./backup-settings.sh"
$BACKUP_SCRIPT --description "Before switching to GLM-4.6"

# Modify settings.json
# ... provider switch logic ...

# If restore needed
RESTORE_SCRIPT="./restore-settings.sh"
$RESTORE_SCRIPT --latest
```

### List and Compare Backups

```bash
# List all backups
./list-backups.sh

# List backups for specific provider
./list-backups.sh --provider zai

# Compare two backups
./compare-backups.sh \
    settings-20250113-143022.json \
    settings-20250113-150534.json
```

---

## 🔄 Future Enhancements

### Cloud Backup (Optional)
- Sync backups to cloud storage
- Encrypt sensitive backups
- Cross-device backup sharing

### Backup Scheduling
- Cron job for daily backups
- Systemd timer for Linux
- LaunchAgent for macOS

### GUI Tool
- Visual backup manager
- Timeline view of changes
- One-click restore

### Backup Compression
- Compress old backups
- Reduce disk usage
- Decompress on restore

---

## ⚠️ Important Notes

1. **Never modify backups directly** - Always restore, modify, then create new backup
2. **Test restore process regularly** - Ensure backups are valid
3. **Keep multiple backups** - Don't rely on single backup
4. **Secure backup directory** - Settings may contain API keys
5. **Monitor disk space** - Backups can accumulate over time
6. **Document backup purpose** - Use --description flag meaningfully

---

## 📖 Related Documentation

- [VS Code Extension Integration](./VS_CODE_EXTENSION_INTEGRATION.md) - Main integration plan
- [Research Notes](./RESEARCH_NOTES.md) - Research findings
- [README](./README.md) - Overview

---

## ✅ Summary

**Backup Strategy:**
- ✅ Timestamped backups in `~/.claude/backups/`
- ✅ Manifest.json for metadata and indexing
- ✅ SHA256 checksums for integrity
- ✅ Automatic rotation (keep last N backups)
- ✅ Safety backup before restore

**Restore Strategy:**
- ✅ List available backups
- ✅ Restore from latest or specific backup
- ✅ Safety backup before restore
- ✅ Integrity validation
- ✅ JSON validation

**Safety Features:**
- ✅ Checksum verification
- ✅ JSON validation
- ✅ Error handling
- ✅ Permission management
- ✅ Rollback capability

This backup/restore system provides a robust safety net for configuration modifications, enabling users to experiment with different providers confidently.

