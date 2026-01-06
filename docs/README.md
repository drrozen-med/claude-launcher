# Claude Launcher Documentation

This directory contains documentation for the `cc-launch.sh` script and related integration efforts.

## Documents

### [VS_CODE_EXTENSION_INTEGRATION.md](./VS_CODE_EXTENSION_INTEGRATION.md)
Comprehensive findings and plans for integrating `cc-launch.sh` functionality into Cursor IDE's embedded Claude Code GUI extension. Includes:
- Research findings
- Proposed approaches
- Testing plan
- Implementation plan
- Known gaps and risks

### [BACKUP_RESTORE_PLAN.md](./BACKUP_RESTORE_PLAN.md)
**CRITICAL:** Robust backup and restore strategy for `~/.claude/settings.json` modifications. Since settings.json cannot be tracked in Git (it's in the user's home directory), this plan provides:
- Timestamped backup system (`~/.claude/backups/`)
- Manifest.json for backup metadata and indexing
- SHA256 checksum verification for integrity
- Backup rotation and retention policies
- Restore functionality with safety backups
- Integration points for scripts and extensions

### [RESEARCH_NOTES.md](./RESEARCH_NOTES.md)
Raw research notes from investigating GLM integration with Cursor's Claude Code GUI. Includes:
- Web search results
- Codebase analysis
- Unknowns and assumptions
- Confidence assessment
- Alternative approaches

## Quick Reference

### Current Implementation (`cc-launch.sh`)
- **Location:** `../cc-launch.sh`
- **Purpose:** Wrapper script for launching Claude Code CLI with different providers (Anthropic/GLM/Router)
- **Method:** Sets environment variables before launching `claude` command
- **Status:** ✅ Working for CLI version

### Research Status
- **Goal:** Apply same functionality to Cursor's GUI extension
- **Confidence:** 60-70% (pending manual testing)
- **Next Step:** Perform manual verification tests (see VS_CODE_EXTENSION_INTEGRATION.md)

### [YOLO_MODE_VSCODE.md](./YOLO_MODE_VSCODE.md)
Complete guide for enabling "YOLO mode" (auto-approve permissions) in Claude Code VS Code/Cursor extension. Includes:
- Permission-based YOLO mode (recommended)
- Pattern reference for Bash commands, file access, MCP tools
- Full project configuration example
- Troubleshooting guide
- Comparison: CLI vs VS Code Extension

### Related Documentation
- `Uri-and-Dror-common-repo-toolkit/docs/ai/z_ai_GLP.md` - Z.AI GLM setup guide
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/providers/zai-glm.md` - Provider details
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/launcher.md` - Launcher documentation
- `Uri-and-Dror-common-repo-toolkit/docs/claude_code/our_modeifications/project-permissions.md` - Project permissions guide

