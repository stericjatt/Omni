#!/usr/bin/env bash
set -euo pipefail

restore_latest() {
  local target="$1"
  local latest
  latest=$(ls -t "${target}.bak."* 2>/dev/null | head -n 1 || true)
  if [ -n "$latest" ]; then
    cp "$latest" "$target"
    echo "Restored $target <- $latest"
  else
    echo "No backup found for $target"
  fi
}

restore_latest "$HOME/.config/opencode/opencode.json"
restore_latest "$HOME/.config/opencode/AGENTS.md"
restore_latest "$HOME/.gemini/config/config.json"
restore_latest "$HOME/.gemini/config/AGENTS.md"
restore_latest "$HOME/.gemini/config/mcp_config.json"

restore_latest "$HOME/.claude/settings.json"
restore_latest "$HOME/.claude/CLAUDE.md"
