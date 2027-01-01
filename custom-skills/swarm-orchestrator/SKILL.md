---
name: swarm-orchestrator
description: Use to run coordinated agent swarms with roles, shared state, progress tracking, and result synthesis.
---

# Swarm Orchestrator Skill

Run coordinated agent swarms for complex multi-agent tasks. This skill provides patterns for spawning worker swarms, assigning specialized roles, monitoring progress, and synthesizing results.

## When to Use

- Complex tasks requiring multiple specialized perspectives (code review, architecture, testing, docs)
- Parallel research across multiple domains
- Large codebase analysis with division of labor
- Benchmarking across models/configurations
- Any task benefiting from "many eyes" or parallel execution

## Core Concepts

### Swarm Architecture

```
┌─────────────────────────────────────┐
│         Swarm Coordinator           │
│  (plans, delegates, synthesizes)    │
└──────────────┬──────────────────────┘
               │
    ┌──────────┼──────────┐
    ▼          ▼          ▼
┌───────┐  ┌───────┐  ┌───────┐
│Worker │  │Worker │  │Worker │
│  A    │  │  B    │  │  C    │
│(role) │  │(role) │  │(role) │
└───┬───┘  └───┬───┘  └───┬───┘
    │          │          │
    └──────────┼──────────┘
               ▼
        ┌─────────────┐
        │  Results    │
        │ Aggregator  │
        └─────────────┘
```

### Worker Specialization Strategies

| Strategy | Use Case | Example Roles |
|----------|----------|---------------|
| **Horizontal** | Same task, different inputs | File reviewers for different modules |
| **Vertical** | Pipeline stages | Planner → Implementer → Reviewer → Tester |
| **Perspective** | Different lenses | Security, Performance, UX, Architecture |
| **Model Diversity** | Different models | Opus for architecture, Sonnet for coding, Haiku for docs |
| **Adversarial** | Red team / critique | Proposer, Critic, Synthesizer |

## Delegation Patterns

### 1. Parallel Fan-Out (Map-Reduce)

```yaml
# workflows/code-review-swarm.yaml
name: code-review-swarm
type: parallel
max_parallel: 4
workers:
  - name: security-reviewer
    model: opus
    role: security-auditor
    brief: |
      Review code for security vulnerabilities. Focus on:
      - Injection flaws (SQL, command, path)
      - Authentication/authorization bypasses
      - Sensitive data exposure
      - Cryptographic weaknesses
  - name: performance-reviewer
    model: sonnet
    role: performance-engineer
    brief: |
      Review for performance issues. Focus on:
      - Algorithmic complexity
      - Database query patterns
      - Memory allocations
      - Caching opportunities
  - name: architecture-reviewer
    model: opus
    role: software-architect
    brief: |
      Review architectural decisions. Focus on:
      - Separation of concerns
      - Coupling/cohesion
      - Extensibility
      - Technical debt
  - name: maintainability-reviewer
    model: sonnet
    role: senior-engineer
    brief: |
      Review for maintainability. Focus on:
      - Code clarity and naming
      - Test coverage gaps
      - Documentation needs
      - Refactoring opportunities
tasks:
  - id: review-auth
    name: Review auth module
    description: Review src/auth/** for all perspectives
  - id: review-api
    name: Review API layer
    description: Review src/api/** for all perspectives
  - id: review-db
    name: Review data layer
    description: Review src/db/** for all perspectives
```

### 2. Pipeline (Sequential Stages)

```yaml
# workflows/feature-dev-swarm.yaml
name: feature-dev-swarm
type: pipeline
workers:
  - name: planner
    model: opus
    role: tech-lead
    brief: Create detailed implementation plan with acceptance criteria
  - name: implementer
    model: sonnet
    role: senior-engineer
    brief: Implement the feature per plan, write tests
  - name: reviewer
    model: opus
    role: code-reviewer
    brief: Review implementation against plan, suggest improvements
  - name: tester
    model: sonnet
    role: qa-engineer
    brief: Write integration tests, verify edge cases
stages:
  - name: planning
    worker: planner
    task: Create implementation plan for: {feature_description}
  - name: implementation
    worker: implementer
    task: Implement per plan, output diff
  - name: review
    worker: reviewer
    task: Review implementation, output feedback
  - name: testing
    worker: tester
    task: Write tests, verify all pass
```

