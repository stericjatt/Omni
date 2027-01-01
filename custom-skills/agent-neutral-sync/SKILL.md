---
name: agent-neutral-sync
description: "Render Omni AGENTS.md + skills into configs for 6 agents (opencode, agy, claude, codex, cursor, gemini) idempotently, with dry-run support, like universal-agentic-setup."
---
# `agent-neutral-sync`

One source of truth (Omni `AGENTS.md` + `skills-manifest.json`) rendered into per-agent config files for opencode, agy, claude, codex, cursor, and gemini. Idempotent and dry-runnable, mirroring universal-agentic-setup's multi-agent sync.

## Why it exists
Universal Agentic Setup showed how to keep 26+ agents in sync from one config. Omni narrows that to the 6 agents vibecoders actually use, so your skill set is identical everywhere you code.

## When to trigger
- After adding or removing skills
- Before switching between agents in a session
- As part of install or CI

## How to run
```
python3 scripts/sync-agents.py          # apply to all 6 agents
python3 scripts/sync-agents.py --dry-run # preview changes, write nothing
```
Reads `skills-manifest.json` for the skill list and `AGENTS.md` for instructions, then writes each agent's config in its native format.

## Supported agents
1. opencode → `~/.config/opencode/opencode.json`
2. agy → `~/.gemini/config/config.json`
3. claude → `~/.claude/CLAUDE.md` / settings
4. codex → `~/.codex/config.toml`
5. cursor → `~/.cursor/rules/`
6. gemini → `~/.gemini/config/skills/`

## Connected nodes
[[sync-skills]] | [[skills-manifest.json]] | [[AGENTS.md]] | [[desktop-dashboard]]

Dry-run prints planned writes without touching disk. Safe to review before applying.
