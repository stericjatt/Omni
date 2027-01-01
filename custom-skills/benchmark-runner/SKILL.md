---
name: benchmark-runner
description: "Runs controlled model benchmarks with consistent prompts, measures latency/quality/cost, outputs comparison reports"
---
# `benchmark-runner`

**Cluster:** Model Evaluation & Optimization  
**Status:** Enabled (core packs: precision, swarm-ready)

## When It Triggers
- `benchmark-model` command or alias invoked
- Model comparison requested in swarm workflows
- Before/after router changes to verify quality
- Periodic free-tier model health checks

## Benchmark Methodology

### Test Categories
| Category | Prompts | Metrics |
|----------|---------|---------|
| Code Generation | 10 diverse tasks (algo, API, refactor) | Pass@1, compile rate, style score |
| Reasoning | 5 multi-step logic puzzles | Accuracy, steps to solution |
| Instruction Following | 8 constraint-heavy prompts | Constraint adherence % |
| Token Efficiency | 5 verbose→concise rewrites | Compression ratio, info retention |
| Tool Use | 5 function-calling scenarios | Correct calls, param accuracy |

### Execution Protocol
1. **Warm-up**: 3 discarded runs per model (cold start mitigation)
2. **Measured**: 5 runs per prompt, median reported
3. **Controls**: Same temperature (0.2), same max_tokens, same system prompt
4. **Isolation**: Each model in fresh context, no cross-contamination

### Output Format
```json
{
  "model": "provider/model-id",
  "timestamp": "2026-01-15T10:30:00Z",
  "results": {
    "code_generation": {"pass_at_1": 0.82, "compile_rate": 0.94, "avg_latency_ms": 1240},
    "reasoning": {"accuracy": 0.76, "avg_steps": 4.2},
    "instruction_following": {"adherence": 0.89},
    "token_efficiency": {"compression": 0.68, "retention": 0.91},
    "tool_use": {"correct_calls": 0.88, "param_accuracy": 0.92}
  },
  "cost_estimate_usd": 0.0034,
  "free_tier_eligible": true
}
```

## Free-Tier Optimization
- Uses only `:free` models on OpenRouter / OmniRoute
- Caches results 24h to avoid re-running
- Parallelizes across models (max 3 concurrent)
- Stops early if model hits rate limit (marks `rate_limited: true`)

## Integration
- **Swarm**: Called by `swarm-coordinator` for model selection
- **Model Router**: Feeds `model-router` scoring database
- **CI**: Runs nightly on `benchmark-swarm.yaml` workflow

## Connected Nodes
[[model-router]] | [[swarm-coordinator]] | [[cost-tracker]] | [[precision-enforcer]] | [[token-optimizer]]