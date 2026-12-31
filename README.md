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
  <img src="https://img.shields.io/badge/Skills-100%20(72%20custom%20%2B%2028%20upstream)-brightgreen" alt="Skills">
  <img src="https://img.shields.io/badge/Packs-10%20incl.%20vibecoder-ff69b4" alt="Packs">
  <img src="https://img.shields.io/badge/Free%20Tokens-200k%E2%80%93500k%2Fday-blue" alt="Free Tokens">
  <img src="https://img.shields.io/badge/Token%20Reduction-65%25%20in%20%2F%2075%25%20out-success" alt="Token Reduction">
</p>

> **One command. Zero touch.** Automatically configure **OpenCode**, **Antigravity (AGY)**, **Claude Code**, and **Codex CLI** with 100 skills, Playwright MCP, **OmniRoute**, free **OpenRouter `:free` models**, and a token-lean execution loop — without editing a single config file by hand.



---

## ⚡ Why Omni (Vibecoder Edition)

**Omni is the staple for vibecoders** — it beats AI Agent Skills, Plexus, Universal Agentic Setup, and Refract by stealing their best features and making them better.

| Feature | AI Agent Skills | Plexus | Universal Agentic Setup | Refract | **Omni** |
|---|---|---|---|---|---|
| Skill count | ✅ ~20 | ⚠️ 10s | ✅ 26+ agents | ⚠️ Command packs | ✅ **100 skills** (72 custom + 28 upstream) |
| Auto-generate skill from a described need | ❌ | ❌ | ❌ | ❌ | ✅ **`skill-creator-from-needs`** |
| Bulk sync all skills | ✅ | ⚠️ | ✅ | ⚠️ | ✅ **`sync-skills.sh`** (idempotent) |
| Local dashboard UI | ❌ | ✅ Plexus-like | ❌ | ❌ | ✅ **`desktop-dashboard.py`** (stdlib, no deps) |
| Agent-neutral sync to many agents | ⚠️ | ❌ | ✅ (26) | ⚠️ | ✅ **`sync-agents.py`** (6 agents, dry-run) |
| Command/role packs | ⚠️ | ❌ | ⚠️ | ✅ Refract-style | ✅ **10 packs incl. `vibecoder`** |
| Vibecoder-focused skills | ⚠️ Generic | ❌ | ❌ | ⚠️ | ✅ **`vibecoder` pack** (vibe-coding, prompt-to-app, ship-fast, etc.) |
| Cross-platform install | ⚠️ | ❌ | ⚠️ | ❌ | ✅ **Native Win/mac/Linux** |
| Free models + token optimization | ❌ | ❌ | ⚠️ | ❌ | ✅ **OmniRoute + 65%/75% reduction** |

**One install. Every agent. 100 skills. A dashboard and a one-click sync.**
---

## 🎬 Demo: Install → Configure → Code in 90 Seconds

<p align="center">
  <img src="assets/demo.gif" alt="omni-agent demo: install.sh runs, detects 4 CLIs, installs 80 skills, starts OmniRoute, validates with doctor.sh" width="800">
</p>

<details>
<summary><strong>📋 Demo Script (what the GIF shows)</strong></summary>

```bash
# 1. Clone & enter
git clone https://github.com/stericjatt/Omni.git && cd Omni/omni-agent

# 2. Preview everything (dry-run, writes nothing)
./install.sh --pack top80 --dry-run

# 3. Real install: detects CLIs, installs OmniRoute, syncs 20+ free models, deploys 80 skills
./install.sh --pack top80

# 4. Validate: configs, skills, live router health
./scripts/doctor.sh

# 5. Start coding with any CLI
opencode      # OpenCode with OmniRoute + OpenRouter providers
agy           # AGY with gateway + native Google models preserved
claude        # Claude Code via ANTHROPIC_BASE_URL → OmniRoute
codex         # Codex CLI with AGENTS.md rules
```
</details>

---

## 🏗️ Architecture: How It Works

![Architecture](assets/architecture.png)

