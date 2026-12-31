---
name: command-packs
description: "Refract-style command/role packs: installable bundles of commands + agent roles (e.g. top80, vibecoder, precision) that switch Omni into a focused mode."
---
# `command-packs`

Installable bundles that switch Omni into a focused mode. Each pack pairs a curated skill list with agent role instructions, like Refract's command/role packs. Activate a pack to constrain Omni to the skills and behaviors that matter for that task.

## Why it exists
Refract showed that curated command/role packs make agents feel purpose-built. Omni's packs do the same: `top80` (default), `vibecoder` (100 skills), `precision`, `swarm-ready`, `learning`, `token-optimized`, `minimal`, `builder`, `creator`.

## When to trigger
- Starting a new project and want a focused skill set
- Switching from coding to auditing (→ `precision`)
- Onboarding a new vibecoder (→ `minimal`)

## How to run
```
# set default pack in skills-manifest.json: "default_pack": "vibecoder"
# or pass --pack vibecoder to install/sync
```
Each pack lists skill IDs; install.sh installs exactly that set. Packs nest — `vibecoder` includes `top80` plus 20 vibecoder skills.

## Packs available
- minimal (9) · builder · creator · all · top80 (default) · token-optimized · precision · swarm-ready · learning · vibecoder (new, ~100)

## Connected nodes
[[skills-manifest.json]] | [[install.sh]] | [[sync-skills]] | [[top80 pack]]

Change packs anytime; re-run install to apply. No session restart required.
