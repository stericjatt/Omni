---
id: skill-dependency-resolver
name: Skill Dependency Resolver
description: Intelligent dependency resolution for skills. Analyzes skill graphs, resolves conflicts, suggests optimal install order, detects circular deps, and generates lockfiles for reproducible setups.
category: ecosystem
tags: [dependencies, resolver, graph, lockfile, conflicts, reproducibility, package-manager]
version: 1.0.0
author: Omni Team
license: MIT
---

# Skill Dependency Resolver

Advanced dependency resolution for agent skills. Builds complete dependency graphs, resolves version conflicts, detects circular dependencies, generates lockfiles for reproducible team setups.

## Features

- **Dependency graph**: Parses all skills, builds DAG of deps (skills, MCP servers, CLI tools, agents)
- **Conflict resolution**: Semver-aware, suggests upgrades/downgrades, flags breaking changes
- **Circular detection**: Finds cycles, suggests refactoring, allows explicit breaks
- **Lockfile generation**: `omni-skills.lock` with exact versions, hashes, install order
- **Reproducible installs**: `omni-agent skill install --locked` uses lockfile exactly
- **Optimal install order**: Topological sort with parallel groups for fastest install
- **Transitive analysis**: Shows full dep tree, why each skill is needed, impact of changes
- **Update impact**: `skill deps impact <skill>@<version>` shows what breaks
- **Private registry support**: Resolves from multiple registries with priority
- **Visualization**: Graphviz/D3 export, TUI explorer, Mermaid diagrams

## Installation

```bash
omni-agent skill install skill-dependency-resolver
omni-agent skill-deps resolve  # Generates lockfile
```

## Commands

| Command | Description |
|---------|-------------|
| `skill-deps resolve` | Resolve all deps, generate lockfile |
| `skill-deps graph` | Show dependency graph (ASCII/TUI) |
| `skill-deps graph --mermaid` | Output Mermaid diagram |
| `skill-deps check` | Validate current install against lockfile |
| `skill-deps conflicts` | List version conflicts |
| `skill-deps circular` | Detect circular dependencies |
| `skill-deps tree <skill>` | Show full dep tree for skill |
| `skill-deps why <skill>` | Explain why skill is installed |
| `skill-deps impact <skill>@<version>` | Analyze update impact |
| `skill-deps install-order` | Show optimal install order |
| `skill-deps export <format>` | Export graph (json/dot/mermaid) |

## Lockfile Format (omni-skills.lock)

```json
{
  "version": 1,
  "generated": "2026-01-15T10:30:00Z",
  "resolver": "skill-dependency-resolver@1.0.0",
  "skills": {
    "frontend-design": {
      "version": "1.2.0",
      "source": "upstream",
      "repo": "https://github.com/anthropics/skills.git",
      "path": "skills/frontend-design",
      "dependencies": [],
      "mcpServers": [],
      "cliTools": [],
      "hash": "sha256:abc123..."
    },
    "impeccable": {
      "version": "2.1.0",
      "source": "upstream",
      "repo": "https://github.com/pbakaus/impeccable.git",
      "path": ".opencode/skills/impeccable",
      "alt_path_agy": ".agent/skills/impeccable",
      "dependencies": [],
      "mcpServers": [],
      "cliTools": ["ripgrep"],
      "hash": "sha256:def456..."
    },
    "token-optimizer": {
      "version": "1.0.0",
      "source": "custom",
      "path": "custom-skills/token-optimizer",
      "dependencies": ["compact-communicator", "context-architect"],
      "mcpServers": [],
      "cliTools": [],
      "hash": "sha256:ghi789..."
    }
  },
  "installOrder": [
    ["compact-communicator", "context-architect"],
    ["token-optimizer"],
    ["frontend-design", "impeccable"]
  ],
  "conflicts": [],
  "circular": []
}
```

## Dependency Specification (in SKILL.md frontmatter)

```yaml
---
id: my-skill
dependencies:
  - skill: token-optimizer
    version: ">=1.0.0"
    optional: false
  - skill: context-architect
    version: "^1.2.0"
    optional: true
  - mcp: playwright
    version: ">=1.40.0"
  - cli: ripgrep
    version: ">=13.0.0"
  - agent: opencode
    version: ">=0.5.0"
conflicts:
  - skill: old-token-saver
    reason: "Replaced by token-optimizer"
provides:
  - capability: token-tracking
  - capability: context-compression
---
```

## Competitor Parity

- **AI Agent Skills**: Skill update manager → we add full resolver + lockfile + graph
- **Plexus**: One-click updates → we add reproducible lockfiles + conflict resolution
- **Universal Agentic Setup**: Source-of-truth config → we add dependency graph layer
- **Refract**: Skill packs with deps → we add resolver, impact analysis, visualization