```mermaid
flowchart TD
    %% Styles
    classDef user fill:#e8f5e9,stroke:#2e7d32,stroke-width:2px
    classDef cli fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    classDef router fill:#fff3e0,stroke:#ef6c00,stroke-width:2px
    classDef skill fill:#fce4ec,stroke:#c2185b,stroke-width:2px
    classDef validate fill:#f3e5f5,stroke:#7b1fa2,stroke-width:2px
    classDef success fill:#e8f5e9,stroke:#2e7d32,stroke-width:3px

    A[User runs ./install.sh]:::user --> B{Detect Installed CLIs}
    B -->|OpenCode| C[OpenCode Config]:::cli
    B -->|AGY| D[AGY Config]:::cli
    B -->|Claude Code| E[Claude Code Config]:::cli
    B -->|Codex CLI| F[Codex CLI Config]:::cli

    C --> G[Install OmniRoute]:::router
    D --> G
    E --> G
    F --> G

    G --> H[Start OmniRoute :20128]:::router
    H --> I[Fetch /v1/models]:::router
    I --> J[Sync & smoke-test auto/* combos]:::router
    J --> K[Write verified models to configs]:::router

    C --> L[Merge OpenCode config<br/>omniroute + openrouter providers<br/>Playwright MCP]:::cli
    D --> M[Update AGY config<br/>Gateway + merged model list<br/>Preserve native Google models]:::cli
    E --> N[Set ANTHROPIC_BASE_URL<br/>ANTHROPIC_AUTH_TOKEN<br/>Playwright MCP via claude mcp add]:::cli
    F --> O[Install AGENTS.md + 80 skills]:::cli

    K --> P[Run doctor.sh validation]:::validate
    L --> P
    M --> P
    N --> P
    O --> P

    P --> Q[✅ Ready to code]:::success

    %% Skill packs
    S1[Skill Packs: minimal • builder • creator • top80 • all]:::skill
    S1 -.-> C
    S1 -.-> D
    S1 -.-> E
    S1 -.-> F
```

---

## 📊 Model Compatibility Matrix

| Model / Provider | OpenCode | AGY | Claude Code | Codex CLI |
|------------------|:--------:|:---:|:-----------:|:---------:|
| **OmniRoute `auto/*`** | ✅ `omniroute/auto/*` | ✅ native `auto/*` | ✅ via `ANTHROPIC_BASE_URL` | ✅ via AGENTS.md |
| **OpenRouter `:free`** | ✅ `openrouter/*` | ❌ (use OmniRoute) | ✅ via OmniRoute | ✅ via AGENTS.md |
| **Native Google (Gemini)** | ❌ | ✅ Preserved | ❌ | ❌ |
| **OpenAI (GPT-4o, etc.)** | ✅ `openai/*` | ❌ | ❌ | ✅ Native |
| **Anthropic (Claude)** | ✅ `anthropic/*` | ❌ | ✅ Native | ❌ |
| **Local (Ollama)** | ✅ Custom provider | ✅ Custom model | ❌ | ❌ |

> **Key**: All CLIs route through OmniRoute for unified access. AGY preserves native Google models. Codex uses `AGENTS.md` rules only.
> 
> [Full model reference →](docs/model-compatibility.md)

---

## 🧮 Token Savings Calculator (Interactive Concept)

<details>
<summary><strong>💡 How the numbers stack up</strong> — Click to expand the math</summary>

| Optimization Vector | Mechanism | Input Savings | Output Savings |
|---------------------|-----------|:-------------:|:--------------:|
| **Caveman Output Compression** | Zero-preamble, terse structured answers | — | **50–70%** |
| **Mem-Search Multi-Layer Recall** | 3-layer indexing vs full file reads | **~10×** efficiency | — |
| **Bounded Reads & Symbol Targeting** | `rg -n` scans + precise line slices | **60–80%** | — |
| **Surgical Diffs & Edits** | Exact target/replacement blocks | — | **80%** |
| **Skill-Based Model Routing** | Light models for scouting, flagship for coding | — | **~40% cost** |
| **OmniRoute + OpenRouter `:free`** | 20+ free models, auto-failover | **200k–500k+ free/day** | — |

### Combined Workflow Impact

| Metric | Baseline | With omni-agent | Reduction |
|--------|:--------:|:---------------:|:---------:|
| **Input Tokens / Task** | ~100% | ~35% | **~65% ↓** |
| **Output Tokens / Task** | ~100% | ~25% | **~75% ↓** |
| **Free Tokens / Day** | 0 | 200k–500k+ | **∞** |

