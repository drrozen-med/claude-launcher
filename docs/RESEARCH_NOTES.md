# Research Notes - Claude Code GUI Extension Integration

**Date:** 2025-01-13  
**Purpose:** Raw research notes and findings from investigating GLM integration with Cursor's Claude Code GUI

---

## Web Search Results Summary

### Query 1: "Claude Code ANTHROPIC_BASE_URL settings.json Z.AI GLM works"

**Findings:**
- ✅ VS Code extension can be configured via `~/.claude/settings.json`
- ✅ Environment variables can be set in settings.json `env` section
- ✅ Alternative: VS Code settings.json with `claudeCode.environmentVariables`
- ⚠️ Most examples reference CLI, not GUI explicitly

**Sources:**
- docs.claude.com (official documentation)
- support.anthropic.com (support articles)
- Various blog posts and guides

### Query 2: "Z.AI GLM Claude Code ANTHROPIC_BASE_URL api.z.ai/api/anthropic"

**Findings:**
- ✅ Multiple guides confirm Z.AI endpoint works with Claude Code
- ✅ `cc-launch.sh` style scripts exist (e.g., claude-code-switch project)
- ⚠️ Still focused on CLI usage patterns

**Sources:**
- GitHub: foreveryh/claude-code-switch
- Multiple integration guides

### Query 3: "ANTHROPIC_BASE_URL Claude Code Z.AI GLM-4.6"

**Findings:**
- ✅ Configuration via settings.json is documented approach
- ✅ Environment variables also work
- ⚠️ Settings file method noted as "more reliable"

### Query 4: "Cursor IDE ANTHROPIC_BASE_URL ~/.claude/settings.json GLM Z.AI"

**Findings:**
- ⚠️ No specific Cursor IDE documentation found
- ✅ VS Code extension configuration methods apply (Cursor is VS Code-based)
- ⚠️ No definitive confirmation for Cursor specifically

---

## Codebase Analysis

### Key Files Reviewed

1. **`Uri-and-Dror-common-repo-toolkit/docs/ai/z_ai_GLP.md`**
   - Step 2: Configure via `~/.claude/settings.json`
   - Step 3: Alternative environment variables method
   - Note: "settings file method is more reliable"
   - Step 4: Test with `claude .` command (CLI)

2. **`Uri-and-Dror-common-repo-toolkit/docs/claude_code/providers/zai-glm.md`**
   - Documents environment variable approach
   - References `cc-launch.sh` script
   - Examples show CLI usage

3. **`Uri-and-Dror-common-repo-toolkit/docs/claude_code/configuration.md`**
   - Documents configuration hierarchy
   - `~/.claude/settings.json` is user global settings
   - Mentions project-specific settings

4. **`Uri-and-Dror-common-repo-toolkit/docs/claude_code/our_modeifications/global-settings.md`**
   - Recommends minimal global settings
   - Notes that environment variables are unreliable
   - Settings file is preferred

5. **`Uri-and-Dror-common-repo-toolkit/tools/claude-launcher/cc-launch.sh`**
   - Uses environment variables approach
   - Sets: ANTHROPIC_BASE_URL, ANTHROPIC_AUTH_TOKEN, ANTHROPIC_MODEL
   - Launches CLI command

### Observations

**Documentation Pattern:**
- All documentation focuses on CLI version (`claude` command)
- Examples show: "Start Claude Code: `claude .`"
- No explicit mention of GUI/embedded version configuration

**Configuration Methods:**
1. Environment variables (export before running)
2. `~/.claude/settings.json` with `env` section (preferred method)

**Reliability:**
- Settings file method noted as "more reliable"
- Environment variables "sometimes don't work properly"

---

## Unknowns & Assumptions

### Assumptions (Not Confirmed)

1. **Cursor GUI reads `~/.claude/settings.json`**
   - Based on: Cursor is VS Code-based, VS Code extension docs mention settings.json
   - Not confirmed: No explicit documentation

2. **GUI uses same configuration system as CLI**
   - Based on: Shared codebase likely
   - Not confirmed: Different processes may have different config loading

3. **Settings apply after Cursor restart**
   - Based on: Standard behavior for most applications
   - Not confirmed: Unknown reload mechanism

