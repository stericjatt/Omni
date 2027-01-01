# Configuration Reference

## Install Script Flags

```bash
./install.sh [OPTIONS]
```

| Flag | Values | Default | Description |
|------|--------|---------|-------------|
| `--pack` | `top80`, `minimal`, `builder`, `creator`, `all`, `token-optimized`, `precision`, `swarm-ready`, `learning`, `vibecoder` | `top80` | Skill pack to install |
| `--targets` | `auto`, `opencode,agy,claude,codex` | `auto` | Target CLIs (comma-separated) |
| `--no-omniroute` | — | disabled | Skip OmniRoute auto-install/start |
| `--dry-run` | — | disabled | Preview changes without writing files |
| `--swarm` | — | disabled | Also install the swarm orchestrator |
| `--dashboard` | — | disabled | Also install the terminal dashboard |
| `--team-config` | — | disabled | Install the `team-config-sync` skill |
| `--desktop-dashboard` | — | disabled | Install the `desktop-dashboard` skill |
| `--parallel N` | integer | `8` | Max parallel git clones |
| `--cache-dir DIR` | path | `~/.cache/omni-agent` | Git clone cache folder |
| `--no-cache` | — | disabled | Ignore the clone cache, always clone fresh |
| `-h`, `--help` | — | — | Show help |

### Examples

```bash
# Minimal pack for fast setup
./install.sh --pack minimal

# Force specific targets
./install.sh --pack builder --targets opencode,agy

# Skip OmniRoute (use your own router)
./install.sh --no-omniroute

# Preview all changes
./install.sh --pack all --dry-run
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `OMNIROUTE_BASE_URL` | `http://127.0.0.1:20128` | OmniRoute base URL |
| `OMNIROUTE_API_KEY` | `sk_omniroute` | API key for OmniRoute (added to shell profile) |
| `OPENROUTER_API_KEY` | — | Your OpenRouter key for `:free` models (get at openrouter.ai/keys) |
| `OMNIROUTE_SKIP_INSTALL` | — | Set to `1` to skip automatic npm install/start of OmniRoute |
| `OMNI_AGENT_CACHE` | `~/.cache/omni-agent` | Git clone cache folder |

The installer adds `OMNIROUTE_API_KEY` to `~/.bashrc` and `~/.zshrc` if not already present.

## Skill Packs Configuration

Defined in `skills-manifest.json`:

```json
{
  "packs": {
    "minimal": [...],
    "builder": [...],
    "creator": [...],
    "all": [...],
    "top80": [...],
    "token-optimized": [...],
    "precision": [...],
    "swarm-ready": [...],
    "learning": [...],
    "vibecoder": [...]
  },
  "top80_max_upstream_skills": 18
}
```

- **`top80`**: 82 custom MIT skills + 18 upstream skills = 100 total (capped)
- **`minimal`**: 9 core design/psychology skills
- **`builder`**: 23 skills (minimal + full-stack/dashboard/data)
- **`creator`**: 15 skills (design + content/marketing/creative)
- **`all`**: 48 skills (core toolkit)
- **`token-optimized`**: 13 skills (token efficiency, cost control)
- **`precision`**: 10 skills (precision, verification, debugging)
- **`swarm-ready`**: 10 skills (swarm orchestration, multi-agent)
- **`learning`**: 10 skills (learning, skill building)
- **`vibecoder`**: 100 skills (full vibecoder stack)

## OpenCode Configuration (`~/.config/opencode/opencode.json`)

