---
name: desktop-dashboard
description: "A Plexus-style local dashboard: a stdlib HTTP server showing installed packs, skill count, agent targets, and a Sync Now button that triggers sync-skills.sh."
---
# `desktop-dashboard`

Run a local, Flask-free dashboard (`scripts/dashboard.py`) on `localhost:8765` that lists installed packs, total skill count, agent sync targets, and exposes a "Sync Now" button that triggers `scripts/sync-skills.sh`.

## Why it exists
Plexus popularized a local desktop control panel for agent setups. Omni's dashboard gives vibecoders a single glance at skill health without touching the terminal — and one click to sync everything.

## When to trigger
- You want a visual overview of what Omni has installed
- You need to confirm agent targets before a session
- You want to trigger a sync without opening a terminal

## How to run
```
python3 scripts/dashboard.py
# open http://localhost:8765
```
Click "Sync Now" to run `scripts/sync-skills.sh` in the background; output streams to the server log.

## What it shows
- Active pack (default: top80) and skill count (~100 target)
- Per-pack skill lists
- Agent targets: opencode, agy, claude, codex, cursor, gemini
- Last sync timestamp
- Sync Now button → `scripts/sync-skills.sh`

## Connected nodes
[[sync-skills]] | [[agent-neutral-sync]] | [[install.sh]] | [[top80 pack]]

Zero external dependencies — Python stdlib only. Bind to 127.0.0.1 by default (local-only).
