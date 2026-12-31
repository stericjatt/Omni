<p align="center">
  <img src="https://raw.githubusercontent.com/stericjatt/Omni/main/assets/repo-banner.svg" alt="omni-agent — One command. Every agent. 100 skills." width="100%">
</p>

<p align="center">
  <a href="https://github.com/stericjatt/Omni/actions/workflows/ci.yml"><img src="https://github.com/stericjatt/Omni/actions/workflows/ci.yml/badge.svg" alt="CI status"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-3fb950?style=flat-square" alt="MIT license"></a>
  <img src="https://img.shields.io/badge/skills-100%20(72%20custom%20%2B%2028%20upstream)-3fb950?style=flat-square" alt="100 skills">
  <img src="https://img.shields.io/badge/packs-10-f778ba?style=flat-square" alt="10 packs">
  <img src="https://img.shields.io/badge/CLIs-OpenCode%20%7C%20AGY%20%7C%20Claude%20Code%20%7C%20Codex-58a6ff?style=flat-square" alt="Supported CLIs">
  <img src="https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20Windows-f0883e?style=flat-square" alt="Platforms">
</p>

# omni-agent

**Set up OpenCode, AGY, Claude Code and Codex CLI in one command.** 100 skills (72 custom + 28 upstream), 10 skill packs, Playwright MCP, OmniRoute with free OpenRouter `:free` models, shared `AGENTS.md` rules, backups, rollback and tests.

This folder holds the full project. See the [root README](../README.md) for the full feature overview, comparison table, charts and documentation links.

## Quick start

```bash
git clone https://github.com/stericjatt/Omni.git
cd Omni/omni-agent

bash install.sh --pack top80 --dry-run   # preview, writes nothing
bash install.sh --pack top80            # install
bash scripts/doctor.sh                 # verify
bash scripts/rollback.sh               # undo with backups
```

## Highlights

- **100 skills, 10 packs:** `top80`, `vibecoder`, `minimal`, `builder`, `creator`, `all`, `token-optimized`, `precision`, `swarm-ready`, `learning`.
- **4 CLIs at once:** OpenCode, AGY, Claude Code, Codex CLI. `scripts/sync-agents.py` adds Cursor and Gemini (6 agents).
- **Tools:** `scripts/doctor.sh`, `scripts/rollback.sh`, `scripts/sync-skills.sh`, `scripts/update-skills.sh`, `scripts/dashboard.py`, `scripts/terminal_dashboard.py`, `scripts/swarm_orchestrator.py`, `omni-slash-commands.py`.
- **Tested:** `python3 -m pytest tests` (17 tests), `bash tests/test_install.sh` (dry-run, install, config validity, rollback, packs, target detection) and CI on every push.

<p align="center">
  <img src="https://raw.githubusercontent.com/stericjatt/Omni/main/assets/architecture.svg" alt="How Omni works" width="100%">
</p>

## Documentation

- [Getting started](../docs/getting-started.md)
- [Configuration](../docs/configuration.md)
- [Skill packs](../docs/skill-packs.md)
- [Model compatibility](../docs/model-compatibility.md)
- [Troubleshooting](../docs/troubleshooting.md)
- [FAQ](../docs/faq.md)
- [Token economics](../TOKENS.md)

MIT License. Upstream skills are pulled from their original repositories under their own licenses.
