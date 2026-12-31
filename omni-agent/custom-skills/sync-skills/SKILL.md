---
name: sync-skills
description: "Update all Omni skills (custom + upstream) to their latest versions, idempotently, like ai-agent-skills' bulk-update flow."
---
# `sync-skills`

Bulk-update every installed Omni skill to its latest version — custom skills re-installed from `custom-skills/`, upstream skills re-cloned from their manifest repos. Idempotent: safe to run repeatedly, no-op when nothing changed.

## Why it exists
Competitors like ai-agent-skills ship a "refresh all skills" command. Omni needed the same so vibecoders never run stale skill copies. One command keeps the whole stack current.

## When to trigger
- Before starting a session, to ensure latest skill behavior
- After hearing a skill was updated upstream
- As part of CI or a deploy checklist

## How to run
```
./scripts/sync-skills.sh
```
It pulls latest for all upstream skill repos and re-runs install for custom skills. Uses `git pull --ff-only` where possible and skips clean working trees.

## What it touches
- `skills-manifest.json` (read-only source of truth for upstream repos)
- `custom-skills/*` (re-synced from local definitions)
- Agent configs (via `scripts/sync-agents.py` if present)

## Connected nodes
[[install.sh]] | [[sync-agents]] | [[skills-manifest.json]] | [[top80 pack]]

Run weekly or on CI. Never destructive — it only adds or refreshes skill files.
