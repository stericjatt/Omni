#!/usr/bin/env bash
# omni-agent doctor - cross-platform verification
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/platform.sh"

echo "=== omni-agent doctor ==="
echo "Platform: $PLATFORM_OS ($PLATFORM_ARCH)"

PYTHON_CMD="$(get_python_cmd)"
NPM_CMD="$(get_npm_cmd)"

# Check core tools
for cmd in git node "$NPM_CMD" "$PYTHON_CMD"; do
  if command_exists "$cmd"; then
    echo "  [OK] $cmd ($(get_command_path "$cmd"))"
  else
    echo "  [MISSING] $cmd"
  fi
done

# Check CLIs
for cli in opencode agy claude codex omniroute; do
  if command_exists "$cli"; then
    echo "  [FOUND] $cli"
  else
    echo "  [ABSENT] $cli (optional)"
  fi
done

echo "--- Config checks ---"
"$PYTHON_CMD" - << 'PY'
import json
import os
from pathlib import Path

home = Path(os.environ.get("HOME", os.environ.get("USERPROFILE", "")))
config_dir = Path(os.environ.get("LOCALAPPDATA", os.environ.get("XDG_CONFIG_HOME", str(home / ".config"))))
if os.name == "nt" and "LOCALAPPDATA" not in os.environ:
    config_dir = home / "AppData" / "Local"

# OpenCode config
opencode_config = config_dir / "opencode" / "opencode.json"
if opencode_config.exists():
    try:
        json.loads(opencode_config.read_text(encoding="utf-8"))
        print(f"  [VALID JSON] OpenCode config: {opencode_config}")
    except Exception as e:
        print(f"  [INVALID JSON] OpenCode config: {e}")
else:
    print(f"  [ABSENT] OpenCode config: {opencode_config}")

# AGY config
agy_config = home / ".gemini" / "config" / "config.json"
if agy_config.exists():
    try:
        json.loads(agy_config.read_text(encoding="utf-8"))
        print(f"  [VALID JSON] AGY config: {agy_config}")
    except Exception as e:
        print(f"  [INVALID JSON] AGY config: {e}")
else:
    print(f"  [ABSENT] AGY config: {agy_config}")

# AGY mcp_config
agy_mcp = home / ".gemini" / "config" / "mcp_config.json"
if agy_mcp.exists():
    try:
        json.loads(agy_mcp.read_text(encoding="utf-8"))
        print(f"  [VALID JSON] AGY mcp_config: {agy_mcp}")
    except Exception as e:
        print(f"  [INVALID JSON] AGY mcp_config: {e}")
else:
    print(f"  [ABSENT] AGY mcp_config: {agy_mcp}")

# Skills directories
for label, d in [
    ("OpenCode skills", config_dir / "opencode" / "skills"),
    ("AGY skills", home / ".gemini" / "skills"),
]:
    if d.exists():
        n = sum(1 for x in d.iterdir() if x.is_dir() and (x / "SKILL.md").is_file())
        print(f"  [OK] {label}: {n} valid SKILL.md folders")
    else:
        print(f"  [ABSENT] {label}: {d}")

PY

echo "--- Local router check ---"
if check_http_endpoint "http://127.0.0.1:20128/v1/models" 3; then
  echo "  [LIVE] OmniRoute responding at http://127.0.0.1:20128/v1/models"
else
  echo "  [OFFLINE] OmniRoute not reachable on http://127.0.0.1:20128"
fi