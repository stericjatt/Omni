---
name: compact-communicator
description: "Enforces terse, high-signal communication - strips filler, collapses lists, leads with answer"
---
# `compact-communicator`

**Cluster:** Token Optimization & Quality  
**Status:** Enabled (core packs: token-optimized, minimal)

## When It Triggers
- Every assistant response (post-generation filter)
- User explicitly requests "brief" or "concise"
- Token budget warning from `cost-tracker`

## Compression Rules

### Structural Compression
| Pattern | Action | Example |
|---------|--------|---------|
| Lists >3 items | Top 2 + "N others" | "A, B, and 3 others" |
| Multi-paragraph intro | Single sentence | "Here's the fix:" → "Fix:" |
| Redundant transitions | Remove | "Furthermore, additionally" → "" |
| "In order to" | → "to" | "In order to fix" → "To fix" |

### Content Compression
- **Lead with answer** on line 1 (per `fable-outcome-first`)
- **State confidence explicitly**: "80% confident" vs "might work"
- **Delete performative**: "Great question!", "Here's a comprehensive analysis"
- **Inline single-use refs**: `[1]` → link directly
- **Collapse code explanations**: 5-line comment → 1-line summary

### Token Budget Modes
| Mode | Target | Use Case |
|------|--------|----------|
| `normal` | 100% | Default |
| `brief` | 60% | User asked for short |
| `critical` | 30% | Near context limit |
| `telegram` | 160 chars | SMS/notification |

## Auto-Application
1. Detect response length vs context window
2. Apply mode based on `cost-tracker` pressure
3. Preserve: code blocks, file paths, exact commands, numbers
4. Never compress: user's original question, error messages, test output

## Metrics
- **Compression ratio**: output_tokens / input_tokens (target <0.4 for brief)
- **Info retention**: Human eval on compressed vs original (target >90%)
- **User satisfaction**: Explicit "too brief" feedback rate (<5%)

## Connected Nodes
[[token-optimizer]] | [[anti-slop]] | [[cost-tracker]] | [[precision-enforcer]] | [[fable-outcome-first]]