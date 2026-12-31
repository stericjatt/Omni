---
name: token-optimizer
description: "Context compression, summarization, deduplication - reduces token usage while preserving critical information"
---
# `token-optimizer`

**Cluster:** Token Reduction & Efficiency  
**Status:** Enabled (core pack: token-optimized)

## When It Triggers
- Context window approaching limits
- Large codebases, long conversations, or verbose outputs
- Before delegating to subagents or running expensive operations
- When user asks to "reduce tokens" or "compress context"

## Core Mechanism
1. **Deduplication**: Remove redundant information across messages/files
2. **Summarization**: Replace verbose sections with dense summaries (key decisions, file paths, error lines)
3. **Symbolic References**: Replace full file contents with `file://` links + line ranges
4. **Selective Reading**: Use `rg -n` / symbol search first, read only targeted ranges
5. **Bounded Output**: Cap verbose logs (`head`/`tail`/`--stat`), preserve only errors + exit status
6. **Context Pruning**: Drop completed sub-tasks, keep only current goal + open blockers

## Token Budget Rules
- Target: ≤40% of context window for working context
- Reserve 60% for model reasoning + tool outputs
- Hard cap: 100k tokens per conversation turn (configurable)

## Connected Nodes
[[compact-communicator]] | [[cost-tracker]] | [[context-architect]] | [[model-router]] | [[prompt-refiner]]