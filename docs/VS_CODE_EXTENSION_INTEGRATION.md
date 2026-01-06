# Claude Code GUI Extension Integration - Findings & Plans

**Created:** 2025-01-13  
**Purpose:** Document research findings and plans for integrating `cc-launch.sh` functionality into Cursor IDE's embedded Claude Code GUI extension  
**Status:** Research Phase - Medium Confidence (60-70%)

---

## 📋 Executive Summary

**Goal:** Create a VS Code/Cursor extension (or enhancement) that allows switching Claude Code's GUI backend from Anthropic models to GLM models (Z.AI), similar to how `cc-launch.sh` works for the CLI version.

**Current State:** 
- ✅ `cc-launch.sh` successfully switches CLI `claude` command to use GLM models
- ❓ Unknown if Cursor's GUI extension reads `~/.claude/settings.json` the same way
- ⚠️ No definitive official documentation found for Cursor GUI extension configuration

**Confidence Level:** **60-70%** that this approach will work, pending manual testing

---

## 🔍 Research Findings

### 1. Current Implementation (`cc-launch.sh`)

**Location:** `Uri-and-Dror-common-repo-toolkit/tools/claude-launcher/cc-launch.sh`

**How it Works:**
- Sets environment variables before launching `claude` CLI command
- Key variables:
  - `ANTHROPIC_BASE_URL="https://api.z.ai/api/anthropic"`
  - `ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"`
  - `ANTHROPIC_MODEL="glm-4.6"` (or glm-4.7, glm-4.5-air)

**Method:** Environment variables are exported in the shell session, then `claude` command is executed

### 2. Alternative Configuration Method (Settings File)

**Location:** `~/.claude/settings.json`

**Documented Approach:**
```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic",
    "ANTHROPIC_AUTH_TOKEN": "YOUR_API_KEY_HERE",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "glm-4.6",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "glm-4.6",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "glm-4.5-air"
  }
}
```

**Sources:**
- `Uri-and-Dror-common-repo-toolkit/docs/ai/z_ai_GLP.md` (Step 2)
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/providers/zai-glm.md`
- `docs/github/ai/z_ai_GLP.md`

**Note:** Documentation states "The settings file method is more reliable as Claude Code sometimes doesn't read environment variables properly."

### 3. Web Search Findings

**Found Evidence For:**
1. ✅ VS Code Claude Code extension supports configuration via `~/.claude/settings.json`
2. ✅ Environment variables (`ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`) can be set
3. ✅ Alternative: VS Code settings.json with `claudeCode.environmentVariables` (less documented)
4. ✅ Multiple guides mention this approach works for VS Code extension

**Found Evidence Against:**
1. ⚠️ Most documentation references CLI version (`claude` command), not GUI
2. ⚠️ No official Cursor-specific documentation found
3. ⚠️ Examples show "Start Claude Code: `claude .`" (CLI usage)
4. ⚠️ No definitive confirmation that Cursor's embedded GUI reads `~/.claude/settings.json`

**Sources:**
- docs.claude.com (mentions VS Code extension configuration)
- support.anthropic.com (Claude Code model configuration)
- Various blog posts and guides (less authoritative)

### 4. Key Documentation in Codebase

**Relevant Files:**
- `Uri-and-Dror-common-repo-toolkit/docs/ai/z_ai_GLP.md` - Z.AI GLM setup guide
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/providers/zai-glm.md` - Provider guide
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/configuration.md` - Configuration hierarchy
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/our_modeifications/global-settings.md` - Settings recommendations

**Key Quote from `global-settings.md`:**
> "The settings file method is more reliable as Claude Code sometimes doesn't read environment variables properly."

---

## 🎯 Proposed Approaches

### Approach 1: VS Code Extension that Modifies `~/.claude/settings.json` (RECOMMENDED)

**How it Works:**
1. Extension adds UI/commands to select provider (Anthropic/GLM/Router)
2. Extension reads/writes `~/.claude/settings.json` directly
3. User restarts Cursor to apply changes

**Pros:**
- ✅ Uses documented, reliable configuration method
- ✅ Works for both CLI and GUI (if GUI reads settings.json)
- ✅ No process manipulation required
- ✅ Can store API keys in VS Code SecretStorage

**Cons:**
- ⚠️ Requires Cursor restart (not seamless)
- ⚠️ Unknown if GUI actually reads this file

