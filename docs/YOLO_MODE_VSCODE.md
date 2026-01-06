# YOLO Mode for Claude Code VS Code Extension

**Created:** 2025-01-13  
**Purpose:** Guide for enabling "YOLO mode" (auto-approve permissions) in Claude Code VS Code/Cursor extension  
**Status:** Complete

---

## 🎯 Overview

**YOLO Mode** = Auto-approve permissions so Claude Code can execute commands and use tools without asking for confirmation every time.

**For CLI:** Use `--dangerously-skip-permissions` flag (handled by `cc-launch.sh --mode yolo`)  
**For VS Code Extension:** Use `.claude/settings.local.json` with permissions `allow` list (recommended) or VS Code settings (if available)

---

## ✅ Recommended Method: Permission-Based YOLO Mode

This is the **safe, project-specific** way to enable YOLO mode in the VS Code extension. Instead of globally disabling all permission checks, you explicitly allow the tools you trust.

### Step 1: Create/Edit `.claude/settings.local.json`

**Location:** Project root (same directory as your `.gitignore`)

```
NurseBridge-prep/
├── .claude/
│   └── settings.local.json    ← Create this file
├── .gitignore
└── ...
```

### Step 2: Add Permissions Configuration

Create the file with this structure:

```json
{
  "permissions": {
    "allow": [
      "Bash(git add:*)",
      "Bash(git commit:*)",
      "Bash(git push:*)",
      "Bash(git pull:*)",
      "Bash(git checkout:*)",
      "Bash(npm install:*)",
      "Bash(npm run dev)",
      "Bash(npm run build)",
      "Bash(pnpm:*)",
      "Bash(pip:*)",
      "Bash(docker-compose:*)",
      "Bash(pkill:*)",
      "Bash(lsof:*)",
      "Read(/Users/your-username/projects/NurseBridge-prep/**)",
      "WebFetch(domain:localhost)",
      "mcp__chrome-devtools__*",
      "mcp__scrapers-hub__*"
    ],
    "deny": [
      "Bash(rm -rf:*)",
      "Bash(sudo:*)",
      "Bash(rm -r /:*)"
    ]
  }
}
```

### Step 3: Customize for Your Needs

**Replace paths:**
- Update `/Users/your-username/projects/NurseBridge-prep/**` with your actual project path

**Add more permissions as needed:**
- Add MCP tools you use: `"mcp__your-mcp-server__*"`
- Add more bash commands: `"Bash(your-command:*)"`
- Add file read permissions: `"Read(/path/to/directory/**)"`

**Safety: Keep deny list:**
- Always keep dangerous commands in the `deny` list
- Never allow `rm -rf`, `sudo`, or destructive commands

### Step 4: Restart Cursor/VS Code

**Important:** You must completely restart Cursor/VS Code for the permissions to take effect.

1. Close Cursor completely
2. Reopen Cursor
3. Open your project
4. Claude Code will now auto-approve commands in the `allow` list

---

## 🔧 Permission Pattern Reference

### Bash Commands

**Pattern:** `Bash(command:*)`

```json
{
  "permissions": {
    "allow": [
      "Bash(git:*)",           // All git commands
      "Bash(npm install:*)",   // npm install with any args
      "Bash(npm run dev)",     // Specific command only
      "Bash(pnpm:*)",          // All pnpm commands
      "Bash(docker:*)",        // All docker commands
      "Bash(pkill:*)",         // Process killing (be careful!)
      "Bash(lsof:*)",          // Port checking
      "Bash(curl:*)",          // HTTP requests
      "Bash(wget:*)"           // Downloads
    ]
  }
}
```

### File System Access

**Pattern:** `Read(/path/to/directory/**)`

```json
{
  "permissions": {
    "allow": [
      "Read(/Users/your-username/projects/NurseBridge-prep/**)",  // Entire project
      "Read(/Users/your-username/projects/NurseBridge-prep/apps/**)",  // Specific subdirectory
      "Read(/Users/your-username/.ssh/**)"  // SSH keys (use with caution!)
    ]
  }
}
```

**Note:** File write permissions are usually auto-approved if read is allowed, but you can be explicit:

```json
{
  "permissions": {
    "allow": [
      "Write(/Users/your-username/projects/NurseBridge-prep/**)"
    ]
  }
}
```

### MCP Server Tools

**Pattern:** `mcp__server-name__tool-name`

```json
{
  "permissions": {
    "allow": [
      "mcp__chrome-devtools__*",           // All tools from chrome-devtools MCP
      "mcp__scrapers-hub__*",              // All tools from scrapers-hub MCP
      "mcp__taxonomy-professor__*",        // All tools from taxonomy-professor MCP
      "mcp__github__create_issue",         // Specific tool only
      "mcp__github__create_pull_request",  // Specific tool only
      "mcp__postgres__query(*)"            // Tool with parameter pattern (if supported)
    ]
  }
}
```

