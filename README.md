<p align="center">
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="MIT License"></a>
  <a href="https://github.com/sst/opencode"><img src="https://img.shields.io/badge/OpenCode-compatible-brightgreen" alt="OpenCode"></a>
  <a href="https://github.com/google/antigravity"><img src="https://img.shields.io/badge/AGY-compatible-blue" alt="AGY"></a>
  <a href="https://github.com/anthropics/claude-code"><img src="https://img.shields.io/badge/Claude%20Code-compatible-purple" alt="Claude Code"></a>
  <a href="https://github.com/openai/codex"><img src="https://img.shields.io/badge/Codex%20CLI-compatible-black" alt="Codex CLI"></a>
  <a href="https://github.com/omniroute/omniroute"><img src="https://img.shields.io/badge/OmniRoute-powered%20by-orange" alt="OmniRoute"></a>
  <a href="https://openrouter.ai"><img src="https://img.shields.io/badge/OpenRouter-%3Af%3Afree%20models-teal" alt="OpenRouter :free:"></a>
  <a href="https://github.com/stericjatt/Omni/actions/workflows/ci.yml"><img src="https://github.com/stericjatt/Omni/actions/workflows/ci.yml/badge.svg" alt="CI Status"></a>
  <img src="https://img.shields.io/badge/Platform-Linux%20%7C%20macOS%20%7C%20Windows-informational" alt="Platform">
  <img src="https://img.shields.io/badge/Skills-100%20(72%20custom%20%2B%2028%20upstream)-brightgreen" alt="Skills">
  <img src="https://img.shields.io/badge/Packs-10%20incl.%20vibecoder-ff69b4" alt="Packs">
  <img src="https://img.shields.io/badge/Free%20Tokens-200k%E2%80%93500k%2Fday-blue" alt="Free Tokens">
  <img src="https://img.shields.io/badge/Token%20Reduction-65%25%20in%20%2F%2075%25%20out-success" alt="Token Reduction">
</p>

# omni-agent

> **One command. Zero touch.** Configure **OpenCode**, **Antigravity (AGY)**, **Claude Code**, and **Codex CLI** with 100 skills, Playwright MCP, **OmniRoute**, free **OpenRouter `:free` models**, and a token-lean execution loop — without editing a single config file by hand.

---

## Why Omni

**Omni is built for vibecoders and serious builders.** It combines the strongest ideas from agent skill packagers, multi-agent setups, and command-pack tools into one MIT-licensed, zero-config toolkit.

| Feature | AI Agent Skills | Plexus | Universal Agentic Setup | Refract | **Omni** |
|---|---|---|---|---|---|
| Skill count | ~20 | 10s | 26+ agents | Command packs | **100 skills** (72 custom + 28 upstream) |
| Auto-generate a skill from a need | no | no | no | no | **`skill-creator-from-needs`** |
| Bulk sync all skills | yes | partial | yes | partial | **`scripts/sync-skills.sh`** (idempotent, dry-run) |
| Local web dashboard | no | yes | no | no | **`scripts/dashboard.py`** (stdlib, no deps) |
| Agent-neutral sync | partial | no | yes (26) | partial | **`scripts/sync-agents.py`** (6 agents, dry-run) |
| Command / role packs | partial | no | partial | yes | **10 packs incl. `vibecoder`** |
| Cross-platform install | partial | no | partial | no | **Linux, macOS, Windows** |
| Free models + token optimization | no | no | partial | no | **OmniRoute + 65% / 75% reduction** |
| Automated tests and CI | no | no | no | no | **pytest + integration tests + CI on every push** |

**One install. Every agent. 100 skills. Dashboard included. Tested on every change.**

---

## What You Get

- **100 skills** — 72 MIT custom skills in `custom-skills/` plus 28 upstream skills cloned from their original repos at install time.
- **10 skill packs** — `top80` (default), `vibecoder`, `minimal`, `builder`, `creator`, `all`, `token-optimized`, `precision`, `swarm-ready`, `learning`.
- **4 CLIs configured at once** — OpenCode, AGY, Claude Code, Codex CLI. Six targets with `scripts/sync-agents.py` (adds Cursor and Gemini).
- **OmniRoute + OpenRouter `:free`** — local router on port 20128, 20+ free models, automatic failover, live model sync with cross-CLI translation.
- **Playwright MCP** — added to every detected CLI automatically.
- **Shared rules** — `configs/AGENTS.md` with the Frontier Execution Loop installed for every agent.
- **Tools** — terminal dashboard, web dashboard, swarm orchestrator, slash command engine, model translator, doctor, rollback, skill sync.
- **Safe by design** — idempotent install, timestamped backups, one-command rollback, `--dry-run` preview.

---

## Quick Start

```bash
# Clone and install (default: top80 pack, all detected CLIs)
git clone https://github.com/stericjatt/Omni.git
cd Omni/omni-agent
bash install.sh --pack top80

# Preview first — writes nothing
bash install.sh --pack top80 --dry-run

# Pick a pack
bash install.sh --pack vibecoder
bash install.sh --pack minimal

# Pick targets
bash install.sh --pack top80 --targets opencode,agy

# Verify everything
bash scripts/doctor.sh

# Start coding
opencode    # OpenCode with OmniRoute + OpenRouter providers
agy         # AGY with gateway + native Google models preserved
claude      # Claude Code via ANTHROPIC_BASE_URL -> OmniRoute
codex       # Codex CLI with AGENTS.md rules
```

![Terminal Showcase](assets/terminal-showcase.png)

---

## Skill Packs