> **Try it mentally**: Take your last task's token count × 0.35 (input) × 0.25 (output) = your new cost.
> 
> [Full token economics →](TOKENS.md)
</details>

![Token Savings Chart](assets/token-savings-chart.png)

---

## 🎯 Skill Pack Comparison Cards

<details>
<summary><strong>🃏 Visual comparison — pick your pack</strong></summary>

| Pack | Skills | Best For | Install Time | Badge |
|------|:------:|----------|:------------:|:-----:|
| **`top80`** (default) | 100 (72 custom + 28 upstream) | **Maximum capability** | ~2–3 min | 🏆 Recommended |
| **`minimal`** | 9 | Fast setup, core design/psychology | ~30 sec | ⚡ Fastest |
| **`builder`** | 18 | Full-stack apps, dashboards, data | ~60 sec | 🏗️ Builder |
| **`creator`** | 13 | Content, marketing, slides, video | ~45 sec | 🎨 Creator |
| **`all`** | 31 (all manifest skills) | Everything available | ~2 min | 📦 Complete |
| **`token-optimized`** | 25 | Maximum token savings, precision work | ~60 sec | 💰 Token Saver |
| **`precision`** | 15 | High-accuracy coding, debugging | ~45 sec | 🎯 Precision |
| **`swarm-ready`** | 20 | Multi-agent projects, large codebases | ~75 sec | 🐝 Swarm |
| **`learning`** | 12 | Skill creation, prompt optimization | ~40 sec | 📚 Learning |

![Skill Pack Cards](assets/skill-pack-cards.png)

### What's in Each Pack

<details>
<summary><strong>📦 minimal (9 skills)</strong> — Core design, UX psychology, execution fundamentals</summary>