**Implementation:**
```typescript
// Extension command to switch to GLM
vscode.commands.registerCommand('claude-code.switchToGLM', async () => {
    const settingsPath = path.join(os.homedir(), '.claude', 'settings.json');
    const settings = JSON.parse(fs.readFileSync(settingsPath, 'utf8'));
    
    settings.env = {
        ANTHROPIC_BASE_URL: "https://api.z.ai/api/anthropic",
        ANTHROPIC_AUTH_TOKEN: await context.secrets.get('zai-api-key'),
        ANTHROPIC_DEFAULT_SONNET_MODEL: "glm-4.6",
        ANTHROPIC_DEFAULT_OPUS_MODEL: "glm-4.6",
        ANTHROPIC_DEFAULT_HAIKU_MODEL: "glm-4.5-air"
    };
    
    fs.writeFileSync(settingsPath, JSON.stringify(settings, null, 2));
    vscode.window.showInformationMessage(
        'Switched to GLM models. Please restart Cursor for changes to take effect.'
    );
});
```

### Approach 2: VS Code Settings UI Integration

**How it Works:**
1. Extension adds configuration options to VS Code settings.json
2. Extension monitors settings changes
3. Extension updates `~/.claude/settings.json` when VS Code settings change

**Pros:**
- ✅ Native VS Code settings UI
- ✅ Persistent configuration
- ✅ Can be shared across team via workspace settings

**Cons:**
- ⚠️ Still requires restart
- ⚠️ More complex implementation

**Configuration Schema:**
```json
{
  "contributes": {
    "configuration": {
      "properties": {
        "claudeCode.provider": {
          "type": "string",
          "enum": ["anthropic", "zai-glm", "router"],
          "default": "anthropic",
          "description": "Claude Code provider backend"
        },
        "claudeCode.glmModel": {
          "type": "string",
          "enum": ["glm-4.7", "glm-4.6", "glm-4.5-air"],
          "default": "glm-4.6",
          "description": "GLM model to use when provider is zai-glm"
        }
      }
    }
  }
}
```

### Approach 3: Wrapper Script Integration (LESS LIKELY TO WORK)

**How it Works:**
- Extension launches Claude Code CLI via wrapper script
- Only works if Cursor's GUI actually uses the CLI under the hood

**Cons:**
- ❌ GUI likely doesn't use CLI command
- ❌ Can't manipulate running process environment

**Status:** Not recommended for GUI integration

---

## 🧪 Testing Plan

### Phase 1: Manual Verification (REQUIRED BEFORE DEVELOPMENT)

**Test 1: Verify GUI Reads `~/.claude/settings.json`**

1. Backup current settings:
   ```bash
   cp ~/.claude/settings.json ~/.claude/settings.json.backup
   ```

2. Edit `~/.claude/settings.json`:
   ```json
   {
     "env": {
       "ANTHROPIC_BASE_URL": "https://api.z.ai/api/anthropic",
       "ANTHROPIC_AUTH_TOKEN": "YOUR_ZAI_API_KEY",
       "ANTHROPIC_DEFAULT_SONNET_MODEL": "glm-4.6"
     }
   }
   ```

3. **Completely close and restart Cursor** (not just reload window)

4. Test in Cursor:
   - Open Claude Code chat
   - Ask: "What model are you?"
   - Check if response indicates GLM-4.6

5. Verify:
   - ✅ If GLM-4.6 is confirmed → GUI reads settings.json → Approach 1 will work
   - ❌ If still Anthropic model → GUI doesn't read settings.json → Need different approach

**Test 2: Verify Environment Variables (Alternative)**

1. Set environment variables before launching Cursor:
   ```bash
   export ANTHROPIC_BASE_URL="https://api.z.ai/api/anthropic"
   export ANTHROPIC_AUTH_TOKEN="YOUR_ZAI_API_KEY"
   export ANTHROPIC_MODEL="glm-4.6"
   
   # Launch Cursor from this terminal
   /Applications/Cursor.app/Contents/MacOS/Cursor
   ```

2. Test in Cursor GUI (same as Test 1)

3. Verify:
   - ✅ If GLM-4.6 → GUI inherits env vars → Can use environment-based approach
   - ❌ If still Anthropic → GUI ignores env vars → Must use settings.json

### Phase 2: Extension Development (After Phase 1 Confirmation)

**If Test 1 Succeeds (settings.json works):**

1. Create VS Code extension scaffold
2. Implement `~/.claude/settings.json` read/write functionality
3. Add commands for provider switching
4. Add status bar indicator
5. Integrate SecretStorage for API keys
6. Test with manual settings.json edits first

