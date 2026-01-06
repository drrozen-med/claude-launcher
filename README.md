# Claude Launcher (cc-launch.sh)

A universal wrapper script for launching **Claude Code CLI** with multiple provider backends.

**What it does:** Lets you use alternative AI providers (Z.AI GLM models, custom routers, local models) with Claude Code without modifying its source code.

**How it works:** Overrides Claude's API endpoints via environment variables before launching the `claude` CLI.

---

## Features

| Provider | Models | Use Case |
|----------|--------|----------|
| `anthropic` (vanilla) | Claude 4.5 (Sonnet/Opus/Haiku) | Official Anthropic API, default behavior |
| `zai` | GLM-4.7, GLM-4.6, GLM-4.5-Air | Cost-effective Chinese LLMs via Z.AI |
| `router` | Custom routing | Rule-based routing via `claude-code-router` |
| `ollama` | Local models | Ollama local models via router |

| Mode | Description |
|------|-------------|
| `interactive` | Default - prompts for approval |
| `yolo` | Auto-approve all actions (`--dangerously-skip-permissions`) |
| `ci` | Non-interactive mode |

---

## Quick Start

### 1. Install Prerequisites

```bash
# Claude Code CLI (required)
npm install -g @anthropic-ai/claude-code

# Or if you have it installed via Cursor
# Make sure 'claude' command is in your PATH
```

### 2. Set Up Credentials

```bash
# Create .env file in this directory
cp .env.example .env

# Edit .env and add your Z.AI API key
# Get your key from: https://open.bigmodel.cn/
```

**Example `.env` file:**
```bash
ZAI_API_KEY=your-actual-api-key-here
```

### 3. Make Script Executable

```bash
chmod +x cc-launch.sh
```

### 4. Launch

```bash
# Interactive menu (choose from list)
./cc-launch.sh

# Or specify directly
./cc-launch.sh --provider zai --model glm-4.7
```

---

## Usage Examples

### Vanilla Claude (Official Anthropic)

```bash
./cc-launch.sh --vanilla
# or
./cc-launch.sh --provider anthropic
```

### Z.AI GLM Models

```bash
# GLM-4.7 (latest, recommended)
./cc-launch.sh --provider zai --model glm-4.7

# GLM-4.6 (performance)
./cc-launch.sh --provider zai --model glm-4.6

# GLM-4.5-Air (cost-effective)
./cc-launch.sh --provider zai --model glm-4.5-air

# YOLO mode (auto-approve all actions)
./cc-launch.sh --provider zai --model glm-4.6 --mode yolo
```

### Custom Router

```bash
# Requires claude-code-router to be running
./cc-launch.sh --provider router
```

---

## Environment Variables

The script works by setting these environment variables before launching Claude Code:

| Variable | Provider | Purpose |
|----------|----------|---------|
| `ANTHROPIC_BASE_URL` | zai, router | Override API endpoint |
| `ANTHROPIC_AUTH_TOKEN` | zai | API key for provider |
| `ANTHROPIC_API_KEY` | router, ollama | Placeholder for router auth |
| `ANTHROPIC_MODEL` | all | Override model selection |
| `ZAI_API_KEY` | zai | Your Z.AI API key |

**For Z.AI provider:**
```bash
export ANTHROPIC_BASE_URL="https://api.z.ai/api/anthropic"
export ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"
export ANTHROPIC_MODEL="glm-4.7"
```

---

## File Structure

```
claude-launcher/
├── cc-launch.sh              # Main launcher script
├── backup-settings-local.sh  # Backup utility for Claude settings
├── .env.example              # Example credentials file
├── .env                      # Your actual credentials (DON'T COMMIT)
├── .gitignore                # Ignore .env and backups
└── docs/                     # Detailed documentation
    ├── README.md                    # This file
    ├── VS_CODE_EXTENSION_INTEGRATION.md  # GUI integration guide
    ├── YOLO_MODE_VSCODE.md          # YOLO mode setup
    ├── BACKUP_RESTORE_PLAN.md       # Backup strategy
    └── TROUBLESHOOTING_YOLO.md      # Troubleshooting guide
```

---

## Troubleshooting

### "Environment variable ZAI_API_KEY is not set"

**Solution:** Create a `.env` file in the same directory as the script with your API key:
```bash
echo 'ZAI_API_KEY=your-key-here' > .env
```

### Script can't find credentials

The script searches for `.env` in multiple locations (in order):
1. `<script-dir>/.env`
2. `<script-dir>/../../credentials/env_files/.env`
3. `<script-dir>/../../credentials/.env`
4. `$HOME/projects/NurseBridge-prep/credentials/env_files/.env`
5. `/Users/urirozen_m4/projects/NurseBridge-prep/credentials/env_files/.env`

**Solution:** Put your `.env` in the script's directory for easiest setup.

### "claude: command not found"

**Solution:** Install Claude Code CLI:
```bash
npm install -g @anthropic-ai/claude-code
```

---

## Advanced Usage

### Integration with CI/CD

```bash
#!/bin/bash
# example-ci-script.sh
./cc-launch.sh --provider zai --model glm-4.6 --mode ci << 'EOF'
# Claude commands here
generate-code --feature xyz
optimize-performance
EOF
```

### Alias Setup

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
alias cc-claude='/path/to/cc-launch.sh --vanilla'
alias cc-glm='/path/to/cc-launch.sh --provider zai --model glm-4.7'
alias cc-glm-yolo='/path/to/cc-launch.sh --provider zai --model glm-4.6 --mode yolo'
```

---

## Security Notes

- **NEVER commit `.env`** file with actual API keys
- **Use `.env.example`** as a template for documentation
- **Rotate keys** if accidentally exposed
- **Check permissions** on `.env` file (`chmod 600 .env`)

---

## Related Tools

- **[claude-code-router](../claude-code-router/)** - Smart routing proxy for Claude API
- **[Uri-and-Dror-common-repo-toolkit](../../)** - Shared development tools

---

## Contributing

Feel free to submit issues, fork, and modify for your needs!

**Key areas for improvement:**
- Add more providers (Together AI, OpenRouter, etc.)
- Add cost tracking per provider
- Add usage statistics

---

## License

MIT License - Feel free to use and modify for your projects.

---

## Credits

Created for the NurseBridge-prep project as part of the Uri-and-Dror-common-repo-toolkit.

**Inspired by:** The need for flexible AI provider routing in Claude Code CLI.
