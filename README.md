<p align="center">
  <img src="assets/repo-banner.svg" alt="omni-agent — One command. Every agent. 100 skills." width="100%">
</p>

<p align="center">
  <a href="https://github.com/stericjatt/Omni/actions/workflows/ci.yml"><img src="https://github.com/stericjatt/Omni/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-3fb950?style=flat-square" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/skills-100%20(82%20custom%20%2B%2018%20upstream%20capped)-3fb950?style=flat-square" alt="100 skills">
  <img src="https://img.shields.io/badge/packs-10-f778ba?style=flat-square" alt="10 packs">
  <img src="https://img.shields.io/badge/CLIs-OpenCode%20%7C%20AGY%20%7C%20Claude%20Code%20%7C%20Codex-58a6ff?style=flat-square" alt="Supported CLIs">
  <img src="https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows-f0883e?style=flat-square" alt="Platforms">
  <img src="https://img.shields.io/badge/free%20tokens-200k%E2%80%93500k%2Fday-39c5cf?style=flat-square" alt="Free tokens per day">
</p>

<p align="center">
  <a href="#quick-start"><b>Quick start</b></a> ·
  <a href="#whats-inside"><b>What's inside</b></a> ·
  <a href="#skill-packs"><b>Skill packs</b></a> ·
  <a href="#tools"><b>Tools</b></a> ·
  <a href="#quality"><b>Tests and CI</b></a> ·
  <a href="docs/getting-started.md"><b>Docs</b></a>
</p>

<p align="center">
  <a href="https://github.com/stericjatt/Omni/stargazers"><img src="https://img.shields.io/github/stars/stericjatt/Omni?style=flat-square&color=e3b341" alt="GitHub stars"></a>
  <a href="https://github.com/stericjatt/Omni/network/members"><img src="https://img.shields.io/github/forks/stericjatt/Omni?style=flat-square" alt="GitHub forks"></a>
  <a href="https://github.com/stericjatt/Omni/issues"><img src="https://img.shields.io/github/issues/stericjatt/Omni?style=flat-square" alt="Open issues"></a>
  <img src="https://img.shields.io/github/last-commit/stericjatt/Omni?style=flat-square" alt="Last commit">
</p>

---

**Omni sets up your whole AI coding stack in one command.** It configures **OpenCode**, **Antigravity (AGY)**, **Claude Code**, and **Codex CLI** with 100 skills, Playwright MCP, **OmniRoute**, free **OpenRouter `:free` models**, shared `AGENTS.md` rules, and a token-lean workflow. No config files to edit by hand.

```bash
git clone https://github.com/stericjatt/Omni.git
cd Omni/omni-agent
bash install.sh --pack top80
```

---

## Quick start

```bash
# 1. Preview everything (writes nothing)
bash install.sh --pack top80 --dry-run

# 2. Install the default pack to every detected CLI
bash install.sh --pack top80

# 3. Pick other packs or targets
bash install.sh --pack vibecoder
bash install.sh --pack minimal --targets opencode,agy

# 4. Verify configs, skills, MCP and the local router
bash scripts/doctor.sh

# 5. Undo anytime — restore the latest timestamped backups
bash scripts/rollback.sh

# 6. Start coding
opencode
agy
claude
codex
```

**Requirements:** `git`, `python3`, and `node`/`npm` (for OmniRoute and Playwright MCP). Works on Linux, macOS, and Windows (Git Bash or WSL). Re-running is safe: every file is backed up first with a `.bak.<timestamp>` suffix.

<p align="center">
  <img src="assets/terminal-showcase.svg" alt="Terminal: install, verify and sync commands" width="100%">
</p>

---

## How it works

<p align="center">
  <img src="assets/architecture.svg" alt="Omni architecture: one installer configures four CLIs, skills, router and token rules" width="100%">
</p>

One installer detects your OS, shell, and installed CLIs. It installs OmniRoute on `127.0.0.1:20128`, merges providers and Playwright MCP into each CLI's config, copies the selected skill pack and `AGENTS.md`, then verifies everything with `scripts/doctor.sh`.

---

## What's inside

| Area | What you get |
|------|--------------|
| **100 skills** | 82 MIT custom skills in `custom-skills/` + 28 upstream skills pulled live from their source repos (top80 caps upstream at 18 for 100 total). |
| **10 skill packs** | `top80`, `vibecoder`, `minimal`, `builder`, `creator`, `all`, `token-optimized`, `precision`, `swarm-ready`, `learning`. |
| **4 CLIs at once** | OpenCode, AGY, Claude Code, and Codex CLI. `scripts/sync-agents.py` renders configs for 6 agents (adds Cursor and Gemini). |
| **Models and routing** | OmniRoute local router, live `auto/*` model discovery, 20+ OpenRouter `:free` models, automatic failover, model sync and translation. |
| **Shared rules** | `configs/AGENTS.md` with the Frontier Execution Loop, installed for every CLI. |
| **Extras** | Browser dashboard, terminal dashboard, swarm orchestrator, slash command engine, doctor, rollback, skill sync and update tools. |
| **Safety** | Idempotent install, timestamped backups, one-command rollback, `--dry-run` preview. |

### How Omni compares

