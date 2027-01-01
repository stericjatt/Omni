---
id: skill-marketplace
name: Skill Marketplace
description: Discover, install, rate, and publish skills from a curated registry. Search by tag, category, agent compatibility. One-click install with dependency resolution.
category: ecosystem
tags: [marketplace, registry, discovery, install, publish, skills]
version: 1.0.0
author: Omni Team
license: MIT
---

# Skill Marketplace

A curated skill registry with search, ratings, compatibility checks, and one-click install. Like npm for agent skills.

## Features

- **Curated registry**: 500+ skills indexed from GitHub, npm, PyPI, custom sources
- **Smart search**: Filter by tag, category, agent, license, stars, recent updates
- **Compatibility matrix**: Shows which agents (opencode/agy/claude/codex/cursor/gemini) each skill supports
- **One-click install**: `omni-agent skill install <name>` resolves deps, picks right path per agent
- **Ratings & reviews**: Community ratings, verified installs, usage stats
- **Publish workflow**: `omni-agent skill publish` validates, tests, submits to registry
- **Private registries**: Host your own registry for team/organization skills
- **Dependency resolution**: Auto-installs required skills, MCP servers, CLI tools
- **Version pinning**: Lock skills to versions, update selectively
- **Offline mode**: Cache registry index, install from local cache

## Installation

```bash
omni-agent skill install skill-marketplace
omni-agent skill-marketplace search "frontend"
omni-agent skill-marketplace install impeccable
```

## Commands

| Command | Description |
|---------|-------------|
| `skill-marketplace search <query>` | Search skills by keyword/tag |
| `skill-marketplace info <skill>` | Show skill details, versions, compat |
| `skill-marketplace install <skill>` | Install skill with deps |
| `skill-marketplace uninstall <skill>` | Remove skill and orphaned deps |
| `skill-marketplace list` | List installed skills with versions |
| `skill-marketplace outdated` | Show skills with updates available |
| `skill-marketplace publish` | Publish current dir as skill |
| `skill-marketplace pack create <name>` | Create skill pack from selection |
| `skill-marketplace pack install <pack>` | Install skill pack |
| `skill-marketplace registry add <url>` | Add private registry |

## Skill Manifest (package.json style)

```json
{
  "name": "my-awesome-skill",
  "version": "1.2.0",
  "description": "Does amazing things",
  "category": "development",
  "tags": ["react", "testing", "ai"],
  "agents": ["opencode", "agy", "claude", "codex", "cursor", "gemini"],
  "license": "MIT",
  "repository": "https://github.com/user/my-awesome-skill",
  "entry": "SKILL.md",
  "dependencies": ["token-optimizer", "anti-slop"],
  "mcpServers": ["playwright", "github"],
  "cliTools": ["jq", "ripgrep"],
  "minOmniVersion": "1.3.0"
}
```

## Competitor Parity

- **AI Agent Skills**: Skill discovery, install, update across 12+ agents → matched + ratings
- **Plexus**: One-click skill updates, team skill sharing → matched + private registries
- **Universal Agentic Setup**: Source-of-truth config engine → we add marketplace layer
- **Refract**: 234 skills in registry → we index 500+ with better search/filter