The installer merges this template (`configs/opencode.template.json`):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "omniroute/auto/llama",
  "provider": {
    "omniroute": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "OmniRoute (Local Router)",
      "options": {
        "baseURL": "http://127.0.0.1:20128/v1",
        "apiKey": "{env:OMNIROUTE_API_KEY}"
      },
      "models": {
        "auto/llama": { "name": "Auto Llama", "limit": { "context": 128000, "output": 16384 } },
        "auto/glm": { "name": "Auto GLM (Coding)", "limit": { "context": 1000000, "output": 65536 } },
        "auto/gemini": { "name": "Auto Gemini", "limit": { "context": 1000000, "output": 65536 } }
      }
    },
    "openrouter": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "OpenRouter (Free Tier)",
      "options": {
        "baseURL": "https://openrouter.ai/api/v1",
        "apiKey": "{env:OPENROUTER_API_KEY}"
      },
      "models": {
        "openrouter/free": { "name": "OpenRouter Free Auto-Router", "limit": { "context": 200000, "output": 32768 } },
        "z-ai/glm-5.3:free": { "name": "GLM 5.3 (Free, 1M Coding/Agent)", "limit": { "context": 1000000, "output": 65536 } },
        ...
      }
    }
  },
  "mcp": {
    "playwright": {
      "type": "local",
      "command": ["npx", "-y", "@playwright/mcp@latest"],
      "enabled": true
    }
  }
}
```

### Merging Behavior

- Existing providers are preserved; new providers (`omniroute`, `openrouter`) are added
- Existing models under a provider are preserved; new models are added
- `model` field is set to `omniroute/auto/llama` if not already customized
- Playwright MCP is added if missing

## AGY Configuration

### `~/.gemini/config/config.json`

```json
{
  "gateway": {
    "enabled": true,
    "url": "http://127.0.0.1:20128",
    "apiKey": "sk_omniroute",
    "wireProtocol": "openai"
  },
  "models": {
    "defaultModelId": "auto/llama",
    "list": [
      { "modelId": "gemini-2.5-pro", "displayName": "Gemini 2.5 Pro", ... },
      { "modelId": "auto/llama", "displayName": "Auto Llama", ... }
    ]
  }
}
```

### `~/.gemini/config/mcp_config.json`

```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    }
  }
}
```

### Model Sync Behavior (`scripts/sync-models.py`)

- Fetches live models from `OMNIROUTE_BASE_URL/v1/models`
- Smoke-tests all `auto/*` combos (capped at 14)
- Updates AGY `models.list` with verified working models only
- Preserves native Google models (non-`auto/*` entries)
- Sets `defaultModelId` to first working combo

## Claude Code Configuration

### `~/.claude/settings.json`

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://127.0.0.1:20128",
    "ANTHROPIC_AUTH_TOKEN": "sk_omniroute"
  }
}
```

### Playwright MCP Registration

If `claude` CLI is present, runs:
```bash
claude mcp add playwright npx -- -y @playwright/mcp@latest
```

### `CLAUDE.md`

Copied from `configs/AGENTS.md` (Frontier Execution Loop rules).

## Codex CLI Configuration

### `~/.codex/AGENTS.md`

Copied from `configs/AGENTS.md`.

## Custom Skills

Located in `custom-skills/` (82 skills, MIT-licensed). Each is a directory with `SKILL.md`.

Installed to each target's skills directory:
- `~/.config/opencode/skills/<skill-name>`
- `~/.gemini/skills/<skill-name>`
- `~/.claude/skills/<skill-name>`
- `~/.codex/skills/<skill-name>`

## Upstream Skills

Cloned from GitHub at install time per `skills-manifest.json`. Each entry defines:
- `id`: Unique identifier
- `repo`: GitHub repository URL
- `path`: Path within repo (`auto-skill`, `all-skills`, `all-skills-prefixed:`, or explicit path)
- `name`: Folder name in skills directory
- `alt_path_agy`: Optional AGY-specific path override

## Rollback

Every config write creates a timestamped backup (`.bak.YYYYMMDD_HHMMSS`).

```bash
# Restore all managed files
./scripts/rollback.sh
```

Restored files:
- `~/.config/opencode/opencode.json`, `AGENTS.md`
- `~/.gemini/config/config.json`, `AGENTS.md`, `mcp_config.json`
- `~/.claude/settings.json`, `CLAUDE.md`
- `~/.codex/AGENTS.md`
- `~/.bashrc`, `~/.zshrc`
- Skills directories (`~/.config/opencode/skills`, etc.)
