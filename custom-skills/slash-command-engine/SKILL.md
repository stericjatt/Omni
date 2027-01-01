---
id: slash-command-engine
name: Slash Command Engine
description: Universal slash command framework for all agents. Define, discover, and execute `/commands` with aliases, args, completions, and cross-agent portability.
category: productivity
tags: [slash-commands, cli, shortcuts, productivity, cross-agent]
version: 1.0.0
author: Omni Team
license: MIT
---

# Slash Command Engine

A universal `/command` framework that works across all 6 supported agents. Define commands once, use everywhere with tab completion, args, and aliases.

## Features

- **Cross-agent commands**: Define once in `.omni/commands/`, works in opencode, agy, claude, codex, cursor, gemini
- **Tab completion**: Native shell completion for command names, args, and flags
- **Aliases & shortcuts**: Short aliases (`/gc` → `/git-commit`), grouped namespaces (`/skill:*`)
- **Argument parsing**: Positional args, flags, choices, validators, defaults
- **Command packs**: Shareable command collections (git, docker, k8s, deploy, test)
- **Dynamic commands**: Commands that generate subcommands at runtime (e.g., `/deploy <env>`)
- **Hook integration**: Pre/post command hooks for logging, analytics, guardrails
- **Built-in commands**: `/align`, `/audit`, `/roadmap`, `/setup-project`, `/do`, `/ship`, `/review`, `/sync`

## Installation

```bash
omni-agent skill install slash-command-engine
omni-agent slash-command-engine init  # Creates .omni/commands/ with defaults
```

## Commands

| Command | Description |
|---------|-------------|
| `slash-command-engine init` | Initialize command directory with built-ins |
| `slash-command-engine add <name>` | Create new command interactively |
| `slash-command-engine list` | List all available commands |
| `slash-command-engine edit <name>` | Edit command definition |
| `slash-command-engine remove <name>` | Remove command |
| `slash-command-engine pack install <pack>` | Install command pack (git, docker, etc.) |
| `slash-command-engine pack list` | List available packs |
| `slash-command-engine completion` | Generate shell completion script |
| `slash-command-engine doctor` | Validate all commands |

## Built-in Commands (Refract-style)

| Command | Alias | Description |
|---------|-------|-------------|
| `/align` | `/a` | Interactive planning interview (grill-me style) |
| `/audit` | `/au` | Codebase audit: complexity, deps, security, perf |
| `/roadmap` | `/r` | Generate feature roadmap from issues/PRs |
| `/setup-project` | `/sp` | Scaffold new project with best practices |
| `/do` | `/d` | Execute multi-step plan with verification gates |
| `/ship` | `/sh` | Release workflow: changelog, tag, publish |
| `/review` | `/rv` | Request code review with context |
| `/sync` | `/sy` | Sync skills, agents, configs across machines |

## Command Definition Format

```yaml
# .omni/commands/ship.yaml
name: ship
alias: sh
description: Release workflow: changelog, tag, publish
args:
  - name: version
    type: choice
    choices: [patch, minor, major, "custom"]
    default: patch
  - name: dry-run
    type: boolean
    default: true
hooks:
  pre: "git status --porcelain"
  post: "git push --follow-tags"
run: |
  npm version ${{version}} --no-git-tag-version
  git add package.json
  git commit -m "chore: release v${{version}}"
  git tag v${{version}}
```

## Competitor Parity

- **Refract**: 184 cross-tool commands, agents, role packs → matched + portable defs
- **AI Agent Skills**: CLI bookcase TUI → we add tab completion + shell integration
- **Universal Agentic Setup**: Skill router commands → we generalize to any command
- **Plexus**: Desktop command palette → we add TUI selector (`/cmd`)