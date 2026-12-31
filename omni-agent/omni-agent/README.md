# omni-agent

One-command, zero-touch installer that automatically sets up **OpenCode**, **Antigravity (AGY)**, **Claude Code**, and **Codex CLI** with curated GitHub skills, Playwright MCP, **OmniRoute**, free **OpenRouter `:free` models**, and a token-lean execution loop — without manually editing config files.

## One-Line Install
```bash
git clone https://github.com/stericjatt/Omni.git && cd Omni/omni-agent && ./install.sh --pack top80
```

Preview safely first (writes nothing):
```bash
./install.sh --pack top80 --dry-run
```

## What `./install.sh` Automatically Does For You
1. **Detects installed CLIs** (`opencode`, `agy`, `claude`, `codex`).
2. **Installs & starts OmniRoute** (`npm install -g omniroute` if missing, waits for `http://127.0.0.1:20128/v1/models`).
3. **Wires free models non-destructively** (timestamped `.bak` backups first):
   - **OpenCode (`~/.config/opencode/opencode.json`):** merges `omniroute` + `openrouter` (`openrouter/free`, `z-ai/glm-5.3:free`, `recursive/flint-v1.1:free`, `prime-intellect/intellect-4:free`, `particle-ai/particle-1:free`, `cohere/north-mini-code:free`, `scaledown/toolcall:free`) + **Playwright MCP**.
   - **AGY (`~/.gemini/config/config.json` & `mcp_config.json`):** configures OmniRoute gateway + **Playwright MCP**.
   - **Claude Code (`~/.claude/settings.json`, `CLAUDE.md`, `skills/`):** auto-wires OmniRoute (`ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN`), installs shared rules + 80 skills, and registers Playwright MCP via `claude mcp add` when `claude` CLI is present.
   - **Codex CLI (`~/.codex/`):** installs shared rules + 80 skills.
4. **Installs your chosen skill pack** (`minimal`, `builder`, `creator`, or `all`) from upstream GitHub repos + custom MIT skills.
5. **Syncs & smoke-tests live models** via `scripts/sync-models.py`, automatically picking a working `auto/*` combo as default.
6. **Runs `scripts/doctor.sh`** to verify every JSON file, skill folder, and live endpoint.

## Honest Expectations on "Free Tokens"
Provider rate limits are real and **cannot** be bypassed. Instead, this kit maximizes your effective free capacity by combining:
- **Multi-provider failover:** Route across OmniRoute local combos, OpenRouter `:free` models (set `OPENROUTER_API_KEY` from https://openrouter.ai/keys for the extra free tier), Groq, Google AI Studio, or local models.
- **Token-lean execution rules:** Bounded reads, surgical diffs, `caveman` terse output, and 3-layer `mem-search` recall.
- **Role separation:** Fast/light models for scouting and compaction, flagship free coding models (`z-ai/glm-5.3:free`, `recursive/flint-v1.1:free`) for implementation.

## Skill Packs
| Pack | Best For | What It Installs |
| --- | --- | --- |
| `top80` *(default)* | Top 80 highest-impact skills | **22** bundled custom skills (first-principles, bias red-team, Feynman tutor, systematic debugging, decision journal, taste calibration, etc.) + **58** top upstream skills (design, UX psychology, dashboards, Karpathy, caveman, ADHD, planning-with-files, mem-search, React, Obsidian, slides, humanizer, marketing) |
| `minimal` | Fast, zero-bloat setup | `frontend-design`, `impeccable`, `ux-psychology`, `laws-of-ux`, `karpathy-guidelines`, `caveman`, `i-have-adhd`, `find-skills`, `unslop` |
| `builder` | Full-stack apps & dashboards | `minimal` + `grill-me`, `planning-with-files`, `mem-search`, `data-dashboard-design`, `data-visualization`, `data-app-ui-review`, `understand-anything`, `prompt-master`, `pdf`, `skill-creator` |
| `creator` | Content, marketing, slides & video | Design + `humanizer`, `marketingskills` (incl. `copywriting`), `frontend-slides`, `algorithmic-art`, `theme-factory`, `herk-edit-kit`, `obsidian-skills` |
| `all` | Everything | Full manifest |

## Flags & Utilities
- `./install.sh --pack minimal|builder|creator|all`
- `./install.sh --targets auto|opencode,agy,claude,codex`
- `./install.sh --dry-run` — preview everything without writing files
- `./install.sh --no-omniroute` — skip auto-installing/starting OmniRoute
- `./scripts/doctor.sh` — verify configs, skills, and live router health
- `./scripts/rollback.sh` — restore latest timestamped `.bak.*` config backups

## Architecture & Licensing
This repo **does not redistribute third-party skills**. It stores a manifest (`skills-manifest.json`) pointing to upstream GitHub repositories so you always pull the latest version directly from each original author under their own license. All original scripts, configs, and custom skills in this repository are MIT-licensed.
