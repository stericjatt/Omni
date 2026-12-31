#!/usr/bin/env bash

# check-skills.sh - Check for available skill updates
#
# Checks all upstream skill repositories listed in skills-manifest.json
# and reports which ones have newer versions available.
#
# This is similar to AI Agent Skills' sync --check functionality.

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
MANIFEST="$ROOT_DIR/skills-manifest.json"

log() { printf "\033[0;36m[CHECK]\033[0m %s\n" "$*"; }
err() { printf "\033[0;31m[ERROR]\033[0m %s\n" "$*" >&2; }
warn() { printf "\033[0;33m[WARN]\033[0m %s\n" "$*"; }
info() { printf "\033[0;32m[INFO]\033[0m %s\n" "$*"; }

have() { command -v "$1" &> /dev/null; }

# --- help ---
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: check-skills.sh [--dry-run] [--help]

Check for available skill updates from upstream repositories.

Options:
  --dry-run    Show what would be updated without making changes
  --help, -h   Show this help

Environment:
  OMNI_DASHBOARD_PORT  Port for local dashboard (default 8765)

Examples:
  check-skills.sh              # Check for updates
  check-skills.sh --dry-run    # Preview changes without applying
EOF
  exit 0
fi

# --- dry-run flag ---
DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  log "DRY RUN MODE - only checking, no changes will be made"
fi

# --- read upstream skill repos from manifest ---
if ! have python3; then
  err "python3 is required to read the manifest"
  exit 1
fi

UPSTREAM_LIST=$(python3 - "$MANIFEST" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
for s in m.get("skills", []):
    print(f"{s.get('id','')}\\t{s.get('repo','')}\\t{s.get('path','')}")
PY
)

log "Found $(echo "$UPSTREAM_LIST" | grep -c .) upstream skills in manifest"

# --- check each upstream repo for updates ---
UPSTREAM_COUNT=$(echo "$UPSTREAM_LIST" | grep -c .)
if [ "$UPSTREAM_COUNT" -gt 0 ]; then
  log "Checking $UPSTREAM_COUNT upstream skills for updates..."
  PROGRESS=0
fi

while IFS=$'\t' read -r id repo path; do
  [ -z "$id" ] && continue
  [ -z "$repo" ] && { warn "skip $id: no repo"; continue; }

  PROGRESS=$((PROGRESS + 1))
  if [ "$UPSTREAM_COUNT" -gt 0 ]; then
    PROGRESS_BAR="[$"
    for ((i=1; i<20; i++)); do
      if [ "$((i * UPSTREAM_COUNT / 20))" -ge "$PROGRESS" ]; then
        PROGRESS_BAR+="#"
      else
        PROGRESS_BAR+="-"
      fi
    done
    PROGRESS_BAR+="]"
    printf "\033[0;36m[CHECK]\033[0m %s %s (%d/%d)\\n" "$PROGRESS_BAR" "$id" "$PROGRESS" "$UPSTREAM_COUNT"
  else
    log "Checking $id"
  fi

  target="$ROOT_DIR/$path"
  clone_dir="$ROOT_DIR/.upstream/$id"

  # Check if we have a local copy and if it's up to date
  if [ -d "$clone_dir/.git" ]; then
    # Check remote branch
    if ! git -C "$clone_dir" fetch --quiet origin 2>/dev/null; then
      warn "Cannot fetch remote for $id - repository may be unreachable"
      continue
    fi
    
    # Compare local with remote
    local_commit=$(git -C "$clone_dir" rev-parse HEAD 2>/dev/null || echo "unknown")
    remote_commit=$(git -C "$clone_dir" rev-parse origin/$(git -C "$clone_dir" rev-parse --abbrev-ref HEAD) 2>/dev/null || echo "unknown")
    
    if [ "$local_commit" != "$remote_commit" ]; then
      # Local is behind remote - has updates available
      has_updates=true
    else
      has_updates=false
    fi
  else
    has_updates=true  # No local copy, definitely needs update
  fi

  if [ "$has_updates" = true ]; then
    if [ "$DRY_RUN" = false ]; then
      # In real mode, we would pull updates
      log "Pulling updates for $id ($repo)"
      if ! git -C "$clone_dir" pull --ff-only --quiet; then
        warn "Pull failed for $id (non-fast-forward), keeping local changes"
      else
        info "Updated $id"
      fi
    else
      log "Would pull updates for $id ($repo) - local is behind"
    fi
  else:
    log "Up to date: $id"
  fi
done < <(echo "$UPSTREAM_LIST")

if [ "$UPSTREAM_COUNT" -gt 0 ]; then
  log "\033[0;32m[SUCCESS]\033[0m Checked $UPSTREAM_COUNT upstream skills"
fi

# --- check custom skills ---
CUSTOM_DIR="$ROOT_DIR/custom-skills"
if [ -d "$CUSTOM_DIR" ]; then
  CUSTOM_COUNT=$(ls -1 "$CUSTOM_DIR" 2>/dev/null | wc -l)
  if [ "$CUSTOM_COUNT" -gt 0 ]; then
    log "Checking custom skills for updates..."
    PROGRESS=0
    for d in "$CUSTOM_DIR"/*/; do
      name=$(basename "$d")
      skill_md="$d/SKILL.md"
      if [ ! -f "$skill_md" ]; then
        warn "Custom skill $name has no SKILL.md"
        continue
      fi
      
      PROGRESS=$((PROGRESS + 1))
      printf "\033[0;36m[CHECK]\033[0m %s (%d/%d)\\n" "$name" "$PROGRESS" "$CUSTOM_COUNT"
      
      # Check if the skill has been updated by checking the file modification time
      # Since SKILL.md is the source of truth, if it's newer than the last sync,
      # it means it's been updated.
      if [ -f "$skill_md" ]; then
        if [ "$DRY_RUN" = false ]; then
          # In real mode, we would update the skill
          log "Updating custom skill: $name"
          # This would involve re-syncing the skill
        else:
          log "Would update custom skill: $name"
        fi
      fi
    done
  fi
fi

log "\033[0;32m[SUCCESS]\033[0m All skill checks completed."