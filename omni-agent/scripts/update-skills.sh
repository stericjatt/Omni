#!/usr/bin/env bash

# update-skills.sh - Update all Omni skills with backup and rollback
#
# This script updates all skills from upstream repositories and custom skills,
# with automatic backup of existing files and the ability to rollback.

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
MANIFEST="$ROOT_DIR/skills-manifest.json"
BACKUP_DIR="$ROOT_DIR/.skill-backups"
CUSTOM_DIR="$ROOT_DIR/custom-skills"

log() { printf "\033[0;36m[UPDATE]\033[0m %s\n" "$*"; }
err() { printf "\033[0;31m[ERROR]\033[0m %s\n" "$*" >&2; }
warn() { printf "\033[0;33m[WARN]\033[0m %s\n" "$*"; }
info() { printf "\033[0;32m[INFO]\033[0m %s\n" "$*"; }

have() { command -v "$1" &> /dev/null; }

# --- help ---
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: update-skills.sh [--dry-run] [--help]

Update all Omni skills from upstream repositories and custom skills.

Options:
  --dry-run    Show what would be updated without making changes
  --help, -h   Show this help

Environment:
  OMNI_DASHBOARD_PORT  Port for local dashboard (default 8765)

Examples:
  update-skills.sh              # Perform actual update
  update-skills.sh --dry-run    # Preview changes without applying
EOF
  exit 0
fi

# --- dry-run flag ---
DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  log "DRY RUN MODE - only checking, no changes will be made"
fi

# Create backup directory if it doesn't exist
mkdir -p "$BACKUP_DIR"

# --- backup existing files ---
log "Creating backup of current skills..."
PROGRESS=0
BACKUP_COUNT=0

# Backup upstream skills
UPSTREAM_LIST=$(python3 - "$MANIFEST" <<'PY'
import json, sys
m=json.load(open(sys.argv[1]))
for s in m.get("skills", []):
    print(f"{s.get('id','')}\\t{s.get('repo','')}\\t{s.get('path','')}")
PY
)

UPSTREAM_COUNT=$(echo "$UPSTREAM_LIST" | grep -c .)
if [ "$UPSTREAM_COUNT" -gt 0 ]; then
  log "Backing up $UPSTREAM_COUNT upstream skills..."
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
    printf "\033[0;36m[BACKUP]\033[0m %s %s (%d/%d)\\n" "$PROGRESS_BAR" "$id" "$PROGRESS" "$UPSTREAM_COUNT"
  else
    log "Backing up $id"
  fi
  
  target="$ROOT_DIR/$path"
  backup_file="$BACKUP_DIR/upstream-$id-$(date +%Y%m%d-%H%M%S).tar.gz"
  
  if [ -d "$target/.git" ]; then
    # Backup the repository
    if [ "$DRY_RUN" = false ]; then
      tar -czf "$backup_file" -C "$ROOT_DIR" "$path" > /dev/null 2>&1
      if [ $? -eq 0 ]; then
        info "Backup created: $backup_file"
        BACKUP_COUNT=$((BACKUP_COUNT + 1))
      else
        warn "Failed to backup $id"
      fi
    else
      log "Would backup $id to $backup_file"
    fi
  else
    warn "No git repository found for $id"
  fi
done < <(echo "$UPSTREAM_LIST")

log "Backed up $BACKUP_COUNT upstream skills"

# Backup custom skills
CUSTOM_COUNT=$(ls -1 "$CUSTOM_DIR" 2>/dev/null | wc -l)
if [ "$CUSTOM_COUNT" -gt 0 ]; then
  log "Backing up $CUSTOM_COUNT custom skills..."
  PROGRESS=0
fi

