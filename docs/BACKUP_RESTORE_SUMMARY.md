# Backup & Restore Plan - Executive Summary

**Quick Reference:** [Full Documentation](./BACKUP_RESTORE_PLAN.md)

---

## 🎯 The Problem

**Question:** "Do we do anything but adding these files to git so we can restore from there?"

**Answer:** **No, Git won't help here.** `~/.claude/settings.json` is in the user's home directory and cannot be tracked in the project repository. We need a **local backup system**.

---

## ✅ The Solution

### Backup Location
```
~/.claude/backups/
├── settings-20250113-143022.json    # Timestamped backups
├── settings-20250113-150534.json
└── manifest.json                     # Backup index/metadata
```

### Key Features

1. **Automatic Backups**
   - Before any modification (script or extension)
   - Before provider switches
   - Timestamped filenames for chronological sorting

2. **Integrity Protection**
   - SHA256 checksums for each backup
   - JSON validation before/after backup
   - Corruption detection

3. **Restore Capability**
   - Restore from latest backup
   - Restore from specific backup
   - Safety backup created before restore

4. **Retention Management**
   - Keep last 30 backups by default
   - Configurable retention policies
   - Automatic cleanup of old backups

---

## 🛠️ Implementation Components

### Scripts to Create

1. **`backup-settings.sh`** - Creates timestamped backup
2. **`restore-settings.sh`** - Restores from backup
3. **`list-backups.sh`** - Lists available backups
4. **`compare-backups.sh`** - Compares two backups
5. **`validate-backup.sh`** - Validates backup integrity

### Integration Points

- **Extension:** Call backup before modifying settings.json
- **Scripts:** Call backup before provider switches
- **Manual:** Users can trigger backup before experiments

---

## 📋 Quick Usage Examples

### Backup Before Modification
```bash
cd Uri-and-Dror-common-repo-toolkit/tools/claude-launcher
./backup-settings.sh --description "Before switching to GLM-4.6"
```

### Restore Latest Backup
```bash
./restore-settings.sh --latest
```

### List Available Backups
```bash
./list-backups.sh
```

### Restore Specific Backup
```bash
./restore-settings.sh --backup settings-20250113-143022.json
```

---

## ⚠️ Critical Notes

1. **Never modify backups directly** - Always restore → modify → create new backup
2. **Test restore regularly** - Ensure backups are valid
3. **Keep multiple backups** - Don't rely on single backup
4. **Secure backup directory** - Settings may contain API keys (use 700 permissions)

---

## 🔄 Why Not Git?

**Reasons Git Won't Work:**

1. **Location:** `~/.claude/settings.json` is in home directory, not project directory
2. **Personal Settings:** Contains user-specific API keys and preferences
3. **Not Tracked:** Would need to be in `.gitignore` even if in project (contains secrets)
4. **Per-User:** Each developer has their own settings file

**What We Need Instead:**

- ✅ **Local backup system** in `~/.claude/backups/`
- ✅ **Versioned backups** with timestamps
- ✅ **Metadata tracking** via manifest.json
- ✅ **Restore capability** for rollback
- ✅ **Integrity checks** via checksums

---

## 📊 Backup Strategy Summary

| Aspect | Approach |
|--------|----------|
| **Location** | `~/.claude/backups/` (separate from settings.json) |
| **Naming** | `settings-YYYYMMDD-HHMMSS.json` (timestamped) |
| **Indexing** | `manifest.json` with metadata and checksums |
| **Retention** | Keep last 30 backups (configurable) |
| **Integrity** | SHA256 checksums + JSON validation |
| **Restore** | Safety backup created before restore |
| **Cleanup** | Automatic rotation of old backups |

---

## ✅ Next Steps

1. **Review:** Read [Full Backup/Restore Plan](./BACKUP_RESTORE_PLAN.md)
2. **Implement:** Create backup/restore scripts
3. **Test:** Verify backup and restore processes
4. **Integrate:** Add backup calls before modifications
5. **Document:** Add usage examples and best practices

---

**Status:** Plan complete, implementation pending

