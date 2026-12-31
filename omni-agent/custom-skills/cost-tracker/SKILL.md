---
name: cost-tracker
description: "Real-time token/cost tracking per model, per session, per project - alerts at thresholds, exports reports"
---
# `cost-tracker`

**Cluster:** Token Optimization & Observability  
**Status:** Enabled (core packs: token-optimized, minimal, precision)

## When It Triggers
- Every model invocation (via wrapper/interceptor)
- Session start/end (summary report)
- User requests `/cost` or `/tokens`
- Threshold crossed (warning/critical)

## Tracking Dimensions

### Per-Invocation
```json
{
  "timestamp": "2026-01-15T10:30:00Z",
  "model": "openrouter/google/gemini-2.0-flash:free",
  "provider": "openrouter",
  "input_tokens": 1240,
  "output_tokens": 560,
  "cached_tokens": 320,
  "cost_usd": 0.0,
  "free_tier": true,
  "latency_ms": 1100,
  "skill_context": ["token-optimizer", "compact-communicator"]
}
```

### Aggregations
| Scope | Retention | Alerts |
|-------|-----------|--------|
| Session | 30 days | >50k tokens, >$0.50 |
| Project | 90 days | >1M tokens, >$10 |
| Model | 90 days | Cost/quality regression |
| Skill | 90 days | ROI per skill |

## Free-Tier Accounting
- **OmniRoute**: 200k tokens/day free (all models)
- **OpenRouter**: 50-200k/day per `:free` model (varies)
- **Google AI Studio**: 1.5M tokens/day (Gemini Flash)
- **GitHub Models**: 150k tokens/day (select models)
- **Tracking**: Separate `free_tokens_used` vs `paid_tokens_used`

## Thresholds & Actions
| Level | Input Tokens | Action |
|-------|--------------|--------|
| Info | 50% of daily free | Log only |
| Warning | 75% of daily free | Suggest compact, switch to cheaper model |
| Critical | 90% of daily free | Auto-enable `compact-communicator:critical`, block non-essential calls |

## Export Formats
- JSONL (per-invocation, for analysis)
- CSV (project summary, for spreadsheets)
- Markdown (session report, human-readable)
- Prometheus metrics (Grafana dashboards)

## Integration
- **model-router**: Feeds cost into routing decisions
- **compact-communicator**: Triggers compression modes
- **token-optimizer**: Validates optimization effectiveness
- **swarm-coordinator**: Aggregates worker costs

## Connected Nodes
[[token-optimizer]] | [[model-router]] | [[compact-communicator]] | [[benchmark-runner]] | [[learning-loop]]