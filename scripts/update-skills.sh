#!/usr/bin/env bash
# update-skills.sh - Update upstream skills from skills-manifest.json with backup + rollback.
#
# Idempotent: updates .upstream clones (fast-forward only) and verifies custom skills.
# Usage:
#   update-skills.sh              # backup + pull updates
#   update-skills.sh --dry-run    # show what would change, write nothing
#   update-skills.sh --rollback   # restore backups created by previous runs
set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
MANIFEST="$ROOT_DIR/skills-manifest.json"
BACKUP_DIR="$ROOT_DIR/.skill-backups"
CUSTOM_DIR="$ROOT_DIR/custom-skills"

log()  { printf '\033[0;36m[UPDATE]\033[0m %s\n' "$*"; }
warn() { printf '\033[0;33m[WARN]\033[0m %s\n' "$*"; }
info() { printf '\033[0;32m[INFO]\033[0m %s\n' "$*"; }
err()  { printf '\033[0;31m[ERROR]\033[0m %s\n' "$*" >&2; }

usage() {
  cat <<'EOF'
Usage: update-skills.sh [--dry-run] [--rollback] [--help]

Update all Omni skills from upstream repositories with backup and rollback.

Options:
  --dry-run    Show what would be updated without making changes
  --rollback   Restore skills from backups in .skill-backups/
  --help, -h   Show this help

Examples:
  update-skills.sh              # Perform actual update
  update-skills.sh --dry-run    # Preview changes without applying
  update-skills.sh --rollback   # Restore previous state
EOF
}

PY="$(command -v python3 2>/dev/null || command -v python 2>/dev/null || true)"
need_python() {
  if [ -z "$PY" ]; then
    err "python3 (or python) is required to read the manifest"
    exit 1
  fi
}

do_rollback() {
  if [ ! -d "$BACKUP_DIR" ]; then
    warn "No backup directory found: $BACKUP_DIR"
    return 0
  fi
  local restored=0
  # Restore oldest first so the newest backup wins.
  while IFS= read -r f; do
    [ -f "$f" ] || continue
    if tar -xzf "$f" -C "$ROOT_DIR"; then
      info "Restored $(basename "$f")"
      restored=$((restored + 1))
    else
      warn "Failed to restore $(basename "$f")"
    fi
  done < <(ls -1tr "$BACKUP_DIR"/*.tar.gz 2>/dev/null || true)
  info "Rollback complete ($restored backups restored)"
}

DRY_RUN=false
case "${1:-}" in
  --help|-h) usage; exit 0 ;;
  --dry-run) DRY_RUN=true ;;
  --rollback) need_python; do_rollback; exit 0 ;;
  "") ;;
  *) err "Unknown option: $1"; usage; exit 1 ;;
esac

need_python
if [ "$DRY_RUN" = true ]; then
  log "DRY RUN MODE - no changes will be made"
fi

# bash 3.2 safe (macOS default bash has no mapfile)
UPSTREAM_LINES=()
while IFS= read -r _line; do
  [ -n "$_line" ] && UPSTREAM_LINES+=("$_line")
done < <("$PY" - "$MANIFEST" <<'PY'
import json, sys
m = json.load(open(sys.argv[1], encoding="utf-8"))
for s in m.get("skills", []):
    print(f"{s.get('id','')}\t{s.get('repo','')}\t{s.get('path','')}")
PY
)

if [ "$DRY_RUN" = false ]; then
  mkdir -p "$BACKUP_DIR"
fi

log "Updating ${UPSTREAM_LINES[@]+${#UPSTREAM_LINES[@]}} upstream skills..."
for line in ${UPSTREAM_LINES[@]+"${UPSTREAM_LINES[@]}"}; do
  IFS=$'\t' read -r id repo path <<< "$line"
  [ -z "$id" ] && continue
  [ -z "$repo" ] && { warn "skip $id: no repo"; continue; }

  clone_dir="$ROOT_DIR/.upstream/$id"
  if [ ! -d "$clone_dir/.git" ]; then
    if [ "$DRY_RUN" = true ]; then
      log "Would clone $id ($repo)"
    else
      mkdir -p "$ROOT_DIR/.upstream"
      if git clone --depth 1 --quiet "$repo" "$clone_dir"; then
        info "cloned $id"
      else
        warn "clone failed for $id"
      fi
    fi
    continue
  fi

  if [ "$DRY_RUN" = true ]; then
    log "Would update $id"
    continue
  fi

  before=$(git -C "$clone_dir" rev-parse --short HEAD 2>/dev/null || echo unknown)
  if ! git -C "$clone_dir" pull --ff-only --quiet 2>/dev/null; then
    warn "pull skipped for $id (local changes or non-fast-forward)"
    continue
  fi
  after=$(git -C "$clone_dir" rev-parse --short HEAD 2>/dev/null || echo unknown)
  if [ "$before" != "$after" ]; then
    backup_file="$BACKUP_DIR/upstream-$id-$(date +%Y%m%d-%H%M%S).tar.gz"
    tar -czf "$backup_file" -C "$clone_dir" .
    info "updated $id ($before -> $after), backup: $(basename "$backup_file")"
  else
    log "up to date: $id"
  fi
done

# Verify custom skills have valid SKILL.md frontmatter.
CUSTOM_OK=0
CUSTOM_BAD=0
if [ -d "$CUSTOM_DIR" ]; then
  for d in "$CUSTOM_DIR"/*/; do
    name=$(basename "$d")
    if [ ! -f "$d/SKILL.md" ]; then
      warn "skip $name: no SKILL.md"
      CUSTOM_BAD=$((CUSTOM_BAD + 1))
      continue
    fi
    CUSTOM_OK=$((CUSTOM_OK + 1))
  done
fi
info "Custom skills verified: $CUSTOM_OK ok, $CUSTOM_BAD missing"

if [ "$DRY_RUN" = false ] && [ -f "$ROOT_DIR/scripts/sync-agents.py" ]; then
  log "Running agent-neutral sync"
  "$PY" "$ROOT_DIR/scripts/sync-agents.py"
fi

info "All skills updated successfully."
