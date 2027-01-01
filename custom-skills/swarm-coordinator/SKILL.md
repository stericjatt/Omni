---
name: swarm-coordinator
description: Use to coordinate parallel agents on a shared message board, assign tasks, monitor progress, and aggregate results.
---

# swarm-coordinator

**Summary:** Manages a swarm of agents working on a shared message board — spawns workers, assigns tasks, monitors progress, and aggregates results.

## When to Use
- Running parallel agents on independent tasks (fan-out)
- Complex multi-phase work requiring coordination
- When you need a monitor to detect stalls and unstick the swarm
- Large codebases where work can be split across agents

## Prerequisites
- User explicitly invoked `/swarm` or a skill instructs you to call it
- Active conversation can support swarm (not all environments do)

## Core Actions
| Action | Purpose |
|--------|---------|
| `swarm add` | Spawn a worker with a brief (assignment) |
| `swarm status` | List all workers, models, and states |
| `swarm model` | Switch a worker's model |
| `swarm kill` | Permanently end a worker (land work first!) |
| `swarm title` | Name the swarm for UI |

## Worker Brief Format
Every worker needs a brief that says:
- What it owns (scope)
- What "done" looks like (acceptance criteria)
- Any constraints or dependencies

## Example
```bash
# Spawn a worker for a specific task
swarm add --name "reviewer-1" --brief "Review PR #42 for security issues. Check auth, input validation, secrets. Done = written report with findings."

# Monitor
swarm status

# Switch model if needed
swarm model --name "reviewer-1" --model "pro"
```

## Best Practices
- Keep workers independent (no shared state)
- Use `fork:"coordinator"` for workers that need context
- Kill workers only after their work is landed/merged
- Use `workspace:"share"` for parallel editors, `"branch"` for isolation