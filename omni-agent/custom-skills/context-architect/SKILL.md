---
name: context-architect
description: "Optimizes context windows - prioritizes relevant files, compresses history, manages token budgets across turns"
---
# `context-architect`

**Cluster:** Token Optimization & Context Management  
**Status:** Enabled (core packs: token-optimized, swarm-ready)

## When It Triggers
- Context usage >70% of model limit
- New task starts with existing conversation history
- Subagent delegation (brief context preparation)
- User invokes `/compact` or similar

## Context Optimization Strategies

### 1. Relevance Scoring
```
Score = 0.4 * recency + 0.3 * semantic_similarity + 0.2 * token_density + 0.1 * user_explicit_ref
```
- Files edited in last 5 turns: +40%
- Files matching current task keywords: +30%
- High information/token ratio: +20%
- User explicitly referenced: +10%

### 2. Compression Techniques
| Technique | Token Savings | Fidelity |
|-----------|---------------|----------|
| Summarize old turns | 70-85% | High (key decisions preserved) |
| Extract file diffs only | 60-80% | High (code changes intact) |
| Drop verbose tool output | 40-60% | Medium (errors kept) |
| Collapse repeated patterns | 30-50% | High |

### 3. Token Budget Allocation
```
Total Budget = Model Limit * 0.85 (safety margin)
Reserved:    15% for response generation
Working:     70% for context (code, history, docs)
Buffer:      15% for unexpected growth
```

### 4. Subagent Context Preparation
- Extract only: task spec, relevant file paths, key constraints, acceptance criteria
- Max 8k tokens per subagent brief
- Include: "Do not re-read these files: [list]" to prevent duplication

## Integration
- **cost-tracker**: Provides real-time token pressure signal
- **compact-communicator**: Compresses assistant responses
- **swarm-coordinator**: Prepares worker contexts
- **learning-loop**: Learns which context patterns predict success

## Metrics
- Context utilization % (target 60-80%)
- Re-read rate (target <10% of files)
- Subagent context size (target <8k tokens)
- Task success vs context size correlation

## Connected Nodes
[[token-optimizer]] | [[cost-tracker]] | [[compact-communicator]] | [[swarm-coordinator]] | [[learning-loop]]