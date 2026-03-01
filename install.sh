#!/usr/bin/env bash
# =============================================================================
# install.sh — OpenCode Senior Mentor Agent Setup
# =============================================================================
# Copies the senior-mentor agent and opencode.json config to the correct
# locations on any macOS machine that has OpenCode installed.
#
# Usage:
#   chmod +x install.sh
#   ./install.sh
#
# Safe to run multiple times — backs up any existing files before overwriting.
# =============================================================================

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

# ── Paths ─────────────────────────────────────────────────────────────────────
OPENCODE_CONFIG_DIR="$HOME/.config/opencode"
AGENTS_DIR="$OPENCODE_CONFIG_DIR/agents"
CONFIG_FILE="$OPENCODE_CONFIG_DIR/opencode.json"
AGENT_FILE="$AGENTS_DIR/senior-mentor.md"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_AGENT="$SCRIPT_DIR/agents/senior-mentor.md"
SOURCE_CONFIG="$SCRIPT_DIR/opencode.json"

# ── Helpers ───────────────────────────────────────────────────────────────────
log_info()    { echo -e "${BLUE}[info]${RESET}  $*"; }
log_ok()      { echo -e "${GREEN}[ok]${RESET}    $*"; }
log_warn()    { echo -e "${YELLOW}[warn]${RESET}  $*"; }
log_error()   { echo -e "${RED}[error]${RESET} $*"; exit 1; }

backup_if_exists() {
  local file="$1"
  if [[ -f "$file" ]]; then
    local backup="${file}.backup.$(date +%Y%m%d_%H%M%S)"
    cp "$file" "$backup"
    log_warn "Existing file backed up → $backup"
  fi
}

# ── Pre-flight checks ─────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}OpenCode Senior Mentor Agent — Installer${RESET}"
echo "────────────────────────────────────────"
echo ""

# Check OpenCode is installed
if ! command -v opencode &>/dev/null; then
  log_error "opencode is not installed or not in PATH. Install it first: https://opencode.ai"
fi
log_ok "OpenCode found at: $(which opencode)"

# Check source files exist
[[ -f "$SOURCE_AGENT" ]]  || log_error "Missing source file: $SOURCE_AGENT"
[[ -f "$SOURCE_CONFIG" ]] || log_error "Missing source file: $SOURCE_CONFIG"

# ── Create directories ────────────────────────────────────────────────────────
log_info "Creating config directories..."
mkdir -p "$AGENTS_DIR"
log_ok "Directory ready: $AGENTS_DIR"

# ── Install opencode.json ─────────────────────────────────────────────────────
log_info "Installing opencode.json..."

if [[ -f "$CONFIG_FILE" ]]; then
  # Config already exists — merge instead of overwrite
  # Check if it already has a "model" key set by this script
  if grep -q '"model"' "$CONFIG_FILE" 2>/dev/null; then
    log_warn "opencode.json already has a 'model' key. Skipping config overwrite to avoid breaking your setup."
    log_warn "To apply manually, add this to $CONFIG_FILE:"
    echo ""
    echo '    "model": "github-copilot/claude-sonnet-4.6"'
    echo ""
  else
    backup_if_exists "$CONFIG_FILE"
    cp "$SOURCE_CONFIG" "$CONFIG_FILE"
    log_ok "Installed: $CONFIG_FILE"
  fi
else
  cp "$SOURCE_CONFIG" "$CONFIG_FILE"
  log_ok "Installed: $CONFIG_FILE"
fi

# ── Install senior-mentor agent ───────────────────────────────────────────────
log_info "Installing senior-mentor agent..."
backup_if_exists "$AGENT_FILE"
cp "$SOURCE_AGENT" "$AGENT_FILE"
log_ok "Installed: $AGENT_FILE"

# ── Verify ────────────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}Verifying installation...${RESET}"
[[ -f "$AGENT_FILE" ]]  && log_ok "Agent file present:  $AGENT_FILE"  || log_error "Agent file missing!"
[[ -f "$CONFIG_FILE" ]] && log_ok "Config file present: $CONFIG_FILE" || log_error "Config file missing!"

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}Installation complete.${RESET}"
echo ""
echo "How to use:"
echo "  1. Open opencode in any project"
echo "  2. Press Tab to cycle through agents:"
echo "     Build  →  Plan  →  senior-mentor"
echo ""
echo "Workflow:"
echo "  • Use Plan agent to create a plan"
echo "  • When ready, press Tab → switch to senior-mentor"
echo "  • Say 'yes, proceed' — the mentor will teach you step-by-step"
echo "  • senior-mentor uses github-copilot/claude-haiku-4.5 (cheaper model)"
echo "  • Build/Plan use github-copilot/claude-sonnet-4.6 (full model)"
echo ""
