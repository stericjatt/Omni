---
id: context-optimizer
name: Context Optimizer
description: Intelligently compress, prioritize, and manage LLM context windows. Token budgeting, relevance scoring, auto-summarization, and dynamic context assembly for maximum signal.
category: performance
tags: [context, tokens, optimization, compression, budget, llm]
version: 1.0.0
author: Omni Team
license: MIT
---

# Context Optimizer

Maximize LLM context efficiency with intelligent compression, relevance scoring, token budgeting, and dynamic context assembly. Works across all agents.

## Features

- **Token budgeting**: Set max tokens per request, auto-trims low-relevance content
- **Relevance scoring**: Ranks context items (files, history, docs) by task relevance using embeddings
- **Auto-summarization**: Compresses long histories, large files, verbose outputs to key points
- **Dynamic assembly**: Builds optimal context per request: specs + relevant code + recent decisions
- **Deduplication**: Removes redundant info across files, history, and injected context
- **Priority tiers**: Critical (always), High (task-relevant), Medium (background), Low (trim first)
- **Cross-agent**: Works with opencode, agy, claude, codex, cursor, gemini context systems
- **Visualization**: TUI shows token usage, what was included/trimmed, relevance scores
- **Cost tracking**: Estimates $ per request, warns at thresholds

## Installation

```bash
omni-agent skill install context-optimizer
omni-agent context-optimizer enable --budget 128k
```

## Commands

| Command | Description |
|---------|-------------|
| `context-optimizer analyze` | Analyze current context usage |
| `context-optimizer optimize` | Build optimized context for current task |
| `context-optimizer budget <tokens>` | Set token budget |
| `context-optimizer score <file>` | Score file relevance to current task |
| `context-optimizer summarize <file>` | Generate concise summary |
| `context-optimizer dedup` | Find and remove duplicate context |
| `context-optimizer profile` | Show token usage by category |
| `context-optimizer config` | Configure tiers, budgets, models |

## Configuration

```json
{
  "contextOptimizer": {
    "defaultBudget": 100000,
    "maxBudget": 200000,
    "tiers": {
      "critical": { "weight": 1.0, "maxTokens": 20000 },
      "high": { "weight": 0.7, "maxTokens": 40000 },
      "medium": { "weight": 0.4, "maxTokens": 30000 },
      "low": { "weight": 0.1, "maxTokens": 10000 }
    },
    "summarizeThreshold": 5000,
    "dedupThreshold": 0.85,
    "embeddingModel": "text-embedding-3-small",
    "trackCost": true,
    "costAlertThreshold": 0.50
  }
}
```

## Context Assembly Pipeline

```
1. Collect: specs, code, history, docs, rules, skills
2. Score: Embed each item, rank by task similarity
3. Budget: Allocate tokens per tier, respect maxBudget
4. Trim: Summarize/trim low-tier items to fit budget
5. Dedupe: Remove near-duplicate content (sim > 0.85)
6. Assemble: Ordered context with source citations
7. Inject: Pass to agent with metadata
```

## Competitor Parity

- **AI Agent Skills**: Token optimization skill → we add scoring, tiers, visualization
- **Universal Agentic Setup**: Skill router for token-thrifty routing → we add full context pipeline
- **Plexus**: Context management in desktop → we add TUI + cross-agent
- **Refract**: Context in role packs → we make it dynamic and queryable