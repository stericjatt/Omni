---
name: precision-enforcer
description: "Forces concrete outputs, bans vague language - ensures AI responses are specific, measurable, and actionable"
---
# `precision-enforcer`

**Cluster:** Quality & Anti-Slop  
**Status:** Enabled (core pack: precision)

## When It Triggers
- Before final output to user
- When responses contain hedging, filler, or vague claims
- Code reviews, plans, estimates, or any deliverable
- User asks for "concrete", "specific", "measurable" output

## Banned Patterns (Auto-Reject)
- "It depends" without specifying on what
- "Generally", "typically", "usually", "often" without data
- "Best practice" without citing source or rationale
- "Consider doing X" without saying *why* or *when*
- Lists of 3+ items without prioritization
- "Comprehensive", "holistic", "robust", "seamless" (marketing fluff)
- "Let me know if you want me to..." - just present options

## Required Patterns
- **Lead with answer** on line 1 (per `caveman`)
- **Exact identifiers**: file paths, line numbers, function names, error codes
- **Quantified claims**: "reduces latency by 40ms (p99)", not "improves performance"
- **Falsifiable criteria**: "test passes when X", not "should work"
- **Options over recommendations**: "A: pros/cons, B: pros/cons — choose based on Y"

## Enforcement
- Run as pre-output validator
- Rewrite violations in-place before showing user
- Log violation count per session for calibration

## Connected Nodes
[[anti-slop]] | [[verification-gate]] | [[compact-communicator]] | [[output-validator]] | [[karpathy-guidelines]]