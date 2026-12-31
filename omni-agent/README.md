# omni-agent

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
  <img src="https://img.shields.io/badge/Skills-80%20(22%20custom%20%2B%2058%20upstream)-brightgreen" alt="Skills">
  <img src="https://img.shields.io/badge/Free%20Tokens-200k%E2%80%93500k%2Fday-blue" alt="Free Tokens">
  <img src="https://img.shields.io/badge/Token%20Reduction-65%25%20in%20%2F%2075%25%20out-success" alt="Token Reduction">
</p>

> **One command. Zero touch.** Automatically configure **OpenCode**, **Antigravity (AGY)**, **Claude Code**, and **Codex CLI** with 80 curated skills, Playwright MCP, **OmniRoute**, free **OpenRouter `:free` models**, and a token-lean execution loop — without editing a single config file by hand.

---

## Why omni-agent?

| Problem | omni-agent Solution |
|---------|---------------------|
| **Fragmented setup** | One installer wires 4 CLIs + 80 skills + free models simultaneously |
| **Token waste** | `caveman`/`mem-search`/bounded reads/surgical diffs cut usage ~65–75% |
| **Model lock-in** | OmniRoute + OpenRouter :free: gives 20+ free models with auto-failover |
| **Config drift** | Idempotent, timestamped backups + `rollback.sh` — safe to re-run anytime |
| **Platform gaps** | Works identically on Linux, macOS, and Windows |

---

## Quick Start

```bash
git clone https://github.com/stericjatt/Omni.git && cd Omni/omni-agent && ./install.sh --pack top80
```

Preview everything first (writes nothing):

```bash
./install.sh --pack top80 --dry-run
```

---

## Token Savings Metrics

Omni-agent is engineered for extreme token efficiency across six optimization vectors:

| Vector | Mechanism | Savings |
|--------|-----------|---------|
| **Caveman Output Compression** | Zero-preamble, terse structured answers | **50–70%** output tokens |
| **Mem-Search Recall** | 3-layer indexing vs full file reads | **~10×** recall efficiency |
| **Bounded Reads** | `rg -n` symbol scans + precise line slices | **60–80%** input tokens |
| **Surgical Diffs** | Exact target/replacement edits | **80%** output tokens on edits |
| **Skill-Based Model Routing** | Light models for scouting, flagship for coding | **~40%** cost reduction |
| **OmniRoute + OpenRouter `:free`** | 20+ free models, auto-failover | **200k–500k+** free tokens/day |

**Combined workflow impact**: ~65% input token reduction, ~75% output token reduction per task.

[See full token economics →](TOKENS.md)

---

## How It Works

```mermaid
flowchart TD
    A[User runs ./install.sh] --> B{Detect CLIs}
    B --> C[OpenCode]
    B --> D[AGY]
    B --> E[Claude Code]
    B --> F[Codex CLI]

    C --> G[Install OmniRoute]
    D --> G
    E --> G
    F --> G

    G --> H[Start OmniRoute :20128]
    H --> I[Fetch /v1/models]
    I --> J[Sync & smoke-test auto/* combos]
    J --> K[Write verified models to configs]

    C --> L[Merge OpenCode config<br/>omniroute + openrouter providers<br/>Playwright MCP]
    D --> M[Update AGY config<br/>Gateway + merged model list<br/>Preserve native Google models]
    E --> N[Set ANTHROPIC_BASE_URL<br/>ANTHROPIC_AUTH_TOKEN<br/>Playwright MCP via claude mcp add]
    F --> O[Install AGENTS.md + 80 skills]

    K --> P[Run doctor.sh validation]
    L --> P
    M --> P
    N --> P
    O --> P

    P --> Q[✅ Ready to code]
```

---

## Cross-Platform Support

| Platform | Shell | Package Manager | Status |
|----------|-------|-----------------|--------|
| **Linux** | bash/zsh | apt, dnf, pacman, npm | ✅ Native |
| **macOS** | bash/zsh | brew, npm | ✅ Native |
| **Windows** | PowerShell / Git Bash | winget, choco, npm | ✅ Via `scripts/platform.sh` |