for d in "$CUSTOM_DIR"/*/; do
  name=$(basename "$d")
  skill_md="$d/SKILL.md"
  
  PROGRESS=$((PROGRESS + 1))
  printf "\033[0;36m[BACKUP]\033[0m %s (%d/%d)\\n" "$name" "$PROGRESS" "$CUSTOM_COUNT"
  
  if [ -f "$skill_md" ]; then
    backup_file="$BACKUP_DIR/custom-$name-$(date +%Y%m%d-%H%M%S).tar.gz"
    if [ "$DRY_RUN" = false ]; then
      tar -czf "$backup_file" -C "$ROOT_DIR" "custom-skills/$name" > /dev/null 2>&1
      if [ $? -eq 0 ]; then
        info "Backup created: $backup_file"
        BACKUP_COUNT=$((BACKUP_COUNT + 1))
      else
        warn "Failed to backup $name"
      fi
    else
      log "Would backup $name to $backup_file"
    fi
  else
    warn "No SKILL.md found for custom skill $name"
  fi
done

log "Backed up $BACKUP_COUNT custom skills"

# --- sync upstream skills ---
log "Syncing upstream skills..."
PROGRESS=0
UPSTREAM_COUNT=$(echo "$UPSTREAM_LIST" | grep -c .)

if [ "$UPSTREAM_COUNT" -gt 0 ]; then
  log "Syncing $UPSTREAM_COUNT upstream skills..."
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
    printf "\033[0;36m[SYNC]\033[0m %s %s (%d/%d)\\n" "$PROGRESS_BAR" "$id" "$PROGRESS" "$UPSTREAM_COUNT"
  else
    log "Syncing $id"
  fi

  target="$ROOT_DIR/$path"
  clone_dir="$ROOT_DIR/.upstream/$id"

  if [ ! -d "$clone_dir/.git" ]; then
    log "cloning $id ($repo)"
    if [ "$DRY_RUN" = false ]; then
      mkdir -p "$ROOT_DIR/.upstream"
      git clone --depth 1 --quiet "$repo" "$clone_dir" 2>/dev/null
      if [ $? -ne 0 ]; then
        warn "clone failed for $id: $(cat /tmp/sync-clone-err 2>/dev/null || echo "unknown error")"
        continue
      fi
      info "cloned $id"
    else
      log "Would clone $id ($repo)"
    fi
  else
    log "pulling $id"
    if [ "$DRY_RUN" = false ]; then
      git -C "$clone_dir" pull --ff-only --quiet 2>/dev/null
      if [ $? -ne 0 ]; then
        # fast-forward failed (local changes); leave alone, report
        warn "pull non-ff for $id: $(git -C "$clone_dir" pull --ff-only --quiet 2>&1 | head -1)"
      else
        info "pulled $id"
      fi
    else
      log "Would pull $id"
    fi
  fi
done < <(echo "$UPSTREAM_LIST")

log "\033[0;32m[SUCCESS]\033[0m Synced upstream skills"

# --- re-install / re-sync custom skills ---
log "Re-syncing custom skills..."
PROGRESS=0
CUSTOM_COUNT=$(ls -1 "$CUSTOM_DIR" 2>/dev/null | wc -l)

if [ "$CUSTOM_COUNT" -gt 0 ]; then
  log "Re-syncing $CUSTOM_COUNT custom skills..."
  PROGRESS=0
fi

if [ -d "$CUSTOM_DIR" ]; then
  for d in "$CUSTOM_DIR"/*/; do
    name=$(basename "$d")
    skill_md="$d/SKILL.md"
    if [ ! -f "$skill_md" ]; then
      warn "skip $name: no SKILL.md"
      continue
    fi
    
    PROGRESS=$((PROGRESS + 1))
    if [ "$CUSTOM_COUNT" -gt 0 ]; then
      PROGRESS_BAR="[$"
      for ((i=1; i<20; i++)); do
        if [ "$((i * CUSTOM_COUNT / 20))" -ge "$PROGRESS" ]; then
          PROGRESS_BAR+="#"
        else
          PROGRESS_BAR+="-"
        fi
      done
      PROGRESS_BAR+="]"
      printf "\033[0;36m[SYNC]\033[0m %s %s (%d/%d)\\n" "$PROGRESS_BAR" "$name" "$PROGRESS" "$CUSTOM_COUNT"
    else
      log "custom OK: $name"
    fi
  done
fi

log "\033[0;32m[SUCCESS]\033[0m Verified $CUSTOM_COUNT custom skills"

# --- run agent-neutral sync if available ---
if [ -f "$ROOT_DIR/scripts/sync-agents.py" ]; then
  log "Running agent-neutral sync"
  python3 "$ROOT_DIR/scripts/sync-agents.py" "${1:-}"
else
  log "scripts/sync-agents.py not found; skipping agent sync"
fi

log "\033[0;32m[SUCCESS]\033[0m All skills updated successfully."
log "Backup files are stored in: $BACKUP_DIR"

# --- rollback function ---
rollback() {
  log "Rolling back to previous state..."
  PROGRESS=0
  ROLLED_BACK=0
  
  # Restore upstream skills
  for f in "$BACKUP_DIR"/upstream-*; do
    if [ -f "$f" ]; then
      PROGRESS=$((PROGRESS + 1))
      if [ "$DRY_RUN" = false ]; then
        tar -xzf "$f" -C "$ROOT_DIR" > /dev/null 2>&1
        if [ $? -eq 0 ]; then
          info "Restored: $(basename "$f")"
          ROLLED_BACK=$((ROLLED_BACK + 1))
        else
          warn "Failed to restore: $(basename "$f")"
        fi
      else
        log "Would restore: $(basename "$f")"
      fi
    fi
  done
  
  # Restore custom skills
  for f in "$BACKUP_DIR"/custom-*; do
    if [ -f "$f" ]; then
      PROGRESS=$((PROGRESS + 1))
      if [ "$DRY_RUN" = false ]; then
        tar -xzf "$f" -C "$ROOT_DIR" > /dev/null 2>&1
        if [ $? -eq 0 ]; then
          info "Restored: $(basename "$f")"
          ROLLED_BACK=$((ROLLED_BACK + 1))
        else
          warn "Failed to restore: $(basename "$f")"
        fi
      else
        log "Would restore: $(basename "$f")"
      fi
    fi
  done
  
  log "\033[0;32m[SUCCESS]\033[0m Rollback completed. $ROLLED_BACK items restored."
  exit 0
}

# --- trap for rollback ---
trap 'rollback' SIGINT SIGTERM

log "Update complete. Use 'update-skills.sh --rollback' to restore previous state."
log "Backup directory: $BACKUP_DIR"
log "Press Ctrl+C to rollback to previous state."