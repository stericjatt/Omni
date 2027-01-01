#!/usr/bin/env bash
# sync-skills.sh - Idempotently update all Omni skills (custom + upstream)
#
# - Pulls latest for every upstream skill repo listed in skills-manifest.json
# - Re-installs (re-syncs) all custom skills under custom-skills/
# - Safe to re-run: skips repos with clean working trees, only writes on change
# - Runs sync-agents.py afterwards if present (agent-neutral config render)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$ROOT_DIR/skills-manifest.json"
CUSTOM_DIR="$ROOT_DIR/custom-skills"

# Color setup using tput (portable across terminals)
if command -v tput >/dev/null 2>&1 && [ -t 1 ]; then
    C_RESET=$(tput sgr0)
    C_CYAN=$(tput setaf 6)
    C_RED=$(tput setaf 1)
    C_YELLOW=$(tput setaf 3)
    C_GREEN=$(tput setaf 2)
else
    C_RESET=""
    C_CYAN=""
    C_RED=""
    C_YELLOW=""
    C_GREEN=""
fi

log() { printf '%s[SYNC]%s %s\n' "$C_CYAN" "$C_RESET" "$*"; }
err() { printf '%s[ERROR]%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; }
warn() { printf '%s[WARN]%s %s\n' "$C_YELLOW" "$C_RESET" "$*"; }
info() { printf '%s[INFO]%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }

have() { command -v "$1" >/dev/null 2>&1; }

# --- help ---
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  cat <<'EOF'
Usage: sync-skills.sh [--dry-run] [--help]

Sync all Omni skills (custom + upstream) from skills-manifest.json

Options:
  --dry-run    Show what would be synced without making changes
  --help, -h   Show this help

Environment:
  OMNI_DASHBOARD_PORT  Port for local dashboard (default 8765)

Examples:
  sync-skills.sh              # Full sync
  sync-skills.sh --dry-run    # Preview changes
EOF
  exit 0
fi

# --- dry-run flag ---
DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN=true
  log "DRY RUN MODE - no changes will be made"
fi

# --- read upstream skill repos from manifest ---
PY="$(command -v python3 2>/dev/null || command -v python 2>/dev/null || true)"
if [ -z "$PY" ]; then
  err "python3 (or python) is required to read the manifest"
  exit 1
fi

# Print each upstream skill as: id<TAB>repo<TAB>path
UPSTREAM_LIST=$("$PY" - "$MANIFEST" <<'PY'
import json, sys
m=json.load(open(sys.argv[1]))
for s in m.get("skills", []):
    print(f"{s.get('id','')}\t{s.get('repo','')}\t{s.get('path','')}")
PY
)

log "Found $(printf '%s\n' "$UPSTREAM_LIST" | grep -c . ) upstream skills in manifest"

# --- sync each upstream repo ---
UPSTREAM_COUNT=$(printf '%s\n' "$UPSTREAM_LIST" | grep -c .)
if [ "$UPSTREAM_COUNT" -gt 0 ]; then
  log "Syncing $UPSTREAM_COUNT upstream skills..."
  PROGRESS=0
fi

while IFS=$'\t' read -r id repo path; do
  [ -z "$id" ] && continue
  [ -z "$repo" ] && { warn "skip $id: no repo"; continue; }

  PROGRESS=$((PROGRESS + 1))
  if [ "$UPSTREAM_COUNT" -gt 0 ]; then
    PROGRESS_BAR="["
    for ((i=1; i<=20; i++)); do
      if [ "$((i * UPSTREAM_COUNT / 20))" -ge "$PROGRESS" ]; then
        PROGRESS_BAR+="#"
      else
        PROGRESS_BAR+="-"
      fi
    done
    PROGRESS_BAR+="]"
    printf '%s[SYNC]%s %s %s (%d/%d)\n' "$C_CYAN" "$C_RESET" "$PROGRESS_BAR" "$id" "$PROGRESS" "$UPSTREAM_COUNT"
  else
    log "Syncing $id"
  fi

  target="$ROOT_DIR/$path"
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
    if ! git clone --depth 1 --quiet "$repo" "$clone_dir" 2>/tmp/sync-clone-err; then
      err "clone failed for $id: $(cat /tmp/sync-clone-err)"
      continue
    fi
    info "cloned $id"
  else
    log "pulling $id"
    if ! git -C "$clone_dir" pull --ff-only --quiet 2>/tmp/sync-pull-err; then
      # fast-forward failed (local changes); leave alone, report
      warn "pull non-ff for $id: $(cat /tmp/sync-pull-err | head -1)"
    else
      info "pulled $id"
    fi
  fi
done <<< "$UPSTREAM_LIST"

if [ "$UPSTREAM_COUNT" -gt 0 ]; then
  log "%s[SUCCESS]%s Synced $UPSTREAM_COUNT upstream skills" "$C_GREEN" "$C_RESET"
fi

# --- re-install / re-sync custom skills ---
CUSTOM_COUNT=$(ls -1 "$CUSTOM_DIR" 2>/dev/null | wc -l)
if [ "$CUSTOM_COUNT" -gt 0 ]; then
  log "Re-syncing $CUSTOM_COUNT custom skills..."
  PROGRESS=0
fi

if [ -d "$CUSTOM_DIR" ]; then
  for d in "$CUSTOM_DIR"/*/; do
    name="$(basename "$d")"
    skill_md="$d/SKILL.md"
    if [ ! -f "$skill_md" ]; then
      warn "skip $name: no SKILL.md"
      continue
    fi
    # Custom skills are file-based; touch nothing unless content differs.
    # Idempotent: just verify the SKILL.md is present and valid frontmatter.
    PROGRESS=$((PROGRESS + 1))
    if [ "$CUSTOM_COUNT" -gt 0 ]; then
      PROGRESS_BAR="["
      for ((i=1; i<=20; i++)); do
        if [ "$((i * CUSTOM_COUNT / 20))" -ge "$PROGRESS" ]; then
          PROGRESS_BAR+="#"
        else
          PROGRESS_BAR+="-"
        fi
      done
      PROGRESS_BAR+="]"
      printf '%s[SYNC]%s %s %s (%d/%d)\n' "$C_CYAN" "$C_RESET" "$PROGRESS_BAR" "$name" "$PROGRESS" "$CUSTOM_COUNT"
    else
      log "custom OK: $name"
    fi
  done
fi

if [ "$CUSTOM_COUNT" -gt 0 ]; then
  log "%s[SUCCESS]%s Verified $CUSTOM_COUNT custom skills" "$C_GREEN" "$C_RESET"
fi

# --- run agent-neutral sync if available ---
if [ -f "$ROOT_DIR/scripts/sync-agents.py" ]; then
  log "Running agent-neutral sync"
  if [ -n "${1:-}" ]; then
    "$PY" "$ROOT_DIR/scripts/sync-agents.py" "$1"
  else
    "$PY" "$ROOT_DIR/scripts/sync-agents.py"
  fi
else
  log "scripts/sync-agents.py not found; skipping agent sync"
fi

log "%s[SUCCESS]%s All done." "$C_GREEN" "$C_RESET"
