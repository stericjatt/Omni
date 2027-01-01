---
name: subagent-orchestrator
description: Use to plan work, delegate independent tasks to subagents, review output, and integrate results with verification gates.
---

# subagent-orchestrator

**Summary:** Orchestrates subagent-driven development — plans work, delegates to specialized subagents, reviews their output, and integrates results with verification gates.

## When to Use
- Multi-step implementation plans with independent tasks
- When you want to split work between main session and subagents
- Tasks involving screenshots, bulk reading, test runs, web research, or mechanical edits
- Long-lived engineering work that benefits from fresh context per task

## Core Workflow
1. **Plan** — Define tasks with clear acceptance criteria (use `dev-plan`)
2. **Delegate** — Launch subagents with `invoke_subagent`, each gets fresh context
3. **Review** — Fresh reviewer subagent validates each task output
4. **Verify** — Main agent runs fresh verification before next task
5. **Integrate** — Merge/commit after all tasks pass

## Subagent Types
| Type | Use For |
|------|---------|
| `builder` | Implementation, coding, config changes |
| `tester` | Test execution, validation, finding regressions |
| `research` | Codebase exploration, web search, doc reading |
| `reviewer` | Code review, quality check, diff analysis |

## Delegation Best Practices
- **Brief clearly**: Scope, acceptance criteria, files to touch, constraints
- **One task per subagent**: Vertical slice, not horizontal layer
- **Fresh reviewer**: Different subagent reviews than implements
- **Stop at gates**: Don't continue until verification passes
- **Evidence required**: Subagent must return command output, not claims

## Example Brief
```markdown
## Task: Implement sync-agents.py dry-run
**Scope**: scripts/sync-agents.py only
**Acceptance**: 
- python3 -m py_compile scripts/sync-agents.py passes
- ./scripts/sync-agents.py --dry-run outputs 6 agent configs
- No syntax errors
**Constraints**: No network calls, stdlib only, idempotent
**Files**: scripts/sync-agents.py, skills-manifest.json, configs/AGENTS.md
```