### Web Fetch

**Pattern:** `WebFetch(domain:example.com)`

```json
{
  "permissions": {
    "allow": [
      "WebFetch(domain:localhost)",        // Local development
      "WebFetch(domain:127.0.0.1)",       // Local IP
      "WebFetch(domain:github.com)",      // Specific domain
      "WebFetch(domain:*)"                // All domains (use with caution!)
    ]
  }
}
```

---

## 🚨 Alternative: Global Skip Permissions (Less Recommended)

**⚠️ WARNING:** This disables ALL permission checks globally. Use with extreme caution!

### Option 1: VS Code Settings (If Available)

Some versions of Claude Code extension may have a setting to skip permissions:

1. Open VS Code Settings (`Cmd+,` or `Ctrl+,`)
2. Search for "Claude Code" or "permissions"
3. Look for "Allow Dangerously Skip Permissions" or similar
4. Enable if available

**Note:** This setting may not exist in all versions. The permission-based approach above is more reliable.

### Option 2: Global Settings File (Not Recommended)

You can add to `~/.claude/settings.json`:

```json
{
  "permissions": {
    "allow": ["*"]  // Allow everything (DANGEROUS!)
  }
}
```

**⚠️ This is NOT recommended** because:
- Applies to ALL projects globally
- No safety net for dangerous commands
- Harder to manage and audit
- Project-specific permissions are safer

---

## 📋 Example: Full Project YOLO Configuration

Here's a comprehensive example for the NurseBridge-prep project:

```json
{
  "permissions": {
    "allow": [
      // Version Control
      "Bash(git add:*)",
      "Bash(git commit:*)",
      "Bash(git push:*)",
      "Bash(git pull:*)",
      "Bash(git checkout:*)",
      "Bash(git branch:*)",
      "Bash(git merge:*)",
      "Bash(git rebase:*)",
      "Bash(git status:*)",
      "Bash(git log:*)",
      "Bash(git diff:*)",
      "Bash(git stash:*)",
      
      // Package Management
      "Bash(npm install:*)",
      "Bash(npm run:*)",
      "Bash(npm test:*)",
      "Bash(pnpm:*)",
      "Bash(pip:*)",
      "Bash(pip3:*)",
      
      // Development Servers
      "Bash(npm run dev)",
      "Bash(pnpm dev)",
      "Bash(pm2:*)",
      "Bash(pkill:*)",
      "Bash(lsof:*)",
      
      // Docker
      "Bash(docker:*)",
      "Bash(docker-compose:*)",
      
      // Testing & Linting
      "Bash(npm test:*)",
      "Bash(pytest:*)",
      "Bash(playwright:*)",
      "Bash(jest:*)",
      "Bash(eslint:*)",
      
      // Build & Deploy
      "Bash(npm run build)",
      "Bash(npm run build:*)",
      
      // File System
      "Read(/Users/urirozen_m4/projects/NurseBridge-prep/**)",
      "Write(/Users/urirozen_m4/projects/NurseBridge-prep/**)",
      
      // Web Fetch (Local)
      "WebFetch(domain:localhost)",
      "WebFetch(domain:127.0.0.1)",
      "WebFetch(domain:0.0.0.0)",
      
      // MCP Tools
      "mcp__chrome-devtools__*",
      "mcp__scrapers-hub__*",
      "mcp__content-fountain__*",
      "mcp__english-exam-taxonomy__*",
      "mcp__cursor-ide-browser__*"
    ],
    "deny": [
      // Dangerous Commands (NEVER allow these)
      "Bash(rm -rf:*)",
      "Bash(rm -r /:*)",
      "Bash(sudo:*)",
      "Bash(su:*)",
      "Bash(mkfs:*)",
      "Bash(dd:*)",
      "Bash(format:*)",
      "Bash(fdisk:*)"
    ]
  }
}
```

**Update the path:** Replace `/Users/urirozen_m4/projects/NurseBridge-prep/**` with your actual project path.

---

## 🔍 Verification

After setting up YOLO mode, verify it's working:

1. **Ask Claude to run a command:**
   ```
   Run: git status
   ```
   - ✅ Should execute immediately without approval prompt
   - ❌ If it asks for approval, permissions aren't working (check file location and restart)

2. **Test file operations:**
   ```
   Read the file apps/admin/package.json
   ```
   - ✅ Should read immediately
   - ❌ If it asks, check Read permissions in allow list

