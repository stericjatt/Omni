---
id: team-config-sync
name: Team Config Sync
description: Sync and share agent configurations across team members via Git. Supports team/personal overlays, conflict resolution, and encrypted secrets.
category: collaboration
tags: [team, sync, git, configuration, collaboration]
version: 1.0.0
author: Omni Team
license: MIT
---

# Team Config Sync

Sync agent configurations (skills, rules, MCP servers, models) across team members using a shared Git repository with team/personal overlay support.

## Features

- **Team repository**: Central Git repo for shared configurations
- **Personal overlays**: Each member keeps personal customizations that don't affect team config
- **Conflict resolution**: Three-way merge with visual diff for configuration conflicts
- **Encrypted secrets**: Store API keys, tokens securely using age/sops encryption
- **Auto-sync**: Background sync on config changes with optional push/pull hooks
- **Agent support**: Works with all 6 agents (opencode, agy, claude, codex, cursor, gemini)

## Installation

```bash
# Add to your agent config
omni-agent team-config-sync init --repo https://github.com/your-org/agent-configs.git
omni-agent team-config-sync pull
```

## Commands

| Command | Description |
|---------|-------------|
| `team-config-sync init` | Initialize team config repo |
| `team-config-sync pull` | Pull latest team config |
| `team-config-sync push` | Push personal overlay changes |
| `team-config-sync status` | Show sync status |
| `team-config-sync diff` | Show differences between local and team |
| `team-config-sync resolve` | Interactive conflict resolution |
| `team-config-sync encrypt` | Encrypt secrets for team sharing |
| `team-config-sync decrypt` | Decrypt team secrets locally |

## Configuration

```json
{
  "teamConfigSync": {
    "repo": "https://github.com/your-org/agent-configs.git",
    "branch": "main",
    "overlayDir": ".team-overlay",
    "encryptSecrets": true,
    "autoSync": true,
    "syncInterval": 300
  }
}
```

## Use Cases

- **Onboarding**: New team members get full config in one command
- **Standards enforcement**: Team-wide skill packs, rules, and MCP servers
- **Secrets rotation**: Rotate API keys once, sync to all members
- **CI/CD integration**: Validate team config in PR checks