---
name: prompt-refiner
description: "Improves prompts iteratively - clarifies intent, adds context, optimizes for target model, measures effectiveness"
---
# `prompt-refiner`

**Cluster:** Prompt Engineering & Optimization  
**Status:** Enabled (core packs: learning, precision, token-optimized)

## When It Triggers
- User invokes `/prompt "rough instruction"`
- Model output quality below threshold
- New task type encountered (no prior pattern)
- User asks "make this prompt better"

## Refinement Pipeline

### Stage 1: Clarification
- Extract implicit assumptions
- Identify missing constraints
- Surface ambiguity (options vs requirements)
- Output: Structured brief with [Required, Optional, Context]

### Stage 2: Model-Specific Optimization
| Model Family | Optimizations |
|--------------|---------------|
| Gemini | Structured prompts, few-shot examples, thinking budget |
| GPT-4/4o | System prompt separation, JSON mode, function calling hints |
| Claude | XML tags, long context handling, constitutional hints |
| DeepSeek | Reasoning tokens, step-by-step, verification prompts |
| Qwen | Code-focused, tool calling format, Chinese/English balance |

### Stage 3: Token Optimization
- Apply `compact-communicator` rules
- Remove redundant context
- Use references vs inline content
- Target: <2000 tokens for typical tasks

### Stage 4: Effectiveness Measurement
```json
{
  "original_prompt": "...",
  "refined_prompt": "...",
  "metrics": {
    "token_reduction": 0.45,
    "quality_delta": +0.12,
    "latency_delta": -0.3,
    "user_satisfaction": 0.9
  }
}
```

## Learning Integration
- Successful refinements → `learning-loop` pattern library
- Failed refinements → negative examples
- Per-model prompt templates → `model-router` context

## User Interaction
```
/prompt "write a function to parse csv"
→ Refined: "Write a Python function parse_csv(path: Path) -> List[Dict[str, str]] 
   that handles: quoted fields, escaped quotes, variable columns, empty lines.
   Return type-hinted code with docstring. No external deps. Tests included."
```

## Connected Nodes
[[learning-loop]] | [[model-router]] | [[compact-communicator]] | [[precision-enforcer]] | [[self-prompt-refiner]]