### Known Unknowns

1. **Where does Cursor GUI store its configuration?**
   - Hypothesis: `~/.claude/settings.json`
   - Alternative: Cursor-specific location
   - Alternative: VS Code settings mechanism

2. **When does GUI load configuration?**
   - Startup only?
   - Can it reload dynamically?
   - Does it watch config file?

3. **Does GUI inherit environment variables?**
   - Only if launched from terminal?
   - System-wide env vars?
   - Cursor-specific env var mechanism?

4. **Does GUI respect `env` section in settings.json?**
   - CLI clearly does
   - GUI unknown

---

## Confidence Assessment

### Confidence Level: 60-70%

**Reasons for Confidence:**
- ✅ CLI version definitely works with settings.json
- ✅ VS Code extension docs suggest similar approach
- ✅ Shared codebase likely means shared config system
- ✅ Cursor is VS Code-based (should inherit behavior)

**Reasons for Uncertainty:**
- ⚠️ No explicit GUI documentation found
- ⚠️ All examples show CLI usage
- ⚠️ GUI may use different configuration mechanism
- ⚠️ Process isolation may prevent config file reading

**Risk Factors:**
1. Configuration file location may differ
2. Configuration loading timing may differ
3. Environment variable inheritance may not work
4. Extension may not have permissions to modify config file

---

## Testing Recommendations

### Critical Tests (Must Do Before Development)

**Test 1: Settings File**
- Edit `~/.claude/settings.json` manually
- Add GLM configuration
- Restart Cursor completely
- Verify model in GUI

**Test 2: Environment Variables**
- Set env vars in shell
- Launch Cursor from that shell
- Verify model in GUI

**Test 3: File Location Discovery**
- Search for other config files Cursor might use
- Check Cursor-specific directories
- Look for VS Code settings that might apply

### Secondary Tests (If Primary Tests Fail)

**Test 4: Process Inspection**
- Check what config files Cursor GUI process reads
- Inspect process environment variables
- Look for config-related file handles

**Test 5: Extension API Investigation**
- Research Cursor extension API
- Check for model configuration endpoints
- Look for settings modification APIs

---

## Alternative Approaches (If Primary Fails)

### Approach A: Cursor-Specific Configuration

If Cursor uses different config location:
- Discover actual location
- Create extension that modifies Cursor config
- May require different file format/structure

### Approach B: Launch-Time Configuration

If GUI doesn't read runtime config:
- Create wrapper script that sets env vars
- Launch Cursor from script
- Modify system launch configuration

### Approach C: Proxy/Middleware

If direct config doesn't work:
- Run local proxy (like claude-code-router)
- Point GUI to proxy
- Proxy routes to desired provider
- Similar to router approach in cc-launch.sh

### Approach D: Extension API Hook

If Cursor has extension API for model selection:
- Use official API if available
- May require different implementation
- Depends on Cursor's architecture

---

## Resources & Links

### Internal
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/` - Claude Code documentation
- `Uri-and-Dror-common-repo-toolkit/tools/claude-launcher/cc-launch.sh` - Current implementation

### External
- [Claude Code Settings](https://docs.anthropic.com/en/docs/claude-code/settings)
- [Cursor Documentation](https://docs.cursor.com/)
- [VS Code Extension API](https://code.visualstudio.com/api)
- [Z.AI API Documentation](https://docs.z.ai/)

---

## Notes & Observations

**Documentation Gap:**
- Clear documentation exists for CLI
- GUI/embedded version documentation is sparse
- May indicate GUI uses same system (documented via CLI)
- Or may indicate GUI configuration is not officially supported

**Community Patterns:**
- Multiple guides exist for CLI configuration
- Fewer examples for GUI/embedded version
- Community seems to focus on CLI usage

**Technical Feasibility:**
- Settings file modification is straightforward
- VS Code extension can read/write files
- API key storage via SecretStorage is standard
- Main unknown is whether GUI respects the config

---

## Next Steps

1. ✅ Document findings (this file)
2. ⏳ Create main findings document
3. ⏳ Perform manual testing (Test 1 & Test 2)
4. ⏳ Update documentation with test results
5. ⏳ Make go/no-go decision based on results

