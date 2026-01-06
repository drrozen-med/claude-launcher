#!/bin/bash

# cc-launch.sh: A wrapper for launching the Claude Code CLI with easy configuration presets.

# --- Configuration ---
# Default values
DEFAULT_PROVIDER="anthropic"
DEFAULT_MODEL=""
DEFAULT_MODE="yolo"
CCR_PATH_RELATIVE_TO_SCRIPT="../claude-code-router"
CCR_PORT="3456"

# --- Helper Functions ---
load_credentials() {
    # If ZAI_API_KEY is already set, don't override it
    if [ -n "$ZAI_API_KEY" ]; then
        return 0
    fi
    
    # Find the project root (where this script is located)
    local script_dir
    script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &> /dev/null && pwd)
    
    # Try multiple possible locations for credentials
    local possible_paths=(
        "$script_dir/.env"  # Check for symlink in script's directory first
        "$script_dir/../../credentials/env_files/.env"
        "$script_dir/../../credentials/.env"
        "$HOME/projects/NurseBridge-prep/credentials/env_files/.env"
        "$HOME/projects/NurseBridge-prep/credentials/.env"
        "/Users/urirozen_m4/projects/NurseBridge-prep/credentials/env_files/.env"
        "/Users/urirozen_m4/projects/NurseBridge-prep/credentials/.env"
        "/Users/urirozen/projects/NurseBridge-prep/credentials/env_files/.env"
        "/Users/urirozen/projects/NurseBridge-prep/credentials/.env"
    )
    
    local creds_file=""
    for path in "${possible_paths[@]}"; do
        if [ -f "$path" ]; then
            creds_file="$path"
            break
        fi
    done
    
    if [ -z "$creds_file" ]; then
        return 1  # No credentials file found
    fi
    
    # Try to extract ZAI_API_KEY or ZHIPUAI_API_KEY
    local zai_key=$(grep -E "^ZAI_API_KEY=" "$creds_file" 2>/dev/null | cut -d'=' -f2- | tr -d '"' | tr -d "'" | head -1)
    local zhipu_key=$(grep -E "^ZHIPUAI_API_KEY=" "$creds_file" 2>/dev/null | cut -d'=' -f2- | tr -d '"' | tr -d "'" | head -1)
    
    # Use ZAI_API_KEY if found, otherwise fall back to ZHIPUAI_API_KEY
    if [ -n "$zai_key" ]; then
        export ZAI_API_KEY="$zai_key"
    elif [ -n "$zhipu_key" ]; then
        export ZAI_API_KEY="$zhipu_key"
    fi
}

print_usage() {
    echo "Usage: $0 [options]"
    echo ""
    echo "An easy-to-use launcher for the Claude Code CLI."
    echo ""
    echo "OPTIONS:"
    echo "  --provider <name>     Specify the provider"
    echo "  --model <model_id>    Specify the model ID to use"
    echo "  --mode <mode>         Specify the run mode"
    echo "  --vanilla             Use direct Anthropic provider with no overrides (shortcut for --provider anthropic)"
    echo "  --help                Display this help message"
    echo ""
    echo "AVAILABLE PROVIDERS:"
    echo "  anthropic            Direct connection to Anthropic API (vanilla Claude 4.5)"
    echo "  zai                  Z.AI GLM models (GLM-4.7, GLM-4.6, GLM-4.5-Air)"
    echo "  router               Claude Code Router (rule-based routing)"
    echo "  ollama               Ollama local models (via router)"
    echo ""
    echo "AVAILABLE MODELS (by provider):"
    echo "  Anthropic:"
    echo "    (vanilla mode - Claude Code will use Claude 4.5 models)"
    echo "    claude-4.5-sonnet, claude-4.5-opus, claude-4.5-haiku"
    echo "    (omit --model to let Claude Code choose automatically)"
    echo ""
    echo "  Z.AI (GLM):"
    echo "    glm-4.7            (Latest - recommended)"
    echo "    glm-4.6           (Performance)"
    echo "    glm-4.5-air       (Cost-effective)"
    echo ""
    echo "AVAILABLE MODES:"
    echo "  interactive          Interactive mode (default)"
    echo "  yolo                 Auto-approve all actions (--dangerously-skip-permissions)"
    echo "  ci                   CI mode (non-interactive)"
    echo ""
    echo "EXAMPLES:"
    echo "  $0 --vanilla                    # Vanilla Claude 4.5 (no model override)"
    echo "  $0 --provider anthropic         # Same as --vanilla"
    echo "  $0 --provider zai --model glm-4.7"
    echo "  $0 --provider zai --model glm-4.6"
    echo "  $0 --provider zai --model glm-4.5-air --mode yolo"
    echo ""
    echo "If no options are provided, an interactive menu will be displayed."
}

check_api_key() {
    local key_var_name="$1"
    local key_display_name="$2"
    if [ -z "${!key_var_name}" ]; then
        echo "ERROR: Environment variable $key_var_name is not set." >&2
        echo "Please set your $key_display_name API key to use this provider." >&2
        echo "Example: export $key_var_name=\"your-key-here\"" >&2
        exit 1
    fi
}

start_router() {
    local script_dir
    script_dir=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )
    local ccr_path="$script_dir/$CCR_PATH_RELATIVE_TO_SCRIPT"

    if ! pgrep -f "claude-code-router" > /dev/null; then
        echo "Claude Code Router is not running. Starting it now..."
        if [ -d "$ccr_path" ]; then
            (cd "$ccr_path" && npm start > /tmp/ccr.log 2>&1 &)
            sleep 3 # Give it a moment to start up
            if ! pgrep -f "claude-code-router" > /dev/null; then
                echo "ERROR: Failed to start Claude Code Router. Check logs at /tmp/ccr.log" >&2
                exit 1
            fi
            echo "Router started successfully on port $CCR_PORT."
        else
            echo "ERROR: Claude Code Router directory not found at $ccr_path" >&2
            exit 1
        fi
    else
        echo "Claude Code Router is already running."
    fi
}


