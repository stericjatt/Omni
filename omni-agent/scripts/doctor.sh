#!/usr/bin/env bash
set -euo pipefail

echo "=== omni-agent doctor ==="
for cmd in git node npx python3; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "  [OK] $cmd ($(command -v "$cmd"))"
  else
    echo "  [MISSING] $cmd"
  fi
done

for cli in opencode agy claude codex omniroute; do
  if command -v "$cli" >/dev/null 2>&1; then
    echo "  [FOUND] $cli"
  else
    echo "  [ABSENT] $cli (optional)"
  fi
done

echo "--- Config checks ---"
python3 - << 'PY'
import json
from pathlib import Path

for label, p in [
    ("OpenCode config", Path.home() / ".config/opencode/opencode.json"),
    ("AGY config", Path.home() / ".gemini/config/config.json"),
    ("AGY mcp_config", Path.home() / ".gemini/config/mcp_config.json"),
]:
    if not p.exists():
        print(f"  [ABSENT] {label}: {p}")
        continue
    try:
        json.loads(p.read_text(encoding="utf-8"))
        print(f"  [VALID JSON] {label}: {p}")
    except Exception as e:
        print(f"  [INVALID JSON] {label}: {e}")

for label, d in [
    ("OpenCode skills", Path.home() / ".config/opencode/skills"),
    ("AGY skills", Path.home() / ".gemini/skills"),
]:
    if d.exists():
        n = sum(1 for x in d.iterdir() if x.is_dir() and (x / "SKILL.md").is_file())
        print(f"  [OK] {label}: {n} valid SKILL.md folders")
    else:
        print(f"  [ABSENT] {label}: {d}")
PY

echo "--- Local router check ---"
if curl -sf --max-time 3 http://127.0.0.1:20128/v1/models >/dev/null 2>&1; then
  echo "  [LIVE] OmniRoute responding at http://127.0.0.1:20128/v1/models"
else
  echo "  [OFFLINE] OmniRoute not reachable on http://127.0.0.1:20128"
fi
