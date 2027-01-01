---
name: subagent-delegation
description: Use to decide when to delegate to subagents, write clear briefs, verify results, and reconcile outputs.
---

# Subagent Delegation Skill

Effective patterns for delegating work to subagents. Covers when to delegate vs inline, brief writing templates, verification checklists, and result reconciliation.

## When to Delegate vs Inline

### Delegate When:

| Criterion | Example |
|-----------|---------|
| **Independent subtask** | Research API options while you design data model |
| **Specialized expertise needed** | Security audit, performance profiling, accessibility review |
| **Large scope** | "Review all 50 files in this module" → 5 subagents × 10 files |
| **Parallelizable** | Run tests, lint, type-check simultaneously |
| **Different model optimal** | Use Haiku for formatting, Opus for architecture |
| **Isolation required** | Risky refactor in separate worktree |
| **Long-running** | "Monitor this build for 30 minutes" |

### Inline When:

| Criterion | Example |
|-----------|---------|
| **Tight coupling** | Next step depends on exact output of previous |
| **Small scope** | Single file edit, quick lookup |
| **Context-heavy** | Requires deep knowledge of current conversation |
| **Iterative** | Rapid feedback loops (TDD: test → code → test) |
| **Decision needed** | You must choose between options before proceeding |

### Decision Flowchart

```
Task received
    │
    ▼
Is it independent? ────No────► Do inline
    │
   Yes
    │
    ▼
Can it run in parallel? ────No────► Do inline (or pipeline)
    │
   Yes
    │
    ▼
Does it need specialized role? ──Yes──► Delegate to specialist subagent
    │
   No
    │
    ▼
Is it large (>10 min)? ──Yes──► Delegate to parallel workers
    │
   No
    │
    ▼
Delegate or inline (either fine)
```

## Brief Writing Templates

### Template 1: Research Task

```markdown
# Research Brief: {topic}

## Objective
{One-sentence goal: what decision will this inform?}

## Questions to Answer
1. {Specific question 1}
2. {Specific question 2}
3. {Specific question 3}

## Sources to Check
- [ ] Official docs: {URLs}
- [ ] GitHub: {repos/issues}
- [ ] Blogs/articles: {keywords}
- [ ] Prior art: {internal docs}

## Output Format
{JSON/Markdown/table - be specific}

## Constraints
- Time limit: {X minutes}
- Focus: {what to include/exclude}
- Model: {recommended model}

## Success Criteria
- [ ] All questions answered with citations
- [ ] Trade-offs clearly laid out
- [ ] Recommendation with rationale
```

### Template 2: Code Task

```markdown
# Implementation Brief: {feature/fix}

## Context
{2-3 sentences: what exists, what's changing, why}

## Acceptance Criteria
- [ ] {Testable criterion 1}
- [ ] {Testable criterion 2}
- [ ] {Testable criterion 3}

## Technical Approach
{High-level: new files, modified files, patterns to follow}

## Files to Modify
- `path/to/file1.ts` - {what changes}
- `path/to/file2.ts` - {what changes}

## Testing Requirements
- Unit tests for: {functions}
- Integration test: {scenario}
- Edge cases: {list}

## Do NOT
- {Explicit exclusions to prevent scope creep}

## Output
- Git diff / changed files
- Test results
- Brief summary of changes
```

### Template 3: Review Task

```markdown
# Review Brief: {target}

## Scope
{Files, PR number, or component to review}

## Perspective
{security / performance / architecture / maintainability / accessibility}

## Checklist
- [ ] {Specific check 1}
- [ ] {Specific check 2}
- [ ] {Specific check 3}

## Output Format
```json
{
  "findings": [
    {"file": "", "line": 0, "severity": "high|med|low", "issue": "", "fix": ""}
  ],
  "summary": "Overall assessment",
  "approved": true/false
}
```

## Severity Guide
- **High**: Security vuln, data loss, crash
- **Medium**: Perf regression, maintainability risk, bug risk
- **Low**: Style, minor optimization, docs
```

### Template 4: Analysis Task

