#!/usr/bin/env bash
# omni-agent rollback - cross-platform restore from backups
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
source "$SCRIPT_DIR/platform.sh"

echo "=== omni-agent rollback ==="
echo "Platform: $PLATFORM_OS ($PLATFORM_ARCH)"

PYTHON_CMD="$(get_python_cmd)"

OMNI_REPO_ROOT="$REPO_ROOT" "$PYTHON_CMD" << 'PY'
import os
import re
import shutil
import sys
from pathlib import Path


def _native(path):
    """Convert a Git Bash path like /c/Users/x to C:/Users/x on Windows."""
    if not path or sys.platform != "win32" or not path.startswith("/"):
        return path
    m = re.match(r"^/([a-zA-Z])/(.*)$", path)
    if m:
        return f"{m.group(1).upper()}:/{m.group(2)}"
    return path


home = Path(_native(os.environ.get("HOME") or os.environ.get("USERPROFILE") or ""))

# Same layout as install.sh on every OS (Linux, macOS, Windows Git Bash)
xdg = os.environ.get("XDG_CONFIG_HOME")
config_dir = Path(_native(xdg)) if xdg else home / ".config"
claude_dir = home / ".claude"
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
            try:
                shutil.copy2(latest, target)
            except OSError as e:
                print(f"Warning: could not restore {target}: {e}")
        print(f"Restored {target} <- {latest}")
    else:
        print(f"No backup found for {target}")

def restore_skills_dir(target_dir: Path):
    # Skills dirs: install.sh backs up INDIVIDUAL skill folders as skill.bak.TIMESTAMP
    # inside the skills/ parent directory, NOT the skills dir itself
    # So we look for *.bak.* files inside the skills directory
    if not target_dir.exists():
        print(f"Target skills dir does not exist: {target_dir}")
        return

    # First, collect all backup skill names
    skill_backups = sorted(target_dir.glob("*.bak.*"), key=lambda p: p.stat().st_mtime, reverse=True)
    backed_up_skills = set()
    if skill_backups:
        # Group by skill name (before .bak.)
        from collections import defaultdict
        by_skill = defaultdict(list)
        for bak in skill_backups:
            # Only process directories (skills are directories, not files)
            if not bak.is_dir():
                continue
            skill_name = bak.name.split(".bak.")[0]
            by_skill[skill_name].append(bak)
            backed_up_skills.add(skill_name)

        # Restore from backups
        for skill_name, backups in by_skill.items():
            latest = backups[0]
            dst = target_dir / skill_name
            if dst.exists():
                shutil.rmtree(dst)
            if latest.is_dir():
                shutil.move(str(latest), str(dst))
            else:
                shutil.copy2(latest, dst)
            print(f"Restored {dst} <- {latest}")
    else:
        print(f"No skill backups found in {target_dir}")

    # After restoring, remove any skill directories that don't have a backup
    # These are newly installed skills that should be removed on rollback
    for skill_dir in target_dir.iterdir():
        if skill_dir.is_dir() and skill_dir.name not in backed_up_skills:
            shutil.rmtree(skill_dir)
            print(f"Removed newly installed skill (no backup): {skill_dir}")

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

# Skills directories - restore individual skill backups
for target_dir in [
    config_dir / "opencode" / "skills",
    home / ".gemini" / "skills",
    claude_dir / "skills",
    codex_dir / "skills",
]:
    restore_skills_dir(target_dir)

# Restore repo's custom-skills directory (source of truth) - backed up as custom-skills.bak.TIMESTAMP at repo root
repo_root = Path(os.environ.get("OMNI_REPO_ROOT", str(Path.cwd())))
repo_root = repo_root.expanduser()
# Also check common locations if OMNI_REPO_ROOT not set
repo_locations = [
    repo_root,
    Path.cwd(),
]
repo_custom_skills_restored = False
for rl in repo_locations:
    if not rl:
        continue
    repo_root = rl if rl.is_dir() else rl.parent
    # Look for backup at repo root: custom-skills.bak.TIMESTAMP
    backups = sorted(repo_root.glob("custom-skills.bak.*"), key=lambda p: p.stat().st_mtime, reverse=True)
    if backups:
        latest = backups[0]
        target = repo_root / "custom-skills"
        if target.exists():
            shutil.rmtree(target)
        shutil.move(str(latest), str(target))
        print(f"Restored repo custom-skills <-> {latest}")
        repo_custom_skills_restored = True
        break

if not repo_custom_skills_restored:
    print("No repo custom-skills backup found to restore")

print("Rollback complete.")
PY
