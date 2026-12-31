# Model Compatibility Reference

## Overview

omni-agent configures multiple model providers through OmniRoute (local router) and direct OpenRouter integration. This document details supported models, their capabilities, and compatibility notes.

## Model Providers

### 1. OmniRoute (Local Router)

**Base URL**: `http://127.0.0.1:20128/v1`  
**Authentication**: `OMNIROUTE_API_KEY` (default: `sk_omniroute`)

OmniRoute automatically routes requests to available local/remote models. The `auto/*` combos are dynamically discovered at runtime via `/v1/models`.

#### Auto Combos (Discovered at Runtime)

| Model ID | Description | Typical Context | Output Tokens |
|----------|-------------|-----------------|---------------|
| `auto/llama` | Auto-routed Llama models | 128K | 16K |
| `auto/glm` | Auto-routed GLM (coding-optimized) | 1M | 64K |
| `auto/gemini` | Auto-routed Google models | 1M | 64K |

> **Note**: Actual models behind `auto/*` combos depend on what OmniRoute discovers. Run `scripts/sync-models.py` to refresh and test.

#### Verified Working Models

After running `scripts/sync-models.py`, only verified working `auto/*` combos are added to configs. The script:
1. Fetches all models from `/v1/models`
2. Filters for `auto/*` IDs
3. Smoke-tests each with a simple completion
4. Caps at 14 verified models
5. Sets first working as default

### 2. OpenRouter (Free Tier)

**Base URL**: `https://openrouter.ai/api/v1`  
**Authentication**: `OPENROUTER_API_KEY` (get at openrouter.ai/keys)

#### Free Models Configured

| Model ID | Name | Context | Output | Best For |
|----------|------|---------|--------|----------|
| `openrouter/free` | OpenRouter Free Auto-Router | 200K | 32K | General purpose, auto-failover |
| `z-ai/glm-5.3:free` | GLM 5.3 (Free) | 1M | 64K | **Coding, agentic tasks** |
| `recursive/flint-v1.1:free` | Flint v1.1 (Free) | 262K | 64K | Agentic coding |
| `prime-intellect/intellect-4:free` | INTELLECT-4 (Free) | 1M | 64K | Reasoning, long context |
| `particle-ai/particle-1:free` | Particle-1 (Free) | 1M | 64K | Vision, multimodal |
| `cohere/north-mini-code:free` | Cohere North Mini Code (Free) | 256K | 32K | Code generation |
| `scaledown/toolcall:free` | ScaleDown Toolcall (Free) | 1M | 64K | Tool calling, agents |

#### Rate Limits

⚠️ **Important**: OpenRouter `:free` models have strict rate limits:
- **Per-provider limits**: Typically 20 requests/minute
- **Daily caps**: Varies by provider
- **No bypass**: These are provider-enforced, not OmniRoute limits

**Mitigation Strategies**:
1. **Multi-provider failover**: OmniRoute rotates providers automatically
2. **Token-lean execution**: Use `caveman`/`i-have-adhd` rules for terse output
3. **Role separation**: Light models for scouting, flagship free models for implementation
4. **Local models**: Use Ollama/local when available for unlimited usage

### 3. Native AGY Models (Preserved)

AGY's native Google models are preserved during sync:

| Model ID | Display Name | Provider |
|----------|--------------|----------|
| `gemini-2.5-pro` | Gemini 2.5 Pro | Google AI |
| `gemini-2.5-flash` | Gemini 2.5 Flash | Google AI |
| `gemini-2.0-flash` | Gemini 2.0 Flash | Google AI |

These are **never** overwritten by `sync-models.py`.

## Model Selection Strategy

### For Different Tasks

| Task | Recommended Model |
|------|-------------------|
| Quick questions, scouting | `auto/llama`, `openrouter/free` |
| Complex coding | `auto/glm`, `z-ai/glm-5.3:free`, `recursive/flint-v1.1:free` |
| Long-context reasoning | `auto/gemini`, `prime-intellect/intellect-4:free` |
| Vision/multimodal | `particle-ai/particle-1:free` |
| Tool calling/agents | `scaledown/toolcall:free` |
| Code generation | `cohere/north-mini-code:free` |