```markdown
# Analysis Brief: {subject}

## Goal
{What insight/decision will this enable?}

## Data Sources
- {Log files, metrics, code paths, user feedback}

## Analysis Methods
- {Quantitative: metrics, stats}
- {Qualitative: patterns, themes}
- {Comparative: vs baseline, vs competitors}

## Expected Output
- Key findings (3-5 bullets)
- Supporting evidence (charts, quotes, numbers)
- Recommendations (prioritized)
- Confidence level
```

## Delegation Patterns

### Pattern 1: Fire-and-Forget (Async)

```python
# Launch subagent, continue other work
subagent = invoke_subagent(
    type="research",
    role="API Researcher",
    prompt=research_brief
)
# Do other work...
result = wait_for_subagent(subagent)  # Block when needed
```

### Pattern 2: Sync with Checkpoint

```python
# Delegate, wait for intermediate result
subagent = invoke_subagent(type="implementer", prompt=brief)
plan = wait_for_message(subagent, "plan_ready")
if not approve_plan(plan):
    send_message(subagent, "revise: " + feedback)
    plan = wait_for_message(subagent, "plan_ready")

result = wait_for_completion(subagent)
```

### Pattern 3: Parallel Fan-Out

```python
# Delegate same task to multiple agents with different inputs
tasks = [{"file": f} for f in changed_files]
subagents = [
    invoke_subagent(type="reviewer", prompt=review_brief + f"\nFile: {t['file']}")
    for t in tasks
]
results = wait_for_all(subagents)
aggregated = aggregate_reviews(results)
```

### Pattern 4: Pipeline with Handoff

```python
# Stage 1: Planner
planner = invoke_subagent(type="planner", prompt=planning_brief)
plan = wait_for_completion(planner)

# Stage 2: Implementer (receives plan)
implementer = invoke_subagent(type="implementer", prompt=impl_brief + f"\nPlan: {plan}")
impl_result = wait_for_completion(implementer)

# Stage 3: Reviewer (receives implementation)
reviewer = invoke_subagent(type="reviewer", prompt=review_brief + f"\nCode: {impl_result}")
review = wait_for_completion(reviewer)
```

## Verification Checklists

### Pre-Delegation Checklist

- [ ] **Brief is self-contained**: No external context needed
- [ ] **Acceptance criteria are testable**: Can verify without human judgment
- [ ] **Scope is bounded**: Clear "do not" list prevents scope creep
- [ ] **Output format specified**: JSON, diff, markdown, etc.
- [ ] **Model selected appropriately**: Match complexity to model capability
- [ ] **Workspace configured**: `inherit` / `share` / `branch` as needed
- [ ] **Timeout set**: Prevent runaway agents

### Post-Completion Checklist

- [ ] **Output matches format**: Parse successfully
- [ ] **All acceptance criteria met**: Check each explicitly
- [ ] **No hallucinated files/paths**: Verify references exist
- [ ] **Tests pass**: Run any specified tests
- [ ] **Edge cases handled**: Check error paths, empty states
- [ ] **Documentation updated**: If specified in brief

### Reconciliation Checklist (Multi-Agent)

- [ ] **Consistent terminology**: Agents use same names for concepts
- [ ] **No contradictory findings**: Cross-check overlapping areas
- [ ] **Deduplicated results**: Merge duplicate issues
- [ ] **Priority aligned**: Severity ratings consistent
- [ ] **Gaps identified**: Areas no agent covered

## Result Reconciliation

### Merging Parallel Results

```python
def merge_reviews(results: List[Dict]) -> Dict:
    """Merge multiple review results, deduplicate by file+line."""
    all_findings = []
    for r in results:
        if r.get("findings"):
            all_findings.extend(r["findings"])
    
    # Deduplicate: keep highest severity
    by_location = {}
    for f in all_findings:
        key = (f["file"], f.get("line", 0))
        severity_rank = {"high": 3, "medium": 2, "low": 1}
        if key not in by_location or \
           severity_rank.get(f["severity"], 0) > severity_rank.get(by_location[key]["severity"], 0):
            by_location[key] = f
    
    return {
        "findings": list(by_location.values()),
        "summary": f"Merged {len(results)} reviews, {len(by_location)} unique findings",
        "by_severity": {
            "high": sum(1 for f in by_location.values() if f["severity"] == "high"),
            "medium": sum(1 for f in by_location.values() if f["severity"] == "medium"),
            "low": sum(1 for f in by_location.values() if f["severity"] == "low"),
        }
    }
```