# --- Argument Parsing ---
PROVIDER="$DEFAULT_PROVIDER"
MODEL="$DEFAULT_MODEL"
MODE="$DEFAULT_MODE"
PROVIDER_SET=false

# Check if any arguments were passed
if [ "$#" -gt 0 ]; then
    PROVIDER_SET=true
fi

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --provider) PROVIDER="$2"; shift ;;
        --model) MODEL="$2"; shift ;;
        --mode) MODE="$2"; shift ;;
        --vanilla) PROVIDER="anthropic"; MODEL=""; shift ;;
        --help) print_usage; exit 0 ;;
        *) echo "Unknown parameter passed: $1"; print_usage; exit 1 ;;
    esac
    shift
done


# --- Main Logic ---

# Interactive Menu if no flags were provided
if ! $PROVIDER_SET; then
    echo "Select a Claude Code launch profile:"
    options=(
        "Anthropic (Vanilla - Claude 4.5)"
        "Z.AI (GLM-4.7 - Latest)"
        "Z.AI (GLM-4.6 - Performance)"
        "Z.AI (GLM-4.5-Air - Cost-Effective)"
        "Claude Code Router (Rule-based)"
        "Ollama (Local Model via Router)"
        "Quit"
    )
    select opt in "${options[@]}"; do
        case $opt in
            "Anthropic (Vanilla - Claude 4.5)")
                PROVIDER="anthropic"
                MODEL=""  # Very vanilla - let Claude Code choose
                break
                ;;
            "Z.AI (GLM-4.7 - Latest)")
                PROVIDER="zai"
                MODEL="glm-4.7"
                break
                ;;
            "Z.AI (GLM-4.6 - Performance)")
                PROVIDER="zai"
                MODEL="glm-4.6"
                break
                ;;
            "Z.AI (GLM-4.5-Air - Cost-Effective)")
                PROVIDER="zai"
                MODEL="glm-4.5-air"
                break
                ;;
            "Claude Code Router (Rule-based)")
                PROVIDER="router"
                break
                ;;
            "Ollama (Local Model via Router)")
                PROVIDER="ollama"
                break
                ;;
            "Quit")
                exit 0
                ;;
            *) echo "Invalid option $REPLY";;
        esac
    done
fi


# --- Environment Setup based on Provider ---
echo "--- Preparing to launch Claude Code ---"
echo "Provider: $PROVIDER"
[ -n "$MODEL" ] && echo "Model: $MODEL"
echo "Mode: $MODE"
echo "-------------------------------------"

# Unset all potentially conflicting variables first
# CRITICAL: For vanilla Claude mode, these must be unset to avoid interference
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_MODEL
unset ANTHROPIC_AUTH_TOKEN
# Also unset provider-specific variables that might interfere
unset ZAI_API_KEY

    case $PROVIDER in
    anthropic)
        echo "Mode: Direct connection to Anthropic (vanilla mode)."
        # Ensure all GLM/Z.AI variables are unset for vanilla mode
        unset ZAI_API_KEY
        unset ANTHROPIC_BASE_URL
        unset ANTHROPIC_AUTH_TOKEN
        # Only set ANTHROPIC_MODEL if explicitly requested
        # If MODEL is empty, Claude Code will use its own model selection
        if [ -n "$MODEL" ]; then
            export ANTHROPIC_MODEL="$MODEL"
        fi
        ;;
    zai)
        # Load credentials only when using Z.AI provider
        if ! load_credentials; then
            echo "Warning: Could not find credentials file. Trying to load ZAI_API_KEY from environment..." >&2
        fi
        check_api_key "ZAI_API_KEY" "Z.AI"
        export ANTHROPIC_BASE_URL="https://api.z.ai/api/anthropic"
        export ANTHROPIC_AUTH_TOKEN="$ZAI_API_KEY"
        if [ -n "$MODEL" ]; then
            export ANTHROPIC_MODEL="$MODEL"
        else
            export ANTHROPIC_MODEL="glm-4.6" # Default for Z.AI
        fi
        ;;
    router)
        # Ensure Z.AI variables are unset when using router
        unset ZAI_API_KEY
        start_router
        export ANTHROPIC_BASE_URL="http://localhost:$CCR_PORT"
        export ANTHROPIC_API_KEY="placeholder-key-router-handles-auth"
        ;;
    ollama)
        # Ensure Z.AI variables are unset when using ollama
        unset ZAI_API_KEY
        echo "Note: Ollama provider requires claude-code-router to be configured for it."
        start_router
        export ANTHROPIC_BASE_URL="http://localhost:$CCR_PORT"
        export ANTHROPIC_API_KEY="placeholder-key-router-handles-auth"
        # The router's config.json should be set up to route to ollama
        ;;
    *)
        echo "Error: Invalid provider '$PROVIDER' selected."
        exit 1
        ;;
esac


# --- Final Command Execution ---
CLAUDE_CMD="claude"

if [ "$MODE" == "yolo" ] || [ "$MODE" == "ci" ]; then
    CLAUDE_CMD="$CLAUDE_CMD --dangerously-skip-permissions"
    echo "Running in YOLO mode: auto-approving all actions."
fi

echo "Executing: $CLAUDE_CMD"
echo "-------------------------------------"

# Execute the final command
eval "$CLAUDE_CMD"