### Fallback Chain

When a model fails, the system falls back through:
1. Next `auto/*` combo (OmniRoute handles this)
2. OpenRouter free models (configured in OpenCode)
3. Native Google models (AGY only)
4. Local models (if Ollama/other configured)

## Configuration Per Target

### OpenCode (`opencode.json`)

Both OmniRoute and OpenRouter providers configured. Models listed under each provider.

```json
"provider": {
  "omniroute": { "models": { "auto/llama": ..., "auto/glm": ... } },
  "openrouter": { "models": { "openrouter/free": ..., "z-ai/glm-5.3:free": ... } }
}
```

**Default model**: `omniroute/auto/llama` (or first verified working after sync)

### AGY (`config.json`)

OmniRoute gateway + merged model list (native Google + verified OmniRoute models).

```json
"gateway": { "enabled": true, "url": "http://127.0.0.1:20128", ... },
"models": {
  "defaultModelId": "auto/llama",
  "list": [
    { "modelId": "gemini-2.5-pro", ... },  // Native (preserved)
    { "modelId": "auto/llama", ... }        // Synced (verified only)
  ]
}
```

### Claude Code

Uses `ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN` pointing to OmniRoute. Models resolved by OmniRoute.

### Codex CLI

Uses `AGENTS.md` rules only. Model selection depends on Codex's own configuration.

## Syncing Models Manually

```bash
# Re-fetch and test models from OmniRoute
python3 scripts/sync-models.py

# Dry run (preview only)
python3 scripts/sync-models.py --dry-run
```

### What `sync-models.py` Does

1. **Fetches** `GET /v1/models` from `OMNIROUTE_URL`
2. **Filters** for `auto/*` model IDs
3. **Smoke-tests** each with `POST /v1/chat/completions` (max 14)
4. **Updates** OpenCode `provider.omniroute.models` with all raw models
5. **Updates** AGY `models.list` with native + verified only
6. **Sets** `defaultModelId` to first working combo

## Adding Custom Models

### OpenCode

Edit `~/.config/opencode/opencode.json`:

```json
"provider": {
  "my-provider": {
    "npm": "@ai-sdk/openai-compatible",
    "name": "My Provider",
    "options": { "baseURL": "http://localhost:11434/v1", "apiKey": "ollama" },
    "models": {
      "my-model": { "name": "My Model", "limit": { "context": 128000, "output": 4096 } }
    }
  }
}
```

### AGY

Edit `~/.gemini/config/config.json`:

```json
"models": {
  "list": [
    { "modelId": "my-model", "displayName": "My Model", "maxTokens": 128000, "maxOutputTokens": 4096 }
  ]
}
```

## Known Limitations

| Limitation | Impact | Workaround |
|------------|--------|------------|
| OpenRouter free rate limits | 429 errors under load | Batch work, use local models |
| OmniRoute model discovery | Requires router running | Start `omniroute` before sync |
| `auto/*` model stability | May change between restarts | Re-run `sync-models.py` |
| No streaming in sync test | Basic completion only | Manual test for streaming |
| AGY native model preservation | Non-auto models never synced | Manually add if needed |

## Testing Model Compatibility

```bash
# Test OmniRoute model
curl -X POST http://127.0.0.1:20128/v1/chat/completions \
  -H "Authorization: Bearer sk_omniroute" \
  -H "Content-Type: application/json" \
  -d '{"model":"auto/llama","messages":[{"role":"user","content":"Say OK"}],"max_tokens":16}'

# Test OpenRouter model (requires API key)
curl -X POST https://openrouter.ai/api/v1/chat/completions \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"z-ai/glm-5.3:free","messages":[{"role":"user","content":"Say OK"}],"max_tokens":16}'

# List available models
curl http://127.0.0.1:20128/v1/models | jq .
```

## Resources

- **OmniRoute**: https://github.com/omniroute/omniroute
- **OpenRouter Models**: https://openrouter.ai/models
- **OpenRouter Free Tier**: https://openrouter.ai/free
- **AGY Configuration**: https://github.com/google/antigravity