---
name: changelog-gen
description: "Generate a human-readable changelog from git commits, grouped by feature/fix/breakaing, written for vibecoders who want to ship updates people can read."
---
# `changelog-gen`

Turn git history into a human-readable changelog. Group commits by feature / fix / breaking, written in plain language so users know what changed and why it matters.

## Why it exists
Vibe-coded apps ship frequently — but nobody knows what's new. A changelog turns silent deploys into visible progress.

## When to trigger
- Before a release or deploy
- You want to tell users what's new since last version
- Your git log is a mess and you need a summary

## Format
```markdown
## v1.2.0
### Added
- Dark mode toggle (#42)
- Drag-and-drop reordering (#51)
### Fixed
- Crash on empty search (#47)
### Breaking
- Renamed `/api/links` → `/api/bookmarks`
```

## Connected nodes
[[changelog-gen]] | [[ship-fast]] | [[deploy-checklist]] | [[git]]

Ship often, tell people what changed.
