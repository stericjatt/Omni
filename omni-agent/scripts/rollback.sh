#!/usr/bin/env bash
# omni-agent rollback - cross-platform restore from backups
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/platform.sh"

echo "=== omni-agent rollback ==="
echo "Platform: $PLATFORM_OS ($PLATFORM_ARCH)"

PYTHON_CMD="$(get_python_cmd)"

"$PYTHON_CMD" - << 'PY'
import os
import shutil
from pathlib import Path

home = Path(os.environ.get("HOME", os.environ.get("USERPROFILE", "")))
if os.name == "nt":
    config_dir = Path(os.environ.get("LOCALAPPDATA", str(home / "AppData" / "Local")))
else:
    config_dir = Path(os.environ.get("XDG_CONFIG_HOME", str(home / ".config")))

claude_dir = Path(os.environ.get("HOME", os.environ.get("USERPROFILE", "")))
if os.name == "nt":
    claude_dir = claude_dir / "AppData" / "Roaming" / "claude"
elif os.uname().sysname == "Darwin":
    claude_dir = claude_dir / "Library" / "Application Support" / "claude"
else:
    claude_dir = home / ".claude"

codex_dir = Path(os.environ.get("HOME", os.environ.get("USERPROFILE", "")))
if os.name == "nt":
    codex_dir = codex_dir / ".codex"
elif os.uname().sysname == "Darwin":
    codex_dir = codex_dir / "Library" / "Application Support" / "codex"
else:
    codex_dir = home / ".codex"

def restore_latest(target: Path):
    # Find latest backup: target.bak.TIMESTAMP
    backups = sorted(target.parent.glob(f"{target.name}.bak.*"), key=lambda p: p.stat().st_mtime, reverse=True)
    if backups:
        latest = backups[0]
        if latest.is_dir():
            if target.exists():
                shutil.rmtree(target)
            shutil.move(str(latest), str(target))
        else:
            shutil.copy2(latest, target)
        print(f"Restored {target} <- {latest}")
    else:
        print(f"No backup found for {target}")

# Config files
for target_path in [
    config_dir / "opencode" / "opencode.json",
    config_dir / "opencode" / "AGENTS.md",
    home / ".gemini" / "config" / "config.json",
    home / ".gemini" / "config" / "AGENTS.md",
    home / ".gemini" / "config" / "mcp_config.json",
    claude_dir / "settings.json",
    claude_dir / "CLAUDE.md",
    codex_dir / "AGENTS.md",
    home / ".bashrc",
    home / ".zshrc",
]:
    restore_latest(target_path)

# Skills directories
for target_dir in [
    config_dir / "opencode" / "skills",
    home / ".gemini" / "skills",
    claude_dir / "skills",
    codex_dir / "skills",
]:
    backups = sorted(target_dir.parent.glob(f"{target_dir.name}.bak.*"), key=lambda p: p.stat().st_mtime, reverse=True)
    if backups:
        latest_bak = backups[0]
        if target_dir.exists():
            shutil.rmtree(target_dir)
        shutil.move(str(latest_bak), str(target_dir))
        print(f"Restored {target_dir} <- {latest_bak}")
    else:
        print(f"No backup found for {target_dir}")

print("Rollback complete.")
PY