### Resolving Conflicts

```python
def resolve_conflicts(results: List[Dict]) -> Dict:
    """Find and flag contradictory findings."""
    conflicts = []
    by_topic = {}
    
    for i, r in enumerate(results):
        for finding in r.get("findings", []):
            topic = finding.get("topic", finding.get("file", "general"))
            if topic not in by_topic:
                by_topic[topic] = []
            by_topic[topic].append((i, finding))
    
    for topic, findings in by_topic.items():
        if len(findings) > 1:
            # Check for contradictory recommendations
            recs = [f[1].get("recommendation", "") for f in findings]
            if len(set(recs)) > 1:
                conflicts.append({
                    "topic": topic,
                    "agents": [f[0] for f in findings],
                    "recommendations": recs
                })
    
    return {"conflicts": conflicts, "resolved": merge_reviews(results)}
```

### Synthesis Pattern

```python
def synthesize(results: List[Dict], synthesis_prompt: str) -> Dict:
    """Use a synthesizer agent to combine results."""
    synthesizer = invoke_subagent(
        type="analyst",
        prompt=synthesis_prompt + f"\n\nResults to synthesize:\n{json.dumps(results, indent=2)}"
    )
    return wait_for_completion(synthesizer)
```

## Common Pitfalls

| Pitfall | Symptom | Fix |
|---------|---------|-----|
| **Vague brief** | Agent does wrong thing, asks many questions | Use templates, be specific |
| **No output format** | Unparseable response, wrong structure | Specify exact JSON schema |
| **Missing "do not"** | Scope creep, wasted time | Explicit exclusions in brief |
| **Wrong model** | Too slow (Opus for formatting) or too dumb (Haiku for arch) | Match model to task complexity |
| **No verification** | Broken code merged | Always run tests/checks after |
| **Shared state confusion** | Agents overwrite each other | Use `workspace: branch` for isolation |
| **No timeout** | Agent spins forever | Set `timeout` in invoke_subagent |

## Model Selection Guide

| Task Type | Recommended Model | Reason |
|-----------|-------------------|--------|
| Architecture/Design | Opus | Complex reasoning, trade-offs |
| Implementation | Sonnet | Good code, reasonable speed |
| Research/Summary | Sonnet | Balanced |
| Formatting/Linting | Haiku | Fast, cheap, follows patterns |
| Test Generation | Sonnet | Needs code understanding |
| Security Review | Opus | Deep reasoning required |
| Simple Lookup | Haiku | Fast, sufficient |
| Synthesis | Opus | Weighing conflicting inputs |

## Integration with Swarm Orchestrator

```python
from scripts.swarm_orchestrator import SwarmOrchestrator, Worker, Task

# Swarm workers ARE subagents - use same patterns
orchestrator = SwarmOrchestrator(config)

# Each worker gets a brief (like subagent prompt)
worker = Worker(
    name="security-reviewer",
    model="opus",
    role="security-auditor",
    brief=SECURITY_REVIEW_BRIEF  # Use template above
)

# Swarm handles: spawning, monitoring, message board, aggregation
orchestrator.add_worker(worker)
orchestrator.add_task(Task(...))
results = orchestrator.run_workflow(workflow)
```

## Quick Reference Card

```
DELEGATE WHEN:
☐ Independent  ☐ Parallelizable  ☐ Specialized  ☐ Large  ☐ Isolated

BRIEF MUST HAVE:
☐ Objective  ☐ Acceptance criteria  ☐ Output format  ☐ Constraints  ☐ Do NOT list

VERIFY AFTER:
☐ Format valid  ☐ Criteria met  ☐ Tests pass  ☐ No hallucinations  ☐ Edge cases

RECONCILE:
☐ Deduplicate  ☐ Check conflicts  ☐ Align severity  ☐ Identify gaps
```