The installer detects OS automatically and handles:
- Path differences (`~/.config` vs `~/.local/share/opencode` vs `%APPDATA%`)
- `python3` vs `python` executable names
- `npm`/`npx` availability
- Process management for OmniRoute start/stop
- Line endings and file permissions

No manual configuration needed — just run `./install.sh`.

---

## Model Compatibility Matrix

| Model / Provider | OpenCode | AGY | Claude Code | Codex CLI |
|------------------|:--------:|:---:|:-----------:|:---------:|
| **OmniRoute `auto/*`** | ✅ `omniroute/auto/*` | ✅ native `auto/*` | ✅ via `ANTHROPIC_BASE_URL` | ✅ via AGENTS.md |
| **OpenRouter `:free`** | ✅ `openrouter/*` | ❌ (use OmniRoute) | ✅ via OmniRoute | ✅ via AGENTS.md |
| **Native Google (Gemini)** | ❌ | ✅ Preserved | ❌ | ❌ |
| **OpenAI (GPT-4o, etc.)** | ✅ `openai/*` | ❌ | ❌ | ✅ Native |
| **Anthropic (Claude)** | ✅ `anthropic/*` | ❌ | ✅ Native | ❌ |
| **Local (Ollama)** | ✅ Custom provider | ✅ Custom model | ❌ | ❌ |

**Key**: All CLIs route through OmniRoute for unified access. AGY preserves native Google models. Codex uses `AGENTS.md` rules only.

[Full model reference →](docs/model-compatibility.md)

---

## Skill Packs

| Pack | Best For | Skills |
|------|----------|--------|
| **`top80`** (default) | Maximum impact | 22 custom MIT + 58 upstream |
| **`minimal`** | Fast, zero-bloat | 9 core design/debug skills |
| **`builder`** | Full-stack apps | `minimal` + data, planning, prompts |
| **`creator`** | Content & marketing | Design + humanizer, slides, copy |
| **`all`** | Everything | Full manifest |

```bash
./install.sh --pack builder    # or minimal, creator, all
```

---

## Flags & Utilities

| Flag | Purpose |
|------|---------|
| `--pack <name>` | Skill pack: `top80\|minimal\|builder\|creator\|all` |
| `--targets <list>` | Target CLIs: `auto\|opencode,agy,claude,codex` |
| `--dry-run` | Preview all changes, write nothing |
| `--no-omniroute` | Skip OmniRoute install/start |
| `./scripts/doctor.sh` | Verify configs, skills, live router |
| `./scripts/rollback.sh` | Restore latest `.bak.*` backups |

---

## Advertising-Friendly Stats

- **80 skills** curated (22 custom MIT + 58 top upstream)
- **4 CLIs** supported out of the box
- **20+ free models** via OpenRouter `:free` + OmniRoute
- **200k–500k free tokens/day** estimated capacity
- **~65% input / ~75% output** token reduction vs baseline
- **3 platforms**: Linux, macOS, Windows
- **MIT licensed** — no vendor lock-in
- **Zero-config** install, idempotent, fully reversible

---

## Architecture & Licensing

This repo **does not redistribute third-party skills**. It stores a manifest (`skills-manifest.json`) pointing to upstream GitHub repositories so you always pull the latest version directly from each original author under their own license. All original scripts, configs, and custom skills in this repository are MIT-licensed.

### Upstream Licensing Credit

- **Custom skills** (22 in `top80`): authored in this repo, MIT-licensed.
- **Upstream skills** (58 in `top80`): cloned at install time directly from their original repositories and remain under each author's license. See `skills-manifest.json` for the full source list.
- **OmniRoute**, **Playwright MCP**, and **OpenRouter** are third-party services/tools with their own terms.

Please respect each upstream project's license when redistributing.

---

## License

This project is licensed under the [MIT License](LICENSE).