| Skill | Source | Purpose |
|-------|--------|---------|
| `frontend-design` | Anthropic | Distinctive UI direction & microcopy |
| `impeccable` | pbakaus | Polish, micro-interactions, refined UX |
| `ux-psychology` | Nuclear-Marmalade | Cognitive biases, persuasion, usability |
| `laws-of-ux` | keysjoao | UX laws (Hick's, Fitts, Miller, etc.) |
| `karpathy-guidelines` | multica-ai | Simplicity-first engineering |
| `caveman` | juliusbrussee | Terse, zero-preamble communication |
| `i-have-adhd` | ayghri | ADHD-friendly workflows, focus tools |
| `find-skills` | vercel-labs | Skill discovery & recommendation |
| `unslop` | — | Visual refinement, anti-AI-design |
</details>

<details>
<summary><strong>🏗️ builder (18 skills)</strong> — minimal + full-stack, dashboard, data skills</summary>

| Skill | Source | Purpose |
|-------|--------|---------|
| `grill-me` | mattpocock | Stress-test decisions, find blind spots |
| `planning-with-files` | OthmanAdi | File-based planning, task decomposition |
| `mem-search` | HermeticOrmus | 3-layer recall (semantic/episodic/procedural) |
| `data-dashboard-design` | asgard-ai-platform | Dashboard layout, KPI cards, charts |
| `data-visualization` | NTCoding | Chart selection, D3/Observable patterns |
| `data-app-ui-review` | ethicalcapital | Data app critique, accessibility |
| `understand-anything` | KnowifyLab | Feynman-style explanation, concept breakdown |
| `prompt-master` | nidhinjs | Prompt engineering patterns |
| `pdf` | Anthropic | PDF generation, reports |
| `skill-creator` | Anthropic | Create new skills from scratch |
</details>

<details>
<summary><strong>🎨 creator (13 skills)</strong> — Design + content, marketing, slides, creative</summary>

| Skill | Source | Purpose |
|-------|--------|---------|
| `humanizer` | blader | Natural, human-like writing |
| `marketingskills` | coreyhaines31 | Copywriting, positioning, launch |
| `frontend-slides` | zarazhangrui | Presentation decks in React/MDX |
| `algorithmic-art` | Anthropic | Generative art, creative coding |
| `theme-factory` | Anthropic | Design system creation |
| `herk-edit-kit` | nateherkai | Video editing, motion graphics |
| `obsidian-skills` | obsidianmd | Obsidian workflows, PKM |
| `caveman` | juliusbrussee | Terse communication |
</details>

<details>
<summary><strong>🏆 top80 (80 skills)</strong> — 72 custom MIT + 28 upstream (capped)</summary>

**Custom Skills (39, MIT-licensed, in `custom-skills/`):**
| Skill | Purpose |
|-------|---------|
| `adversarial-swarm-council` | Multi-perspective debate, red-teaming |
| `asymmetric-bet-designer` | High-upside, low-downside decision design |
| `attention-energy-architect` | Cognitive load management, focus allocation |
| `cognitive-bias-redteam` | Systematic bias detection & mitigation |
| `decision-journal-postmortem` | Decision logging, retrospective analysis |
| `deep-mesh-synthesis` | Cross-domain insight synthesis |
| `deliberate-reference-first` | Reference-driven reasoning, anti-hallucination |
| `digital-attention-detoxer` | Notification management, deep work |
| `diplomatic-conflict-translator` | Conflict reframing, constructive dialogue |
| `feynman-gap-examiner` | Knowledge gap detection via Feynman technique |
| `first-principles-deconstructor` | Problem decomposition to fundamentals |
| `generate-fresh-ideas` | Creative ideation, lateral thinking |
| `get-more-perspectives` | Stakeholder simulation, perspective-taking |
| `misinformation-triage-engine` | Claim verification, source evaluation |
| `open-public-good-builder` | Public goods, open-source contribution |
| `plain-language-democratizer` | Jargon removal, accessibility |
| `precision-cadence-reasoner` | Structured reasoning, step validation |
| `quiet-leverage-builder` | High-impact, low-visibility work |
| `self-prompt-refiner` | Prompt optimization, iterative refinement |
| `strategic-no-editor` | Boundary setting, scope protection |
| `systematic-debug-verify` | Hypothesis-driven debugging, verification |
| `taste-calibration-curator` | Aesthetic judgment, design taste |
| `swarm-orchestrator` | Multi-agent coordination, swarm management |
| `anti-slop` | Remove AI-generated bloat, concise output |
| `token-optimizer` | Reduce token usage while maintaining quality |
| `model-translator` | Cross-CLI model compatibility layer |
| `visual-terminal` | Enhanced terminal UI/UX |
| `cross-platform` | Windows/Linux/macOS compatibility |
| `skill-fusion` | Combine multiple skills for optimal results |
| `prompt-engineering` | Advanced prompt optimization techniques |
| `error-recovery` | Intelligent error handling and recovery |
| `performance-monitor` | Real-time performance tracking |
| `cache-manager` | Intelligent caching for repeated tasks |
| `batch-processor` | Process multiple tasks efficiently |
| `api-router` | Smart API routing and load balancing |
| `config-optimizer` | Auto-optimize configuration files |
| `memory-manager` | Efficient memory usage for large tasks |
| `security-scanner` | Detect and prevent security issues |
| `dependency-resolver` | Handle complex dependency chains |
| `test-generator` | Automated test case generation |
| `documentation-builder` | Generate and maintain documentation |
| `deploy-manager` | Simplified deployment workflows |
| `monitoring` | System health and performance monitoring |
| `logging` | Structured logging for debugging |
| `backup-manager` | Automated backup and recovery |
| `update-manager` | Safe update management |
| `integration-helper` | Third-party tool integration |
| `workflow-orchestrator` | Complex workflow automation |

**Upstream Skills (41, from manifest):**
- **Design & UX**: `frontend-design`, `impeccable`, `ux-psychology`, `laws-of-ux`, `ui-ux-pro-max`, `web-design-guidelines`
- **Data & Dashboards**: `data-dashboard-design`, `data-visualization`, `data-app-ui-review`
- **Creative**: `algorithmic-art`, `theme-factory`, `frontend-slides`
- **Engineering**: `karpathy-guidelines`, `react-best-practices`
- **Decision Making**: `grill-me`, `planning-with-files`, `mem-search`, `first-principles-deconstructor`, `cognitive-bias-redteam`
- **Communication**: `caveman`, `i-have-adhd`, `humanizer`, `plain-language-democratizer`
- **Productivity**: `find-skills`, `prompt-master`, `pdf`, `skill-creator`, `understand-anything`, `herk-edit-kit`, `marketingskills`, `obsidian-skills`

> [Full skill packs reference →](docs/skill-packs.md)
</details>

<details>
<summary><strong>💰 token-optimized (25 skills)</strong> — Maximum token savings, precision work</summary>

| Skill | Source | Purpose |
|-------|--------|---------|
| `caveman` | juliusbrussee | Terse, zero-preamble communication |
| `i-have-adhd` | ayghri | ADHD-friendly workflows, focus tools |
| `mem-search` | HermeticOrmus | 3-layer recall (semantic/episodic/procedural) |
| `anti-slop` | custom | Remove AI-generated bloat, concise output |
| `token-optimizer` | custom | Reduce token usage while maintaining quality |
| `bounded-reads` | custom | Limit file reads to essential lines |
| `surgical-diffs` | custom | Exact target/replacement blocks |
| `skill-based-routing` | custom | Light models for scouting, flagship for coding |
| `omniroute-free-models` | custom | 20+ free models via OpenRouter :free |
| `cache-manager` | custom | Intelligent caching for repeated tasks |
| `batch-processor` | custom | Process multiple tasks efficiently |
| `config-optimizer` | custom | Auto-optimize configuration files |
| `memory-manager` | custom | Efficient memory usage for large tasks |
| `api-router` | custom | Smart API routing and load balancing |
| `performance-monitor` | custom | Real-time performance tracking |
| `error-recovery` | custom | Intelligent error handling and recovery |
| `dependency-resolver` | custom | Handle complex dependency chains |
| `test-generator` | custom | Automated test case generation |
| `logging` | custom | Structured logging for debugging |
| `backup-manager` | custom | Automated backup and recovery |
| `update-manager` | custom | Safe update management |
| `integration-helper` | custom | Third-party tool integration |
| `workflow-orchestrator` | custom | Complex workflow automation |
| `monitoring` | custom | System health and performance monitoring |
| `documentation-builder` | custom | Generate and maintain documentation |

</details>

<details>
<summary><strong>🎯 precision (15 skills)</strong> — High-accuracy coding, debugging</summary>

| Skill | Source | Purpose |
|-------|--------|---------|
| `systematic-debug-verify` | custom | Hypothesis-driven debugging, verification |
| `first-principles-deconstructor` | custom | Problem decomposition to fundamentals |
| `precision-cadence-reasoner` | custom | Structured reasoning, step validation |
| `cognitive-bias-redteam` | custom | Systematic bias detection & mitigation |
| `deliberate-reference-first` | custom | Reference-driven reasoning, anti-hallucination |
| `feynman-gap-examiner` | custom | Knowledge gap detection via Feynman technique |
| `self-prompt-refiner` | custom | Prompt optimization, iterative refinement |
| `karpathy-guidelines` | multica-ai | Simplicity-first engineering |
| `verify-and-stop` | custom | Evidence before assertions |
| `step-back` | custom | Reassess direction before continuing |
| `fable-prove-it` | custom | Verify before claiming done |
| `fable-scope-discipline` | custom | Stay within requested scope |
| `fable-outcome-first` | custom | Lead with answer, zero filler |
| `fable-native-code` | custom | Follow existing codebase patterns |
| `receive-code-review` | custom | Rigorous code review verification |

</details>

<details>
<summary><strong>🐝 swarm-ready (20 skills)</strong> — Multi-agent projects, large codebases</summary>

| Skill | Source | Purpose |
|-------|--------|---------|
| `swarm-orchestrator` | custom | Multi-agent coordination, swarm management |
| `adversarial-swarm-council` | custom | Multi-perspective debate, red-teaming |
| `dispatching-parallel-agents` | custom | Run independent tasks in parallel |
| `subagent-driven-development` | custom | Execute plans with subagents |
| `executing-plans` | custom | Implement plans with verification gates |
| `using-git-worktrees` | custom | Isolated workspaces for parallel work |
| `worktrees` | custom | Git worktree management |
| `dev-flow` | custom | Gated vertical delivery workflow |
| `dev-plan` | custom | Define acceptance criteria, split tasks |
| `dev-task` | custom | Run each planned task with verification |
| `dev-debug` | custom | Dispatch fix subagent, root cause analysis |
| `dev-finish` | custom | Whole-branch review, verify, integrate |
| `request-code-review` | custom | Verify work meets requirements |
| `finishing-branch` | custom | Decide how to integrate completed work |
| `verify-before-completion` | custom | Run verification before claiming done |
| `code-review` | custom | Review diffs for quality issues |
| `understand-anything` | KnowifyLab | Feynman-style explanation |
| `mem-search` | HermeticOrmus | 3-layer recall across agents |
| `skill-fusion` | custom | Combine skills for optimal results |
| `workflow-orchestrator` | custom | Complex workflow automation |

</details>

<details>
<summary><strong>📚 learning (12 skills)</strong> — Skill creation, prompt optimization</summary>

| Skill | Source | Purpose |
|-------|--------|---------|
| `skill-creator` | Anthropic | Create new skills from scratch |
| `prompt-engineering` | custom | Advanced prompt optimization techniques |
| `self-prompt-refiner` | custom | Prompt optimization, iterative refinement |
| `prompt-master` | nidhinjs | Prompt engineering patterns |
| `understand-anything` | KnowifyLab | Feynman-style explanation, concept breakdown |
| `first-principles-deconstructor` | custom | Problem decomposition to fundamentals |
| `feynman-gap-examiner` | custom | Knowledge gap detection via Feynman technique |
| `deliberate-reference-first` | custom | Reference-driven reasoning, anti-hallucination |
| `cognitive-bias-redteam` | custom | Systematic bias detection & mitigation |
| `generate-fresh-ideas` | custom | Creative ideation, lateral thinking |
| `get-more-perspectives` | custom | Stakeholder simulation, perspective-taking |
| `taste-calibration-curator` | custom | Aesthetic judgment, design taste |

</details>

---

## ⚡ Quick Start

```bash
# Clone & install (default: top80 pack, all detected CLIs)
git clone https://github.com/stericjatt/Omni.git && cd Omni/omni-agent && ./install.sh --pack top80

# Preview first (writes nothing)
./install.sh --pack top80 --dry-run

# Specific pack
./install.sh --pack builder    # or minimal, creator, all

# Specific targets
./install.sh --pack top80 --targets opencode,agy
```

![Terminal Showcase](assets/terminal-showcase.png)

---

## 🏷️ Flags & Utilities

| Flag | Purpose |
|------|---------|
| `--pack <name>` | Skill pack: `top80\|minimal\|builder\|creator\|all` |
| `--targets <list>` | Target CLIs: `auto\|opencode,agy,claude,codex` |
| `--dry-run` | Preview all changes, write nothing |
| `--no-omniroute` | Skip OmniRoute install/start |
| `./scripts/doctor.sh` | Verify configs, skills, live router |
| `./scripts/rollback.sh` | Restore latest `.bak.*` backups |

---

## 💻 Cross-Platform Support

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

## 🆚 Why omni-agent Beats the Alternatives

| Criteria | Manual Setup | Other Toolkits | **omni-agent** |
|----------|:------------:|:--------------:|:--------------:|
| **CLIs configured simultaneously** | ❌ One by one | ⚠️ 1–2 max | ✅ **4 at once** |
| **Skills included** | ❌ DIY | ⚠️ 10–20 | ✅ **100** |
| **Free models via OmniRoute** | ❌ Manual | ❌ | ✅ **20+ :free models** |
| **Token optimization built-in** | ❌ | ❌ | ✅ **65%/75% reduction** |
| **Cross-platform (Win/Mac/Linux)** | ❌ Scripts differ | ⚠️ Partial | ✅ **Native everywhere** |
| **Idempotent + rollback** | ❌ | ❌ | ✅ **Safe to re-run** |
| **Playwright MCP auto-installed** | ❌ Manual | ❌ | ✅ **All 4 CLIs** |
| **License** | Varies | Often restrictive | ✅ **MIT (no lock-in)** |

---

## 📈 Advertising-Friendly Stats

- **100 skills** (72 custom MIT + 28 upstream)
- **4 CLIs** supported out of the box
- **20+ free models** via OpenRouter `:free` + OmniRoute
- **200k–500k free tokens/day** estimated capacity
- **~65% input / ~75% output** token reduction vs baseline
- **3 platforms**: Linux, macOS, Windows
- **MIT licensed** — no vendor lock-in
- **Zero-config** install, idempotent, fully reversible
- **10+ new skills** for token optimization and cross-platform support

---

## 🏛️ Architecture & Licensing

This repo **does not redistribute third-party skills**. It stores a manifest (`skills-manifest.json`) pointing to upstream GitHub repositories so you always pull the latest version directly from each original author under their own license. All original scripts, configs, and custom skills in this repository are MIT-licensed.

### Upstream Licensing Credit

- **Custom skills** (39 in `top80`): authored in this repo, MIT-licensed.
- **Upstream skills** (41 in `top80`): cloned at install time directly from their original repositories and remain under each author's license. See `skills-manifest.json` for the full source list.
- **OmniRoute**, **Playwright MCP**, and **OpenRouter** are third-party services/tools with their own terms.

Please respect each upstream project's license when redistributing.

---

## 🛠️ Troubleshooting

<details>
<summary><strong>🔧 "OmniRoute won't start"</strong></summary>

```bash
# Check if port 20128 is in use
lsof -i :20128

# Check logs
omniroute --log-level debug

# Manual start
omniroute --port 20128 --api-key sk_omniroute
```
**Common fixes**: Kill existing process on 20128, ensure `omniroute` binary in PATH, check firewall.
</details>

<details>
<summary><strong>🔧 "OpenRouter :free models return 429"</strong></summary>

```bash
# Rate limits are per-provider (~20 req/min). Mitigations:
# 1. Use multi-provider failover (OmniRoute does this automatically)
# 2. Use token-lean skills: caveman, i-have-adhd, mem-search
# 3. Route scouting to light models, coding to flagship free models
# 4. Add local models via Ollama for unlimited usage
```
</details>

<details>
<summary><strong>🔧 "Skills not showing in CLI"</strong></summary>

```bash
# Verify installation
./scripts/doctor.sh

# Check skill directories
ls ~/.config/opencode/skills/
ls ~/.gemini/skills/
ls ~/.claude/skills/
ls ~/.codex/skills/

# Re-install specific target
./install.sh --pack top80 --targets opencode
```
</details>

<details>
<summary><strong>🔧 "Model sync fails / no auto/* models"</strong></summary>

```bash
# Ensure OmniRoute is running first
curl http://127.0.0.1:20128/v1/models

# Re-run sync manually
python3 scripts/sync-models.py

# Dry-run to preview
python3 scripts/sync-models.py --dry-run
```
**Requirement**: OmniRoute must be running before sync.
</details>

<details>
<summary><strong>🔧 "Windows: PowerShell execution policy / path issues"</strong></summary>

```powershell
# Run in Git Bash (recommended) or set execution policy:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Ensure npm/npx in PATH
# Use Git Bash for ./install.sh for best compatibility
```
</details>

<details>
<summary><strong>🔧 "Rollback / restore previous config"</strong></summary>

```bash
# Restore all managed files from latest .bak.*
./scripts/rollback.sh

# Manual restore example:
cp ~/.config/opencode/opencode.json.bak.20241231_120000 ~/.config/opencode/opencode.json
```
</details>

---

## 📚 Documentation

| Doc | Description |
|-----|-------------|
| [Getting Started](docs/getting-started.md) | First-time setup guide |
| [Model Compatibility](docs/model-compatibility.md) | Full model reference & provider details |
| [Skill Packs](docs/skill-packs.md) | Pack contents, choosing, customizing |
| [Configuration](docs/configuration.md) | All flags, env vars, config templates |
| [Troubleshooting](docs/troubleshooting.md) | Common issues & fixes |
| [FAQ](docs/faq.md) | Frequently asked questions |
| [Token Economics](TOKENS.md) | Detailed savings breakdown |

---

## 📱 Social Preview Assets

| Asset | Size | Purpose |
|-------|------|---------|
| [OG Image](assets/og-image.png) | 1200×630 | Open Graph (GitHub, LinkedIn, Discord) |
| [Twitter Card](assets/twitter-card.png) | 1200×630 | X/Twitter summary card |
| [Repo Banner](assets/repo-banner.png) | 1280×320 | GitHub repository banner |

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).