| Feature | Typical skill pack | Plexus | Universal Agentic Setup | Refract | **Omni** |
|---|---|---|---|---|---|
| Curated skills | ~20 | few | none | command packs | **100** (82 custom + 18 upstream capped) |
| Create a skill from a described need | no | no | no | no | **`skill-creator-from-needs`** |
| Sync skills across agents | partial | no | partial | no | **`scripts/sync-skills.sh`** (dry-run) |
| Local web dashboard | no | yes | no | no | **`scripts/dashboard.py`** (no dependencies) |
| Skill packs | partial | no | no | yes | **10 packs, including `vibecoder`** |
| Configures 4 CLIs at once | no | no | no | no | **OpenCode, AGY, Claude Code, Codex** |
| Free models + token savings | no | no | no | no | **OmniRoute + `:free` + lean rules** |
| Installer tests and CI | no | no | no | no | **pytest + integration tests + CI** |

*Comparison based on each project's public documentation at the time of writing.*

---

## Skill packs

<p align="center">
  <img src="assets/skill-pack-cards.svg" alt="10 skill packs with skill counts and install commands" width="100%">
</p>

| Pack | Skills | Best for |
|------|:------:|----------|
| **`top80`** (default) | 100 | Maximum capability |
| **`vibecoder`** | 100 | Ship apps fast, vibe-first building |
| **`minimal`** | 9 | Fast setup, core design and UX |
| **`builder`** | 23 | Full-stack apps, dashboards, data |
| **`creator`** | 15 | Content, marketing, slides, video |
| **`all`** | 48 | Focused core toolkit |
| **`token-optimized`** | 13 | Maximum token savings |
| **`precision`** | 10 | High-accuracy coding and debugging |
| **`swarm-ready`** | 10 | Multi-agent projects, large repos |
| **`learning`** | 10 | Skill creation and prompt optimization |

Every skill is listed in [`skills-manifest.json`](skills-manifest.json). CI checks that all 10 packs resolve to valid skills and that each custom skill has a `name` and `description`.

---

## Token and cost impact

<p align="center">
  <img src="assets/token-savings-chart.svg" alt="Token usage, reduction, cost and free daily capacity charts" width="100%">
</p>

Omni combines short answers, bounded reads, exact diffs, and free-model routing through OmniRoute. In a typical task, that is about **65% less input** and **75% less output**. Cost and free-token numbers are estimates and depend on task type and provider availability. See [TOKENS.md](TOKENS.md) for the math.

---

## Tools

| Command | What it does |
|---------|--------------|
| `bash install.sh --pack <name>` | Install any pack (`top80`, `vibecoder`, `minimal`, `builder`, `creator`, `all`, `token-optimized`, `precision`, `swarm-ready`, `learning`) |
| `bash install.sh --targets opencode,agy,claude,codex` | Choose target CLIs, or use `auto` |
| `bash install.sh --dry-run` | Preview changes, write nothing |
| `bash install.sh --no-omniroute` | Skip OmniRoute install and start |
| `bash install.sh --swarm` / `--dashboard` | Install swarm orchestrator / terminal dashboard |
| `bash install.sh --team-config` / `--desktop-dashboard` | Install team config sync / desktop dashboard skills |
| `bash install.sh --parallel N` / `--cache-dir DIR` / `--no-cache` | Tune git cloning |
| `bash scripts/doctor.sh` | Verify tools, configs, skills and the live router |
| `bash scripts/rollback.sh` | Restore the latest `.bak.*` backups |
| `bash scripts/sync-skills.sh` | Sync skills (idempotent, supports `--dry-run`) |
| `bash scripts/update-skills.sh` | Update skills with backups and `--rollback` |
| `python3 scripts/sync-agents.py` | Render configs for 6 agents (supports `--dry-run`) |
| `python3 scripts/dashboard.py` | Local web dashboard at `http://127.0.0.1:8765` (standard library only) |
| `python3 scripts/terminal_dashboard.py` | Terminal dashboard |
| `python3 scripts/swarm_orchestrator.py` | Swarm orchestrator |
| `python3 omni-slash-commands.py` | Slash command engine |

Set `OMNIROUTE_SKIP_INSTALL=1` to skip the automatic npm install and start of OmniRoute. Set `OMNI_AGENT_CACHE` to change the git clone cache folder.

---

## Quality

- **Unit tests:** `python3 -m pytest tests` — 17 tests for model sync and config handling.
- **Integration tests:** `bash tests/test_install.sh` — dry-run, full install, config validity, rollback, pack validation, target detection.
- **CI on every push:** shell and Python syntax checks, JSON and manifest checks, unit tests, integration tests, dry-run for all 10 packs, and `doctor.sh`.
- **Doctor:** checks installed tools, CLI presence, config validity, skill folders and router health.

---

## Documentation

| Doc | What it covers |
|-----|----------------|
| [Getting started](docs/getting-started.md) | First-time setup |
| [Configuration](docs/configuration.md) | Flags, environment variables, templates |
| [Skill packs](docs/skill-packs.md) | Pack contents and choosing a pack |
| [Model compatibility](docs/model-compatibility.md) | Providers and model mapping |
| [Troubleshooting](docs/troubleshooting.md) | Common problems and fixes |
| [FAQ](docs/faq.md) | Common questions |
| [Visual guide](docs/visual-guide.md) | Diagrams and flows |
| [Token economics](TOKENS.md) | Savings breakdown |

---

## License and third-party code

Omni does not redistribute third-party skills. `skills-manifest.json` points to upstream GitHub repositories, so the installer pulls each project directly under its own license. All original scripts, configs, and custom skills are MIT-licensed. OmniRoute, Playwright MCP, and OpenRouter are third-party tools with their own terms.