### 3. Phased (Parallel Groups, Sequential Phases)

```yaml
# workflows/research-swarm.yaml
name: research-swarm
type: phase
workers:
  - name: researcher-1
    model: sonnet
    role: researcher
    brief: Research {topic} from technical perspective
  - name: researcher-2
    model: sonnet
    role: researcher
    brief: Research {topic} from business/product perspective
  - name: researcher-3
    model: sonnet
    role: researcher
    brief: Research {topic} from competitive landscape
  - name: synthesizer
    model: opus
    role: analyst
    brief: Synthesize all research into actionable insights
phases:
  - name: parallel-research
    tasks:
      - worker: researcher-1
        task: Technical deep-dive on {topic}
      - worker: researcher-2
        task: Business impact analysis of {topic}
      - worker: researcher-3
        task: Competitive landscape for {topic}
  - name: synthesis
    tasks:
      - worker: synthesizer
        task: Synthesize all research into report with recommendations
```

### 4. Adversarial Swarm (Propose-Critique-Synthesize)

```yaml
# workflows/architecture-decision-swarm.yaml
name: architecture-decision-swarm
type: phase
workers:
  - name: proposer
    model: opus
    role: architect
    brief: Propose the best architecture for {problem}
  - name: critic-1
    model: sonnet
    role: devil's-advocate
    brief: Find flaws, risks, and alternatives to the proposal
  - name: critic-2
    model: sonnet
    role: risk-analyst
    brief: Identify operational risks, scaling limits, failure modes
  - name: synthesizer
    model: opus
    role: decision-maker
    brief: Weigh all input, make final recommendation with rationale
phases:
  - name: proposal
    tasks:
      - worker: proposer
        task: Propose architecture for {problem} with trade-offs
  - name: critique
    tasks:
      - worker: critic-1
        task: Critique proposal, find flaws and alternatives
      - worker: critic-2
        task: Analyze operational risks of proposal
  - name: decision
    tasks:
      - worker: synthesizer
        task: Make final decision with rationale
```

## Running Swarms

### From CLI

```bash
# Run a swarm workflow
python scripts/swarm_orchestrator.py workflows/code-review-swarm.yaml \
  --output results.json \
  --format markdown

# With live dashboard
python scripts/swarm_orchestrator.py workflows/feature-dev-swarm.yaml \
  --dashboard
```

### From Python

```python
from scripts.swarm_orchestrator import (
    SwarmOrchestrator, SwarmConfig, Worker, Task, create_swarm_from_config
)

# Option 1: From config file
orchestrator = create_swarm_from_config("workflows/code-review-swarm.yaml")
orchestrator.set_progress_callback(lambda e: print(f"[Progress] {e}"))
orchestrator.start()
results = orchestrator.run_workflow(workflow_def)
orchestrator.export_results("results.json")
orchestrator.stop()

# Option 2: Programmatic
config = SwarmConfig(
    name="my-swarm",
    workers=[
        Worker(name="worker-1", model="opus", role="analyst", brief="Analyze X"),
        Worker(name="worker-2", model="sonnet", role="engineer", brief="Implement Y"),
    ],
    max_parallel=2
)
orchestrator = SwarmOrchestrator(config)
# ... add tasks, run workflow
```

## Result Synthesis Methods

| Method | Description | Best For |
|--------|-------------|----------|
| `merge` | Combine all dict results | Parallel analysis with complementary outputs |
| `list` | Collect all results as list | Independent parallel tasks |
| `first_success` | Return first non-error result | Fallback/redundancy patterns |
| `custom` | Provide aggregation function | Complex synthesis logic |

```python
# Custom aggregation
def synthesize_reviews(results):
    all_findings = []
    for r in results.values():
        if r["result"] and "findings" in r["result"]:
            all_findings.extend(r["result"]["findings"])
    # Deduplicate by file+line
    unique = {}
    for f in all_findings:
        key = (f["file"], f["line"])
        if key not in unique or f["severity"] > unique[key]["severity"]:
            unique[key] = f
    return {"findings": list(unique.values())}

orchestrator.result_aggregator.aggregate = synthesize_reviews
```

