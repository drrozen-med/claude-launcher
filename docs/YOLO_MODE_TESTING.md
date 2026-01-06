# Testing YOLO Mode in Claude Code VS Extension

**Created:** 2025-01-13  
**Purpose:** How to verify YOLO mode is actually working  
**Status:** Quick Reference Guide

---

## 🎯 Understanding YOLO Mode

**Important:** Claude Code doesn't "know" it's in YOLO mode. YOLO mode isn't a state - it's the behavior where permissions are auto-approved based on your `.claude/settings.local.json` configuration.

**You can't ask Claude "are you in YOLO mode?"** - that's not how it works!

---

## ✅ How to Test if YOLO Mode is Working

### Test 1: Simple Command Execution

**Ask Claude to run a command that's in your allow list:**

```
Run: git status
```

**Expected behavior if YOLO mode is working:**
- ✅ Command executes immediately
- ✅ No approval prompt appears
- ✅ Results shown directly

**If YOLO mode is NOT working:**
- ❌ Approval prompt appears: "Claude wants to run: `git status`"
- ❌ You need to click "Allow" or "Deny"

### Test 2: File Reading

**Ask Claude to read a file:**

```
Read the file apps/admin/package.json
```

**Expected behavior if YOLO mode is working:**
- ✅ File is read immediately
- ✅ Content shown directly
- ✅ No approval prompt

**If YOLO mode is NOT working:**
- ❌ Approval prompt appears
- ❌ You need to approve file access

### Test 3: MCP Tool Usage

**Ask Claude to use an MCP tool:**

```
Use the scrapers-hub create_job tool to create a test job
```

**Expected behavior if YOLO mode is working:**
- ✅ Tool executes if `mcp__scrapers-hub__*` is in allow list
- ✅ No approval prompt (or very brief prompt)

**If YOLO mode is NOT working:**
- ❌ Approval prompt for MCP tool usage
- ❌ Need to approve each tool call

---

## 🔍 What Claude Actually Sees

Claude Code doesn't have a concept of "being in YOLO mode." Instead:

1. When Claude tries to execute a command/tool, Claude Code checks `.claude/settings.local.json`
2. If the command matches a pattern in `permissions.allow`, it's auto-approved
3. If it matches `permissions.deny`, it's blocked
4. If neither, Claude Code asks for approval

**Claude itself doesn't know about this mechanism** - it just sees commands executing (or being blocked/asked for approval).

---

## ⚠️ Common Misconceptions

### ❌ Wrong: "Claude knows it's in YOLO mode"
**Reality:** Claude doesn't know about YOLO mode. It just sees commands executing.

### ❌ Wrong: "I should ask Claude if it's in YOLO mode"
**Reality:** Claude can't answer this. The only way to know is to test if commands auto-approve.

### ✅ Right: "YOLO mode means commands in my allow list execute without prompts"
**Reality:** This is correct! Test by running commands and seeing if prompts appear.

---

## 🧪 Quick Test Script

**Try these commands in sequence and see which ones prompt for approval:**

1. `git status` - Should auto-approve (in allow list)
2. `ls -la` - Should auto-approve (Bash(ls:*) in allow list)
3. `rm -rf /tmp/test` - Should be blocked or prompt (in deny list)
4. Read a file in your project - Should auto-approve (Read permission)
5. Use an MCP tool - Should auto-approve if mcp__server__* is in allow list

---

## 🔧 Troubleshooting

### If commands still prompt for approval:

1. **Check file location:**
   - ✅ File must be `.claude/settings.local.json` (not `.claude/settings.json`)
   - ✅ File must be in project root (same level as `.gitignore`)

2. **Check JSON syntax:**
   ```bash
   python3 -m json.tool .claude/settings.local.json
   ```
   Should output JSON without errors

3. **Check pattern matching:**
   - Pattern must match exactly (case-sensitive)
   - Use wildcards `*` correctly
   - `Bash(git:*)` matches `git status`, `git add`, etc.
   - `Bash(git status)` only matches exactly `git status`

4. **Restart Cursor:**
   - ⚠️ **Must completely close and reopen Cursor** (not just reload window)
   - Settings are loaded at startup

5. **Check deny list:**
   - If command is in both allow and deny, deny wins
   - Remove from deny list if needed

---

## 📝 Example: What Success Looks Like

**You ask Claude:**
```
Can you check what branch we're on?
```

**Claude responds:**
```
Checking current git branch...
[Executes: git branch --show-current]
Current branch: main
```

**Notice:**
- ✅ No approval prompt appeared
- ✅ Command executed immediately
- ✅ Results shown directly

**This is YOLO mode working!**

---

## 🎯 The Real Test

**Don't ask Claude if it's in YOLO mode. Instead:**

1. Ask Claude to run a command
2. Watch for approval prompts
3. If no prompts appear → YOLO mode is working ✅
4. If prompts appear → YOLO mode is not working ❌

**That's the only reliable test!**

