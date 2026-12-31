---
name: anti-slop
description: "Detects/prevents AI slop patterns - lists, hedging, filler, performative agreement, unrequested abstractions"
---
# `anti-slop`

**Cluster:** Quality & Anti-Slop  
**Status:** Enabled (core packs: precision, token-optimized)

## When It Triggers
- Every model response before user sees it
- Code generation, reviews, plans, explanations
- When output feels "AI-generated" vs human-authored

## Slop Detection Patterns

### Structural Slop
- **Forced triads**: "X, Y, and Z" when 1-2 items suffice
- **Not-X-but-Y contrasts**: "Not a bug, but an enhancement" → just say "Enhancement"
- **Staged openers**: "Here's a comprehensive analysis..." → delete, lead with finding
- **One-line closers**: "Let me know if you need anything!" → delete
- **Bold label spam**: `**Step 1:**`, `**Note:**`, `**Important:**` → use inline emphasis sparingly

### Content Slop
- **Hedging**: "might", "could", "potentially", "arguably" → state confidence or drop
- **Performative agreement**: "Great point!", "Excellent question!" → acknowledge substantively or skip
- **Unrequested abstractions**: Creating interfaces/wrappers not asked for
- **Scope creep**: Fixing "nearby" code, adding validation not in requirements
- **AI vocabulary**: "delve", "tapestry", "landscape", "realm", "elevate", "unlock", "leverage"

### Code Slop
- **Comment noise**: "This function does X" above function named `doX()`
- **Try/catch everywhere** without error handling strategy
- **TODO comments** without issue tracker links
- **Defensive validation** on internal APIs
- **Generic types** (`Any`, `object`) when concrete types exist

## Auto-Remediation
1. Strip all banned phrases/patterns
2. Collapse lists >2 items to top 2 + "N others"
3. Replace hedging with confidence % or explicit uncertainty
4. Remove performative filler entirely
5. Inline single-use variables, remove wrapper functions

## Connected Nodes
[[precision-enforcer]] | [[compact-communicator]] | [[karpathy-guidelines]] | [[fable-scope-discipline]] | [[verification-gate]]