3. **Test MCP tools:**
   ```
   Use the scrapers-hub create_job tool
   ```
   - ✅ Should execute if `mcp__scrapers-hub__*` is in allow list
   - ❌ If it asks, add the MCP tool pattern to allow list

---

## 🆚 Comparison: CLI vs VS Code Extension

| Aspect | CLI (`claude` command) | VS Code Extension |
|--------|------------------------|-------------------|
| **YOLO Mode Flag** | `--dangerously-skip-permissions` | Not available (no flags) |
| **Configuration** | Command-line flag | `.claude/settings.local.json` |
| **Scope** | Per session | Project-wide (persistent) |
| **Safety** | All permissions disabled | Selective permissions (recommended) |
| **Usage** | `cc-launch --mode yolo` | Edit settings file |

**For CLI:** Use `cc-launch.sh --mode yolo` or `claude --dangerously-skip-permissions`

**For VS Code Extension:** Use `.claude/settings.local.json` with permissions `allow` list (this document)

---

## 🔄 Settings File Hierarchy

Claude Code reads permissions from multiple locations (in priority order):

1. **Enterprise:** `managed-settings.json` (highest priority)
2. **Project Local:** `.claude/settings.local.json` ⭐ **USE THIS**
3. **Project Shared:** `.claude/settings.json` (version controlled)
4. **User Global:** `~/.claude/settings.json` (lowest priority)

**Recommendation:** Use `.claude/settings.local.json` (project local) because:
- ✅ Project-specific (doesn't affect other projects)
- ✅ Not version controlled (safe for local paths)
- ✅ Highest priority (overrides global settings)
- ✅ Team members can have different configurations

---

## 📚 Related Documentation

- [Project Permissions Guide](../../docs/claude_code/our_modeifications/project-permissions.md) - Detailed permissions documentation
- [Tool Permissions Guide](../../agents/AI_TEAM_MEMBERS/Alex_FullStack/MCPs/TOOL_PERMISSIONS_GUIDE.md) - Wildcard patterns and advanced usage
- [Configuration Guide](../../docs/claude_code/configuration.md) - Settings file hierarchy
- [CLI Launcher](./README.md) - How to use YOLO mode with CLI (`cc-launch.sh`)

---

## ✅ Quick Start Checklist

- [ ] Create `.claude/settings.local.json` in project root
- [ ] Add `permissions.allow` array with trusted commands
- [ ] Add `permissions.deny` array with dangerous commands
- [ ] Update file paths to match your system
- [ ] Ensure `.claude/settings.local.json` is in `.gitignore`
- [ ] Restart Cursor/VS Code completely
- [ ] Test with a simple command (e.g., `git status`)
- [ ] Verify commands execute without approval prompts

---

## ⚠️ Important Notes

1. **Always keep deny list:** Never remove dangerous commands from deny list
2. **Path-specific:** Update paths in allow list to match your system
3. **Restart required:** Changes only take effect after restarting Cursor/VS Code
4. **Project-specific:** `.claude/settings.local.json` only affects this project
5. **Not version controlled:** This file should be in `.gitignore` (contains local paths)
6. **Test carefully:** Start with a few permissions, then add more as needed
7. **Audit regularly:** Review your allow list periodically for security

---

## 🐛 Troubleshooting

### Permissions Not Working

**Check:**
1. ✅ File is named exactly: `.claude/settings.local.json` (not `.json.txt`)
2. ✅ File is in project root (same level as `.gitignore`)
3. ✅ JSON syntax is valid (use JSON validator)
4. ✅ Restarted Cursor/VS Code completely (not just reload window)
5. ✅ Patterns match exactly (case-sensitive, use wildcards `*`)

**Common mistakes:**
- Wrong file location (should be in project root, not `~/.claude/`)
- Invalid JSON (missing commas, quotes, etc.)
- Pattern doesn't match (e.g., `Bash(git)` won't match `Bash(git add:*)`)
- Forgot to restart Cursor

### Getting Approval Prompts

**If you still get prompts:**
1. Check if the command/tool is in the `allow` list
2. Verify pattern matches (use `*` wildcard if needed)
3. Check if it's in the `deny` list (deny overrides allow)
4. Ensure file is `.claude/settings.local.json` (not `.claude/settings.json`)
5. Verify JSON is valid (check for syntax errors)

### Finding Correct Pattern Names

**How to discover pattern names:**
1. Let Claude try the action (you'll get an approval prompt)
2. The prompt will show the exact pattern name needed
3. Add that pattern to your `allow` list
4. Example: Prompt shows `Bash(git add:*)` → Add `"Bash(git add:*)"` to allow list

---

**Status:** ✅ Complete - Ready for use

