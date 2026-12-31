#!/usr/bin/env bash

# check-skills.sh - Check for available skill updates
#
# Checks all upstream skill repositories listed in skills-manifest.json
# and reports which ones have newer versions available.

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
MANIFEST="$ROOT_DIR/skills-manifest.json"

log() { printf "\033[0;36m[CHECK]\033[0m %s\n" "$*"; }
err() { printf "\033[0;31m[ERROR]\033[0m %s\n" "$*" >&2; }
warn() { printf "\033[0;33m[WARN]\033[0m %s\n" "$*"; }
info() { printf "\033[0;32m[INFO]\033[0m %s\n" "$*"; }

have() { command -v "$1" &> /dev/null; }

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: check-skills.sh [--dry-run] [--help]

Check for available skill updates from upstream repositories.

Options:
  --dry-run    Show what would be updated without making changes
  --help, -h   Show this help

Examples:
  check-skills.sh              # Check for updates
  check-skills.sh --dry-run    # Preview changes without applying
EOF
  exit 0
fi

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  log "DRY RUN MODE - only checking, no changes will be made"
fi

if ! have python3; then
  err "python3 is required to read the manifest"
  exit 1
fi

UPSTREAM_LIST=$(python3 - "$MANIFEST" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
for s in m.get("skills", []):
    print(f"{s.get('id','')}\t{s.get('repo','')}\t{s.get('path','')}")
PY
)

UPSTREAM_COUNT=$(printf '%s\n' "$UPSTREAM_LIST" | grep -c . || true)
log "Found $UPSTREAM_COUNT upstream skills in manifest"

while IFS=$'\t' read -r id repo path; do
  [ -z "$id" ] && continue
  [ -z "$repo" ] && { warn "skip $id: no repo"; continue; }

  clone_dir="$ROOT_DIR/.upstream/$id"
  if [ ! -d "$clone_dir/.git" ]; then
    if [ "$DRY_RUN" = true ]; then
      log "Would clone $id ($repo)"
    else
      log "Missing local copy for $id (run update-skills.sh to fetch)"
    fi
    continue
  fi

  if [ "$DRY_RUN" = true ]; then
    log "Would check $id"
    continue
  fi

  if ! git -C "$clone_dir" fetch --quiet origin 2>/dev/null; then
    warn "Cannot fetch remote for $id - repository may be unreachable"
    continue
  fi

  local_commit=$(git -C "$clone_dir" rev-parse HEAD 2>/dev/null || echo "unknown")
  branch=$(git -C "$clone_dir" rev-parse --abbrev-ref HEAD 2>/dev/null || echo "main")
  remote_commit=$(git -C "$clone_dir" rev-parse "origin/$branch" 2>/dev/null || echo "unknown")
  if [ "$local_commit" != "$remote_commit" ]; then
    log "Update available: $id ($repo)"
  else
    log "Up to date: $id"
  fi
done < <(printf '%s\n' "$UPSTREAM_LIST")

CUSTOM_DIR="$ROOT_DIR/custom-skills"
if [ -d "$CUSTOM_DIR" ]; then
  CUSTOM_COUNT=$(find "$CUSTOM_DIR" -mindepth 1 -maxdepth 1 -type d | wc -l)
  MISSING=0
  for d in "$CUSTOM_DIR"/*/; do
    [ -f "$d/SKILL.md" ] || { warn "Custom skill $(basename "$d") has no SKILL.md"; MISSING=$((MISSING + 1)); }
  done
  info "Custom skills: $CUSTOM_COUNT total, $MISSING missing SKILL.md"
fi

info "All skill checks completed."