## Monitoring & Debugging

### Live Dashboard

```python
from scripts.terminal_dashboard import create_swarm_dashboard

dashboard = create_swarm_dashboard(orchestrator)
dashboard.start(refresh_rate=1.0)  # Updates every second

# ... run swarm ...

dashboard.stop()  # Shows final state
```

### Message Board Inspection

```python
# Read messages between workers
messages = orchestrator.message_board.read("worker-1")
for msg in messages:
    print(f"From {msg['from']}: {msg['content']}")

# Broadcast to all
orchestrator.message_board.broadcast("coordinator", {"type": "shutdown"})
```

### Worker Logs

Each worker writes to `.swarm/logs/{worker_name}.log`:
- Task assignments
- Progress updates
- Errors and retries
- Tool calls and outputs

## Best Practices

### 1. Write Effective Briefs

**Good brief:**
```
You are a security auditor reviewing the authentication module.
Focus on: JWT token validation, password hashing, session management.
Output format: JSON with fields: file, line, severity, issue, recommendation.
Skip: Style issues, naming conventions (handled by other reviewers).
```

**Bad brief:**
```
Review the auth code for problems.
```

### 2. Right-Size Your Swarm

- **2-3 workers**: Quick validation, simple parallel tasks
- **4-6 workers**: Standard code review, multi-perspective analysis
- **7+ workers**: Large codebase audits, comprehensive research (diminishing returns)

### 3. Handle Failures Gracefully

```python
# In your workflow, handle partial failures
results = orchestrator.run_workflow(workflow)
successful = {k: v for k, v in results.items() if v["error"] is None}
failed = {k: v for k, v in results.items() if v["error"] is not None}

if failed:
    print(f"{len(failed)} tasks failed, {len(successful)} succeeded")
    # Decide: retry failed, proceed with partial, or abort
```

### 4. Use Worktree Isolation

For code modification swarms, give each worker its own git worktree:

```yaml
workers:
  - name: implementer-1
    workspace: branch  # Creates isolated worktree
    fork_from: main
  - name: implementer-2
    workspace: branch
    fork_from: main
```

### 5. Set Timeouts

```yaml
# In swarm config
timeout: 1800  # 30 minutes max per task
max_parallel: 4  # Limit concurrent workers
```

## Integration with Other Skills

- **subagent-delegation**: For inline delegation within a worker's task
- **large-project-workflow**: For managing swarm work across git worktrees
- **verification-before-completion**: Each worker verifies its own output
- **requesting-code-review**: Swarm workers can request review of their work

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Workers stuck waiting | Check task dependencies, ensure preceding tasks completed |
| Message board not syncing | Verify file permissions on `.swarm/board`, check disk space |
| Results not aggregating | Check `.swarm/results/` for JSON files, verify task IDs match |
| Dashboard not updating | Ensure `set_progress_callback` is set, check terminal size |
| Cross-CLI issues | Use absolute paths for message board, ensure shared filesystem |

## Example: Complete Code Review Swarm

```bash
# 1. Create workflow config
cat > workflows/my-code-review.yaml << 'EOF'
name: my-code-review
type: parallel
max_parallel: 3
workers:
  - name: security
    model: opus
    role: security-auditor
    brief: |
      Security review of PR #123. Check auth, input validation, secrets.
      Output: {findings: [{file, line, severity, issue, fix}]}
  - name: performance
    model: sonnet
    role: perf-engineer
    brief: |
      Performance review of PR #123. Check queries, loops, memory.
      Output: {findings: [{file, line, impact, issue, suggestion}]}
  - name: architecture
    model: opus
    role: architect
    brief: |
      Architecture review of PR #123. Check patterns, coupling, debt.
      Output: {findings: [{file, line, category, issue, recommendation}]}
tasks:
  - id: review-pr
    name: Review PR #123
    description: Full review of changes in PR #123
EOF

# 2. Run with dashboard
python scripts/swarm_orchestrator.py workflows/my-code-review.yaml \
  --output review-results.json --format markdown

# 3. View synthesized results
cat review-results.json | jq '.findings | group_by(.severity) | map({severity: .[0].severity, count: length})'
```