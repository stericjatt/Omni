---
name: model-router
description: "Intelligent model selection - routes to best model per task type, cost tier, quality requirement; free-tier first"
---
# `model-router`

**Cluster:** Model Evaluation & Optimization  
**Status:** Enabled (core packs: token-optimized, precision, swarm-ready)

## When It Triggers
- Every model invocation (via wrapper)
- User specifies `@model` hint or leaves auto
- Swarm worker spawns (per-worker model)
- Fallback on rate limit / error

## Routing Logic

### Task Classification → Model Tier
| Task Class | Primary | Fallback | Max Cost |
|------------|---------|----------|----------|
| Code gen (simple) | `gemini-2.0-flash:free` | `qwen2.5-coder:free` | $0 |
| Code gen (complex) | `deepseek-r1:free` | `qwen2.5-coder:free` | $0 |
| Reasoning | `deepseek-r1:free` | `gemini-2.0-flash:free` | $0 |
| Quick Q&A | `gemini-2.0-flash:free` | `llama-3.3-70b:free` | $0 |
| Long context | `gemini-2.0-flash:free` (1M) | `qwen2.5-72b:free` | $0 |
| Tool calling | `gemini-2.0-flash:free` | `qwen2.5-coder:free` | $0 |
| Creative | `gemini-2.0-flash:free` | `llama-3.3-70b:free` | $0 |
| Embedding | `nomic-embed-text:free` | `bge-m3:free` | $0 |

### Scoring Function
```
Score = 0.4 * quality_estimate + 0.3 * cost_efficiency + 0.2 * latency + 0.1 * recency
```
- Quality from `benchmark-runner` historical data
- Cost: free=1.0, cheap=0.5, paid=0.1
- Latency: <1s=1.0, 1-3s=0.7, >3s=0.4
- Recency: success in last 24h boosts 10%

### Free-Tier First Policy
1. Always try free tier models first
2. Only escalate to paid if: quality threshold not met AND user explicitly allows
3. Track `free_tier_exhausted` per provider per day
4. Never silently switch user's working gateway/defaultModelId

## Provider Abstraction
```python
PROVIDERS = {
    "openrouter": {"base_url": "https://openrouter.ai/api/v1", "free_suffix": ":free"},
    "omniroute": {"base_url": "https://api.omniroute.io/v1", "free_suffix": ""},
    "google": {"base_url": "https://generativelanguage.googleapis.com/v1beta", "free_suffix": ""},
    "github": {"base_url": "https://models.inference.ai.azure.com", "free_suffix": ""}
}
```

## Fallback Chain
```
Primary → Retry (2x) → Fallback 1 → Retry → Fallback 2 → User prompt
```
- Max 3 models attempted per request
- Each failure logged to `cost-tracker` with reason
- Circuit breaker: 5 failures in 5min → provider disabled 10min

## Integration
- **benchmark-runner**: Feeds quality scores
- **cost-tracker**: Feeds cost/latency data
- **learning-loop**: Learns task→model mappings
- **swarm-coordinator**: Assigns models per worker role

## Connected Nodes
[[benchmark-runner]] | [[cost-tracker]] | [[learning-loop]] | [[token-optimizer]] | [[swarm-coordinator]]