| Pack | Skills | Best For |
|------|:------:|----------|
| **`top80`** (default) | 100 (72 custom + 28 upstream) | Maximum capability |
| **`vibecoder`** | 100 (full kit) | Ship apps fast, vibe-first building |
| **`minimal`** | 9 | Fast setup, core design and UX psychology |
| **`builder`** | 23 | Full-stack apps, dashboards, data |
| **`creator`** | 15 | Content, marketing, slides, video |
| **`all`** | 48 | Focused core toolkit |
| **`token-optimized`** | 13 | Maximum token savings |
| **`precision`** | 10 | High-accuracy coding and debugging |
| **`swarm-ready`** | 10 | Multi-agent projects, large codebases |
| **`learning`** | 10 | Skill creation and prompt optimization |

Every skill is listed in [`skills-manifest.json`](omni-agent/skills-manifest.json). Packs are validated in CI: every pack ID must resolve to a custom or upstream skill.

![Skill Pack Cards](assets/skill-pack-cards.png)

---

## Model Compatibility

| Model / Provider | OpenCode | AGY | Claude Code | Codex CLI |
|------------------|:--------:|:---:|:-----------:|:---------:|
| **OmniRoute `auto/*`** | yes | yes | yes via `ANTHROPIC_BASE_URL` | yes via AGENTS.md |
| **OpenRouter `:free`** | yes | via OmniRoute | via OmniRoute | via AGENTS.md |
| **Native Google (Gemini)** | no | preserved | no | no |
| **OpenAI** | yes | no | no | native |
| **Anthropic (Claude)** | yes | no | native | no |
| **Local (Ollama)** | custom provider | custom model | no | no |

---

## Flags & Utilities

| Command | Purpose |
|---------|---------|
| `bash install.sh --pack <name>` | Install a skill pack (`top80`, `vibecoder`, `minimal`, `builder`, `creator`, `all`, `token-optimized`, `precision`, `swarm-ready`, `learning`) |
| `bash install.sh --targets <list>` | Target CLIs: `auto` or `opencode,agy,claude,codex` |
| `bash install.sh --dry-run` | Preview all changes, write nothing |
| `bash install.sh --no-omniroute` | Skip OmniRoute install and start |
| `bash install.sh --swarm` / `--dashboard` | Install swarm orchestrator / terminal dashboard |
| `bash install.sh --team-config` / `--desktop-dashboard` | Install team config sync / dashboard skills |
| `bash install.sh --parallel N` / `--cache-dir DIR` / `--no-cache` | Clone tuning |
| `bash scripts/doctor.sh` | Verify tools, configs, skills, live router |
| `bash scripts/rollback.sh` | Restore latest `.bak.*` backups |
| `bash scripts/sync-skills.sh` | Sync skills (idempotent, `--dry-run`) |
| `bash scripts/update-skills.sh` | Update skills with backup and `--rollback` |
| `python3 scripts/sync-agents.py` | Render configs for 6 agents (`--dry-run`) |
| `python3 scripts/dashboard.py` | Local web dashboard at `http://127.0.0.1:8765` (stdlib only) |
| `python3 omni-slash-commands.py` | Slash command engine |

---

## Token Savings

| Optimization | Mechanism | Savings |
|--------------|-----------|---------|
| Caveman output compression | Zero preamble, terse structured answers | 50–70% output |
| Mem-search multi-layer recall | 3-layer indexing instead of full reads | ~10x efficiency |
| Bounded reads | `rg -n` scans and precise line slices | 60–80% input |
| Surgical diffs | Exact target and replacement blocks | ~80% output |
| Skill-based model routing | Light models scout, flagship models code | ~40% cost |
| OmniRoute + OpenRouter `:free` | 20+ free models, auto-failover | 200k–500k+ free tokens/day |

Combined workflow impact: about **65% less input** and **75% less output** per task.

---

## Cross-Platform Support

| Platform | Shell | Package Manager | Status |
|----------|-------|-----------------|--------|
| **Linux** | bash / zsh | apt, dnf, pacman, npm | Native |
| **macOS** | bash / zsh | brew, npm | Native |
| **Windows** | PowerShell / Git Bash | winget, choco, npm | Via `scripts/platform.sh` |

---

## Quality & Tests

- `python3 -m pytest tests` — unit tests for model sync and config validity.
- `bash tests/test_install.sh` — full dry-run, install, rollback, and target detection tests.
- `bash scripts/doctor.sh` — checks tools, configs, skills, and live OmniRoute.
- CI validates shell and Python syntax, JSON, manifest integrity (100 skills, 10 packs), unit tests, integration tests, and dry-runs for every pack.

---

## Architecture & Licensing

This repo does not redistribute third-party skills. `skills-manifest.json` points to upstream GitHub repositories so you pull the latest version directly from each original author under their own license. All original scripts, configs, and custom skills are MIT-licensed.

- **Custom skills** (72): authored in this repo, MIT-licensed.
- **Upstream skills** (28): cloned at install time and remain under each author's license.
- **OmniRoute**, **Playwright MCP**, and **OpenRouter** are third-party tools with their own terms.

---

## Documentation

| Doc | Description |
|-----|-------------|
| [Getting Started](omni-agent/docs/getting-started.md) | First-time setup guide |
| [Model Compatibility](omni-agent/docs/model-compatibility.md) | Provider and model reference |
| [Skill Packs](omni-agent/docs/skill-packs.md) | Pack contents and choosing a pack |
| [Configuration](omni-agent/docs/configuration.md) | Flags, env vars, templates |
| [Troubleshooting](omni-agent/docs/troubleshooting.md) | Common issues and fixes |
| [FAQ](omni-agent/docs/faq.md) | Frequently asked questions |
| [Token Economics](TOKENS.md) | Detailed savings breakdown |

---

## License

MIT — see [LICENSE](LICENSE).
