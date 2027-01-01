# Getting Started with omni-agent

## Prerequisites

Before installing omni-agent, ensure you have:

- **Node.js 18+** (for npm/npx and OmniRoute)
- **Python 3.8+** (for sync-models.py and model translator)
- **Git** (for cloning skill repositories)
- One or more of these CLIs:
  - [OpenCode](https://github.com/sst/opencode)
  - [Antigravity (AGY)](https://github.com/google/antigravity)
  - [Claude Code](https://github.com/anthropics/claude-code)
  - [Codex CLI](https://github.com/openai/codex)

## Installation

### Quick Install (Recommended)

```bash
git clone https://github.com/stericjatt/Omni.git
cd Omni
./install.sh --pack top80
```

This installs:
- **100 skills** (82 custom MIT from top80 + 18 upstream, capped)
- **OmniRoute** local proxy with 20+ free models
- **Playwright MCP** for browser automation
- **AGENTS.md** with Frontier Execution Loop rules
- Cross-platform configs for all 4 CLIs

### Preview First (Dry Run)

```bash
./install.sh --pack top80 --dry-run
```

Shows exactly what would change without writing anything.

### Choose a Different Pack

```bash
./install.sh --pack minimal    # 9 core skills only
./install.sh --pack builder    # Full-stack development (23 skills)
./install.sh --pack creator    # Content & marketing (15 skills)
./install.sh --pack all        # Core toolkit (48 skills)
./install.sh --pack top80      # 100 skills (82 custom + 18 upstream capped) — Default
./install.sh --pack token-optimized  # Token efficiency (13 skills)
./install.sh --pack precision  # Precision & verification (10 skills)
./install.sh --pack swarm-ready  # Swarm orchestration (10 skills)
./install.sh --pack learning   # Learning & skill building (10 skills)
./install.sh --pack vibecoder  # Full vibecoder stack (100 skills)
```

### Target Specific CLIs

```bash
./install.sh --targets opencode,agy    # Only OpenCode + AGY
./install.sh --targets claude,codex    # Only Claude + Codex
```

## Post-Install

After installation completes:

1. **Restart your shell** or source your profile:
   ```bash
   source ~/.bashrc  # or ~/.zshrc
   ```

2. **Start OmniRoute** (if not auto-started):
   ```bash
   omniroute start
   ```

3. **Verify with doctor**:
   ```bash
   ./scripts/doctor.sh
   ```

4. **Launch your CLI** and start coding:
   ```bash
   opencode        # or agy, claude, codex
   ```

## What Gets Installed

### Config Files (with timestamped backups)

| CLI | Config Location | What's Added |
|-----|-----------------|--------------|
| OpenCode | `~/.config/opencode/opencode.json` | Providers, models, MCP, AGENTS.md |
| AGY | `~/.gemini/config/config.json` | Gateway, verified models, native Google preserved |
| AGY | `~/.gemini/config/mcp_config.json` | Playwright MCP |
| Claude Code | `~/.claude/settings.json` | ANTHROPIC_BASE_URL, Playwright MCP |
| Codex | `~/.codex/AGENTS.md` | Frontier Execution Loop rules |

### Skills (100 total in top80)

**Custom MIT Skills (82 total)**: listed under `custom_skills` in `skills-manifest.json` and stored in `custom-skills/`.

**Upstream Skills (28 tracked, 18 in top80, capped at 100)**: cloned from the repositories listed under `skills` in `skills-manifest.json`.

### Models (via OmniRoute)

- **auto/*** - Auto-routed to best free model
- **openrouter/*:free** - 20+ free models from OpenRouter
- **Native Google** - Preserved in AGY (not overridden)

## Uninstall / Rollback

```bash
# Restore all configs from latest backup
./scripts/rollback.sh

# Or manually remove:
# rm -rf ~/.config/opencode/skills ~/.gemini/skills ~/.claude/skills ~/.codex/skills
# rm ~/.config/opencode/opencode.json ~/.gemini/config/config.json ~/.claude/settings.json ~/.codex/AGENTS.md
```

## Troubleshooting

See [Troubleshooting Guide](troubleshooting.md) for common issues.

## Next Steps

- Read [Configuration Guide](configuration.md) to customize
- Review [Model Compatibility](model-compatibility.md) for CLI-specific model IDs
- Explore [Skill Packs](skill-packs.md) to choose the right pack