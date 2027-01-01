---
id: multi-agent-bridge
name: Multi-Agent Bridge
description: Seamlessly coordinate between opencode, agy, claude, codex, cursor, and gemini. Shared context, skill sync, unified commands, and cross-agent delegation.
category: integration
tags: [multi-agent, bridge, coordination, sync, delegation, universal]
version: 1.0.0
author: Omni Team
license: MIT
---

# Multi-Agent Bridge

Unified coordination layer across all 6 major AI coding agents. Share context, sync skills, delegate tasks, and run unified commands.

## Features

- **Shared context store**: SQLite/Redis backend for conversation history, decisions, artifacts across agents
- **Skill synchronization**: Install skill once, available in all agents with correct paths
- **Unified commands**: `/omni <command>` works identically in opencode, agy, claude, codex, cursor, gemini
- **Cross-agent delegation**: Spawn subagent in different agent type (e.g., claude for planning, codex for impl)
- **Session handoff**: Transfer active session with full context to another agent
- **Config normalization**: Single `.omni/config.json` generates agent-specific configs
- **MCP server sharing**: Start MCP server once, connect all agents
- **Model routing**: Route requests to best model per agent (Opus for planning, Flash for coding)
- **Event bus**: Pub/sub for hooks, notifications, workflow triggers across agents

## Installation

```bash
omni-agent skill install multi-agent-bridge
omni-agent multi-agent-bridge init  # Detects installed agents, creates unified config
```

## Commands

| Command | Description |
|---------|-------------|
| `multi-agent-bridge status` | Show all agents, versions, sync state |
| `multi-agent-bridge sync-skills` | Sync skills across all agents |
| `multi-agent-bridge sync-config` | Push unified config to all agents |
| `multi-agent-bridge delegate <agent> <task>` | Delegate task to specific agent |
| `multi-agent-bridge handoff <agent>` | Transfer session to another agent |
| `multi-agent-bridge mcp start` | Start shared MCP servers |
| `multi-agent-bridge mcp list` | List shared MCP servers |
| `multi-agent-bridge model-route` | Configure model routing rules |
| `multi-agent-bridge events` | Show event bus activity |

## Unified Config (`.omni/config.json`)

```json
{
  "agents": {
    "opencode": { "enabled": true, "configPath": "~/.config/opencode" },
    "agy": { "enabled": true, "configPath": "~/.gemini" },
    "claude": { "enabled": true, "configPath": "~/.claude" },
    "codex": { "enabled": true, "configPath": "~/.codex" },
    "cursor": { "enabled": true, "configPath": "~/.cursor" },
    "gemini": { "enabled": true, "configPath": "~/.gemini-cli" }
  },
  "shared": {
    "skillsDir": ".omni/shared-skills",
    "contextDb": ".omni/context.sqlite",
    "mcpServers": ["playwright", "github", "filesystem"],
    "modelRouting": {
      "planning": "opus",
      "coding": "flash",
      "review": "sonnet",
      "quick": "flash-lite"
    }
  },
  "delegation": {
    "defaultPlanner": "claude",
    "defaultCoder": "codex",
    "defaultReviewer": "opencode"
  }
}
```

## Competitor Parity

- **Universal Agentic Setup**: 26 agents config → we support 6 deeply with shared state
- **Plexus**: Desktop multi-agent sync → we add CLI + delegation + event bus
- **Refract**: Cross-tool commands → we unify context, skills, MCP, models
- **AI Agent Skills**: 12+ agent support → we focus on 6 with deeper integration