**If Test 1 Fails (settings.json doesn't work):**

1. Research Cursor's internal configuration system
2. Look for Cursor-specific settings files
3. Check Cursor extension API for model configuration
4. Consider if this is even feasible for GUI version

---

## 🚨 Known Gaps & Risks

### Gaps in Knowledge

1. **Does Cursor GUI read `~/.claude/settings.json`?**
   - ⚠️ Not definitively confirmed
   - Documentation focuses on CLI version
   - Needs manual testing

2. **Where does Cursor GUI store its configuration?**
   - Unknown if it uses `~/.claude/settings.json`
   - May use Cursor-specific location
   - May use VS Code settings mechanism

3. **When does GUI load configuration?**
   - Only at Cursor startup?
   - Can it reload without restart?
   - How does it handle config file changes?

4. **Does GUI respect environment variables?**
   - Unknown if GUI process inherits shell env vars
   - May only work if Cursor launched from terminal with vars set

### Risks

1. **Configuration File Location May Differ**
   - CLI uses `~/.claude/settings.json`
   - GUI might use different location
   - Need to discover actual location

2. **Restart Required**
   - Most likely scenario: Changes require Cursor restart
   - Not seamless like `cc-launch.sh` (which launches new process)
   - User experience impact

3. **Multiple Configuration Sources**
   - User shell env vars
   - `~/.claude/settings.json`
   - Cursor internal settings
   - Potential conflicts

4. **API Key Storage**
   - Must use VS Code SecretStorage (secure)
   - Cannot hardcode in extension
   - User must input key at least once

---

## 📝 Implementation Plan (If Testing Succeeds)

### Step 1: Extension Scaffold

**Create basic VS Code extension:**
```
claude-code-provider-switcher/
├── package.json
├── src/
│   ├── extension.ts
│   ├── settings-manager.ts
│   └── commands/
│       ├── switch-to-glm.ts
│       ├── switch-to-anthropic.ts
│       └── switch-to-router.ts
├── README.md
└── .vscodeignore
```

### Step 2: Core Functionality

**settings-manager.ts:**
- Read `~/.claude/settings.json`
- Write `~/.claude/settings.json` (with proper JSON formatting)
- Merge with existing settings (don't overwrite hooks, etc.)
- Validate configuration structure

**Commands:**
- `claude-code.switchToGLM` - Switch to Z.AI GLM models
- `claude-code.switchToAnthropic` - Switch back to Anthropic
- `claude-code.switchToRouter` - Switch to Claude Code Router
- `claude-code.showCurrentProvider` - Display current provider

### Step 3: User Interface

**Status Bar:**
- Show current provider (e.g., "Claude Code: GLM-4.6")
- Click to switch providers

**Command Palette:**
- Commands accessible via Cmd+Shift+P

**Settings:**
- Optional: VS Code settings for default provider
- Optional: Quick switch dropdown in settings UI

### Step 4: API Key Management

**SecretStorage Integration:**
- Store `ZAI_API_KEY` securely
- Prompt user on first GLM switch
- Optional: Store per-provider keys

### Step 5: Testing & Validation

**Test Cases:**
1. Switch from Anthropic to GLM
2. Switch from GLM back to Anthropic
3. Switch to Router
4. Verify settings.json is properly formatted
5. Verify existing settings (hooks, etc.) are preserved
6. Test with missing API key (should prompt)
7. Test with invalid API key format

---

## 📚 Reference Documentation

### Internal Documentation
- `Uri-and-Dror-common-repo-toolkit/docs/ai/z_ai_GLP.md` - Z.AI GLM setup guide
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/providers/zai-glm.md` - Provider details
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/configuration.md` - Config hierarchy
- `Uri-and-Dror-common-repo-toolkit/tools/claude-launcher/cc-launch.sh` - Current implementation

### External Resources
- [Claude Code Settings Documentation](https://docs.anthropic.com/en/docs/claude-code/settings)
- [VS Code Extension API](https://code.visualstudio.com/api)
- [VS Code SecretStorage API](https://code.visualstudio.com/api/references/vscode-api#SecretStorage)

---

## ✅ Next Steps

1. **IMMEDIATE:** Perform Phase 1 manual testing (Test 1 and Test 2)
2. **If Test 1 succeeds:** Proceed with Approach 1 (settings.json modification)
3. **If Test 1 fails:** Investigate Cursor's internal configuration system
4. **Document results:** Update this document with test results
5. **Decision point:** Proceed with extension development or document limitations

---

## 🔄 Change Log

- **2025-01-13:** Initial research and documentation created
- Research findings from web search and codebase analysis documented
- Testing plan defined
- Implementation plan outlined (pending test results)

