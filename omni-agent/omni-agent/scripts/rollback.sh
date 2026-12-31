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
restore_latest "$HOME/.codex/AGENTS.md"
restore_latest "$HOME/.bashrc"
restore_latest "$HOME/.zshrc"

# Restore skills directories from backup timestamp directories
for target_dir in "$HOME/.config/opencode/skills" "$HOME/.gemini/skills" "$HOME/.claude/skills" "$HOME/.codex/skills"; do
  latest_bak=$(ls -dt "${target_dir}.bak."* 2>/dev/null | head -n 1 || true)
  if [ -n "$latest_bak" ]; then
    rm -rf "$target_dir"
    mv "$latest_bak" "$target_dir"
    echo "Restored $target_dir <- $latest_bak"
  else
    echo "No backup found for $target_dir"
  fi
done

echo "Rollback complete."