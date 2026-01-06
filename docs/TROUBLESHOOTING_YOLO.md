# Troubleshooting YOLO Mode - Commands Still Prompting

**Issue:** Commands are still prompting for approval even after configuring YOLO mode.

---

## 🔍 Common Causes

### 1. **Commands with Pipes and Redirects**

Commands like `./cli-agents --help 2>&1 | head -40` are parsed as **multiple commands**:

- `./cli-agents --help` - First command (needs permission)
- `head -40` - Second command in pipe (needs permission)
- The `2>&1` redirect is handled by shell but may affect how the command is parsed

**Solution:** Ensure BOTH commands are in your allow list:
```json
{
  "permissions": {
    "allow": [
      "Bash(./cli-agents:*)",  // Matches ./cli-agents --help
      "Bash(head:*)"            // Matches head -40
    ]
  }
}
```

### 2. **Wildcard Patterns Not Matching**

`Bash(*)` might not work - Claude Code may ignore overly broad wildcards for security.

**Solution:** Use specific patterns:
```json
{
  "permissions": {
    "allow": [
      "Bash(./cli-agents:*)",     // ✅ Good - specific pattern
      "Bash(*)"                    // ❌ Might not work - too broad
    ]
  }
}
```

### 3. **Path Variations**

Commands might be executed with different paths:
- `./cli-agents` (relative)
- `/full/path/to/cli-agents` (absolute)
- `bash ./cli-agents` (via bash)
- `sh ./cli-agents` (via sh)

**Solution:** Add multiple variations:
```json
{
  "permissions": {
    "allow": [
      "Bash(./cli-agents:*)",
      "Bash(cli-agents:*)",
      "Bash(bash ./cli-agents:*)",
      "Bash(sh ./cli-agents:*)"
    ]
  }
}
```

### 4. **Settings Not Loaded**

Settings are loaded **only at Cursor startup**.

**Solution:**
1. ✅ **Completely close Cursor** (Cmd+Q on macOS, not just close window)
2. ✅ Reopen Cursor
3. ✅ Open your project
4. ✅ Settings should now be loaded

### 5. **File Location or Syntax**

**Check:**
- ✅ File is `.claude/settings.local.json` (not `.claude/settings.json`)
- ✅ File is in project root (same level as `.gitignore`)
- ✅ JSON syntax is valid: `python3 -m json.tool .claude/settings.local.json`

---

## 🧪 Testing Strategy

### Step 1: Test Simple Command

Try a simple command first (no pipes, no redirects):
```
Run: git status
```

If this prompts → Basic YOLO mode not working (check file location/restart)

### Step 2: Test Command with Arguments

```
Run: ./cli-agents --help
```

If this prompts → Pattern not matching (check pattern syntax)

### Step 3: Test Command with Pipe

```
Run: ./cli-agents --help | head -20
```

If this prompts → One of the commands in pipe not allowed

### Step 4: Test Command with Redirect

```
Run: ./cli-agents --help 2>&1
```

If this prompts → Pattern not matching (redirect may affect parsing)

---

## 🔧 Debugging Commands

When Claude asks for approval, **check what exact command it's requesting**:

1. Look at the approval prompt - it shows the exact command pattern
2. Add that exact pattern to your allow list
3. Restart Cursor
4. Try again

**Example:**
- Approval shows: `Bash(./cli-agents --help 2>&1 | head -40)`
- Add to allow list: `"Bash(./cli-agents --help 2>&1 | head -40)"`
- Or break it down: `"Bash(./cli-agents:*)"` and `"Bash(head:*)"`

---

## ⚠️ Known Limitations

### Pipes Are Checked Separately

Each command in a pipeline is checked individually:
- `cmd1 | cmd2` → Checks `cmd1` AND `cmd2`
- Both must be in allow list

### Redirects May Affect Parsing

- `2>&1` - May or may not affect pattern matching
- `>` - May affect parsing
- Best to test and add exact pattern if needed

### Wildcards Don't Always Work

- `Bash(*)` - May be ignored (too broad)
- `Bash(cmd:*)` - Should work (specific command)
- `Bash(./script:*)` - Should work (specific script)

---

## ✅ Quick Fix Checklist

When commands still prompt:

- [ ] Restart Cursor completely (not just reload window)
- [ ] Verify file is `.claude/settings.local.json` in project root
- [ ] Validate JSON syntax: `python3 -m json.tool .claude/settings.local.json`
- [ ] Check exact command in approval prompt
- [ ] Add specific pattern for that command
- [ ] For piped commands, ensure ALL commands in pipe are allowed
- [ ] Try without pipes/redirects first to isolate issue
- [ ] Remove `Bash(*)` if present (use specific patterns instead)

---

## 📝 Example: Fixing `./cli-agents` Commands

**Problem:** `./cli-agents --help 2>&1 | head -40` prompts for approval

**Solution:**

1. **Add patterns for both commands:**
   ```json
   {
     "permissions": {
       "allow": [
         "Bash(./cli-agents:*)",      // Matches ./cli-agents --help
         "Bash(head:*)"                // Matches head -40
       ]
     }
   }
   ```

2. **If still prompting, try absolute path pattern:**
   ```json
   {
     "permissions": {
       "allow": [
         "Bash(/Users/urirozen_m4/projects/NurseBridge-prep/cli-agents:*)"
       ]
     }
   }
   ```

3. **Or try without wildcard (exact match):**
   ```json
   {
     "permissions": {
       "allow": [
         "Bash(./cli-agents --help 2>&1 | head -40)"
       ]
     }
   }
   ```

4. **Restart Cursor completely**

5. **Test again**

---

**Most common fix:** Remove `Bash(*)` and use specific patterns + restart Cursor.

