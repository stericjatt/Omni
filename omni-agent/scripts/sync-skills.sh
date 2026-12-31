#!/usr/bin/env bash
# sync-skills.sh - Idempotently update all Omni skills (custom + upstream)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$ROOT_DIR/skills-manifest.json"
CUSTOM_DIR="$ROOT_DIR/custom-skills"

log() { printf '\033[0;36m[SYNC]\033[0m %s\n' "$*"; }
err() { printf '\033[0;31m[ERROR]\033[0m %s\n' "$*" >&2; }
warn() { printf '\033[0;33m[WARN]\033[0m %s\n' "$*"; }
info() { printf '\033[0;32m[INFO]\033[0m %s\n' "$*"; }

have() { command -v "$1" >/dev/null 2>&1; }

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: sync-skills.sh [--dry-run] [--help]

Sync all Omni skills (custom + upstream) from skills-manifest.json

Options:
  --dry-run    Show what would be synced without making changes
  --help, -h   Show this help

Examples:
  sync-skills.sh              # Full sync
  sync-skills.sh --dry-run    # Preview changes
EOF
  exit 0
fi

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  log "DRY RUN MODE - no changes will be made"
fi

if ! have python3; then
  err "python3 is required to read the manifest"
  exit 1
fi

UPSTREAM_LIST=$(python3 - "$MANIFEST" <<'PY'
import json, sys
m=json.load(open(sys.argv[1]))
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
  if [ "$DRY_RUN" = true ]; then
    if [ -d "$clone_dir/.git" ]; then
      log "Would update $id ($repo)"
    else
      log "Would clone $id ($repo)"
    fi
    continue
  fi

  if [ ! -d "$clone_dir/.git" ]; then
    log "cloning $id ($repo)"
    mkdir -p "$ROOT_DIR/.upstream"
    if ! git clone --depth 1 --quiet "$repo" "$clone_dir"; then
      err "clone failed for $id"
      continue
    fi
    info "cloned $id"
  else
    log "pulling $id"
    if ! git -C "$clone_dir" pull --ff-only --quiet; then
      warn "pull non-ff for $id (local changes) - skipped"
    else
      info "pulled $id"
    fi
  fi
done <<< "$UPSTREAM_LIST"

if [ "$UPSTREAM_COUNT" -gt 0 ]; then
  log "\033[0;32m[SUCCESS]\033[0m Synced $UPSTREAM_COUNT upstream skills"
fi

if [ -d "$CUSTOM_DIR" ]; then
  CUSTOM_COUNT=$(find "$CUSTOM_DIR" -mindepth 1 -maxdepth 1 -type d | wc -l)
  MISSING=0
  for d in "$CUSTOM_DIR"/*/; do
    [ -f "$d/SKILL.md" ] || { warn "skip $(basename "$d"): no SKILL.md"; MISSING=$((MISSING + 1)); }
  done
  info "Verified $CUSTOM_COUNT custom skills ($MISSING missing SKILL.md)"
fi

if [ "$DRY_RUN" = true ]; then
  if [ -f "$ROOT_DIR/scripts/sync-agents.py" ]; then
    python3 "$ROOT_DIR/scripts/sync-agents.py" --dry-run
  fi
elif [ -f "$ROOT_DIR/scripts/sync-agents.py" ]; then
  log "Running agent-neutral sync"
  python3 "$ROOT_DIR/scripts/sync-agents.py"
fi

log "\033[0;32m[SUCCESS]\033[0m All done."
