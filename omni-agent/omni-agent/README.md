# omni-agent

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Skills: 80](https://img.shields.io/badge/skills-80-brightgreen)](https://github.com/stericjatt/Omni)
[![Targets: 4 CLIs](https://img.shields.io/badge/targets-opencode%20%7C%20agy%20%7C%20claude%20%7C%20codex-blue)](https://github.com/stericjatt/Omni)

> **One command. Zero touch.** Automatically set up **OpenCode**, **Antigravity (AGY)**, **Claude Code**, and **Codex CLI** with curated GitHub skills, Playwright MCP, **OmniRoute**, free **OpenRouter `:free` models**, and a token-lean execution loop — without editing a single config file by hand.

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

## What `./install.sh` Does

1. **Detects installed CLIs** (`opencode`, `agy`, `claude`, `codex`).
2. **Installs & starts OmniRoute** (`npm install -g omniroute` if missing, waits for `http://127.0.0.1:20128/v1/models`).
3. **Wires free models non-destructively** (timestamped `.bak.*` backups first):
   - **OpenCode (`~/.config/opencode/opencode.json`):** merges `omniroute` + `openrouter` (`openrouter/free`, `z-ai/glm-5.3:free`, `recursive/flint-v1.1:free`, `prime-intellect/intellect-4:free`, `particle-ai/particle-1:free`, `cohere/north-mini-code:free`, `scaledown/toolcall:free`) + **Playwright MCP**.
   - **AGY (`~/.gemini/config/config.json` & `mcp_config.json`):** configures OmniRoute gateway + **Playwright MCP**.
   - **Claude Code (`~/.claude/settings.json`, `CLAUDE.md`, `skills/`):** auto-wires OmniRoute (`ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN`), installs shared rules + 80 skills, registers Playwright MCP via `claude mcp add` when the `claude` CLI is present.
   - **Codex CLI (`~/.codex/`):** installs shared rules + 80 skills.
4. **Installs your chosen skill pack** (`minimal`, `builder`, `creator`, or `all`) from upstream GitHub repos + custom MIT skills.
5. **Syncs & smoke-tests live models** via `scripts/sync-models.py`, automatically picking a working `auto/*` combo as default.
6. **Runs `scripts/doctor.sh`** to verify every JSON file, skill folder, and live endpoint.

---

## Honest Expectations on "Free Tokens"

Provider rate limits are real and **cannot** be bypassed. Instead, this kit maximizes your effective free capacity by combining:

- **Multi-provider failover:** Route across OmniRoute local combos, OpenRouter `:free` models (set `OPENROUTER_API_KEY` from https://openrouter.ai/keys for the extra free tier), Groq, Google AI Studio, or local models.
- **Token-lean execution rules:** Bounded reads, surgical diffs, `caveman` terse output, and 3-layer `mem-search` recall.
- **Role separation:** Fast/light models for scouting and compaction, flagship free coding models (`z-ai/glm-5.3:free`, `recursive/flint-v1.1:free`) for implementation.

> [!NOTE]
> **Rate-limit note:** OpenRouter `:free` models are throttled per provider (commonly 20 requests/minute and daily caps). OmniRoute failover rotates providers, but sustained heavy use will hit ceilings — plan bulk work in batches and use local models when available.

---

## Skill Packs

| Pack | Best For | What It Installs |
| --- | --- | --- |
| `top80` *(default)* | Top 80 highest-impact skills | **22** bundled custom skills (first-principles, bias red-team, Feynman tutor, systematic debugging, decision journal, taste calibration, …) + **58** top upstream skills (design, UX psychology, dashboards, Karpathy, caveman, ADHD, planning-with-files, mem-search, React, Obsidian, slides, humanizer, marketing) |
| `minimal` | Fast, zero-bloat setup | `frontend-design`, `impeccable`, `ux-psychology`, `laws-of-ux`, `karpathy-guidelines`, `caveman`, `i-have-adhd`, `find-skills`, `unslop` |
| `builder` | Full-stack apps & dashboards | `minimal` + `grill-me`, `planning-with-files`, `mem-search`, `data-dashboard-design`, `data-visualization`, `data-app-ui-review`, `understand-anything`, `prompt-master`, `pdf`, `skill-creator` |
| `creator` | Content, marketing, slides & video | Design + `humanizer`, `marketingskills` (incl. `copywriting`), `frontend-slides`, `algorithmic-art`, `theme-factory`, `herk-edit-kit`, `obsidian-skills` |
| `all` | Everything | Full manifest |

---

## Flags & Utilities

- `./install.sh --pack minimal|builder|creator|all`
- `./install.sh --targets auto|opencode,agy,claude,codex`
- `./install.sh --dry-run` — preview everything without writing files
- `./install.sh --no-omniroute` — skip auto-installing/starting OmniRoute
- `./scripts/doctor.sh` — verify configs, skills, and live router health
- `./scripts/rollback.sh` — restore latest timestamped `.bak.*` config backups

---

## Troubleshooting

| Symptom | Cause / Fix |
| --- | --- |
| `No target agent directories detected.` | None of `opencode`/`agy`/`claude`/`codex` CLIs or config dirs found. Install a CLI first, or force targets: `./install.sh --targets opencode,agy`. |
| OmniRoute never goes live | Check `/tmp/omniroute.log`; verify `npm` is available; try `--no-omniroute` and start the router manually. |
| `Invalid pack 'X'` | Pack name must be one of `top80`, `minimal`, `builder`, `creator`, `all`. |
| Skills missing after install | Re-run `./install.sh --pack top80`; check `./scripts/doctor.sh` output for clone failures. |
| JSON validation errors | Restore from backups: `./scripts/rollback.sh`, then re-run install. |
| Rate-limit / 429 errors | Expected on free tiers — see the rate-limit note above; reduce concurrency or switch to local models. |

---

## Rollback

Every config write is preceded by a timestamped backup (`<file>.bak.<YYYYMMDD_HHMMSS>`). To restore the most recent backup of all managed files:

```bash
./scripts/rollback.sh
```

Managed files restored:
- `~/.config/opencode/opencode.json` and `AGENTS.md`
- `~/.gemini/config/config.json`, `AGENTS.md`, `mcp_config.json`
- `~/.claude/settings.json` and `CLAUDE.md`

> [!CAUTION]
> `rollback.sh` copies backups back over current files. If you made manual edits after install, back them up first.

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
