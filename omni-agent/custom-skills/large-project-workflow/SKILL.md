---
name: large-project-workflow
description: Use for large multi-file projects that need worktree isolation, vertical slices, integration checkpoints, and safe rollback points.
---

# Large Project Workflow Skill

Patterns for managing large projects with git worktree isolation, vertical slice delivery, integration checkpoints, and rollback strategies.

## When to Use

- Features spanning 10+ files or multiple modules
- Refactors touching core architecture
- Multi-person / multi-agent collaboration
- Projects needing safe rollback points
- Long-running work (days/weeks) requiring checkpoints

## Core Principles

### 1. Worktree Isolation

Each major workstream gets its own git worktree:
```
project/
├── .git/
├── main/              # Main worktree (clean)
├── worktrees/
│   ├── feature-auth/  # Isolated branch for auth
│   ├── feature-api/   # Isolated branch for API
│   └── refactor-db/   # Isolated branch for DB refactor
```

Benefits:
- **No stash conflicts**: Switch contexts instantly
- **Parallel CI**: Each worktree runs tests independently
- **Safe experiments**: Break things without affecting main
- **Clean merges**: Integration is explicit, not accidental

### 2. Vertical Slice Delivery

Deliver working end-to-end slices, not horizontal layers:

```
❌ Horizontal (bad):
  Week 1: All database schemas
  Week 2: All API endpoints
  Week 3: All UI components
  Week 4: Integration (💥 breaks)

✅ Vertical (good):
  Slice 1: User login (DB → API → UI → Tests)
  Slice 2: User profile (DB → API → UI → Tests)
  Slice 3: User settings (DB → API → UI → Tests)
```

Each slice:
- Works end-to-end
- Has tests
- Can ship independently
- Integrates cleanly

### 3. Integration Checkpoints

Regular merge points prevent divergence:

```
Main ─────────────────────────────────────►
  │           │           │           │
  ▼           ▼           ▼           ▼
CP1         CP2         CP3         CP4
│           │           │           │
Feature A ──┤           │           │
            Feature B ──┤           │
                        Feature C ──┤
                                    Feature D
```

**Checkpoint criteria:**
- All tests pass in worktree
- No merge conflicts with main
- Performance benchmarks met
- Code review approved (if applicable)

### 4. Rollback Strategies

| Strategy | When | How |
|----------|------|-----|
| **Worktree abandon** | Feature dead-end | `git worktree remove worktrees/feature-x` |
| **Branch reset** | Bad commits | `git -C worktrees/feature-x reset --hard main` |
| **Cherry-pick revert** | Partial keep | `git -C worktrees/feature-x revert <bad-commit>` |
| **Main revert** | Post-merge issue | `git revert <merge-commit> -m 1` |

## Workflow: Feature Development

### Phase 0: Setup (5 min)

```bash
# 1. Ensure main is clean and current
git checkout main && git pull

# 2. Create worktree for feature
git worktree add ../project-feature-auth feature/auth

# 3. Set up worktree (deps, env, IDE)
cd ../project-feature-auth
npm install  # or equivalent
```

### Phase 1: Plan & Spec (15-30 min)

```markdown
# Feature Spec: {name}

## Problem
{What user problem does this solve?}

## Solution Overview
{High-level approach}

## Acceptance Criteria
- [ ] {Testable criterion 1}
- [ ] {Testable criterion 2}
- [ ] {Testable criterion 3}

## Vertical Slices
1. **Slice 1**: {End-to-end flow} - {files} - {est. time}
2. **Slice 2**: {End-to-end flow} - {files} - {est. time}
3. **Slice 3**: {End-to-end flow} - {files} - {est. time}

## Integration Points
- {API contracts}
- {Database changes}
- {Config changes}
- {Migration needs}

## Rollback Plan
- Worktree: `git worktree remove ../project-feature-auth`
- DB: `migrate down` (if applicable)
- Config: Revert {files}
```

### Phase 2: Implement Slices (Iterative)

For each slice:

```bash
# 1. Start slice in worktree
cd ../project-feature-auth
git checkout -b slice-1-login

# 2. Write failing test first (TDD)
# 3. Implement minimum to pass
# 4. Run all tests (slice + existing)
# 5. Commit with conventional message
git commit -m "feat(auth): add login flow

- Add User model and migration
- Implement POST /auth/login endpoint
- Add login form component
- Tests: unit + integration"

# 6. Checkpoint: merge to feature branch
git checkout feature/auth
git merge slice-1-login --no-ff
git branch -d slice-1-login

# 7. Run full test suite
npm test

# 8. Push for CI / backup
git push origin feature/auth
```

### Phase 3: Integration Checkpoint

```bash
# In worktree
git fetch origin main
git merge origin/main --no-ff  # Resolve conflicts early!

# Run full suite
npm test
npm run lint
npm run typecheck
npm run build

# Performance check (if applicable)
npm run bench

# If all green: tag checkpoint
git tag checkpoint-slice-1-$(date +%Y%m%d)
```

### Phase 4: Final Integration

```bash
# 1. Final sync with main
cd ../project-feature-auth
git fetch origin main
git merge origin/main --no-ff

# 2. Full verification
npm test
npm run lint
npm run typecheck
npm run build
npm run e2e  # if exists

# 3. Create PR from feature branch
gh pr create --base main --head feature/auth \
  --title "feat(auth): complete authentication system" \
  --body-file ../feature-spec.md

# 4. After merge: cleanup
cd ../project-main
git worktree remove ../project-feature-auth
git branch -d feature/auth
```

## Workflow: Large Refactor

### Strangler Fig Pattern

```
┌─────────────────────────────────────┐
│         Legacy System               │
│  ┌─────────┐  ┌─────────┐          │
│  │ Module A│  │ Module B│  ...     │
│  └────┬────┘  └────┬────┘          │
│       │            │               │
│       ▼            ▼               │
│  ┌─────────────────────────┐       │
│  │   Facade / Proxy        │       │
│  └───────────┬─────────────┘       │
└──────────────┼──────────────────────┘
               │
    ┌──────────┼──────────┐
    ▼          ▼          ▼
┌───────┐  ┌───────┐  ┌───────┐
│New A  │  │New B  │  │Legacy │
│(done) │  │(WIP)  │  │(rest) │
└───────┘  └───────┘  └───────┘
```

1. **Create facade** over legacy module
2. **Extract one module** to new implementation behind facade
3. **Switch traffic** for that module (feature flag)
4. **Verify** in production (canary)
5. **Remove** legacy code for that module
6. **Repeat** for next module

### Refactor Worktree Setup

```bash
# Main worktree stays clean
git worktree add ../project-refactor-db refactor/database

# In refactor worktree
cd ../project-refactor-db

# Create facade first
git checkout -b facade
# ... implement facade ...
git commit -m "refactor(db): add repository facade"
git checkout refactor/database
git merge facade

# Extract modules one at a time
for module in users orders products; do
  git checkout -b extract-$module
  # ... extract module ...
  git commit -m "refactor(db): extract $module to new layer"
  git checkout refactor/database
  git merge extract-$module
  # Run tests, verify
done
```

## Multi-Agent / Swarm Coordination

### Worktree per Agent

```yaml
# swarm-config.yaml
name: large-feature-swarm
workers:
  - name: agent-auth
    workspace: branch  # Creates worktree
    fork_from: main
    brief: Implement auth slice per spec
  - name: agent-api
    workspace: branch
    fork_from: main
    brief: Implement API slice per spec
  - name: agent-ui
    workspace: branch
    fork_from: main
    brief: Implement UI slice per spec
  - name: integrator
    workspace: inherit  # Works in main
    brief: Merge slices, resolve conflicts, run integration tests
```

### Integration Agent Pattern

```python
# integrator_agent.py
def integrate_slices(orchestrator):
    """Merge all completed slices, run integration tests."""
    slices = get_completed_slices()
    
    for slice_name in slices:
        # Merge slice into integration branch
        run(f"git merge feature/{slice_name} --no-ff")
        
        # Run integration tests
        result = run_tests("integration")
        if result.failed:
            # Bisect to find breaking slice
            run(f"git revert -m 1 HEAD")  # Revert merge
            raise IntegrationError(f"Slice {slice_name} broke integration")
    
    # All slices integrated
    run_full_test_suite()
    create_integration_pr()
```

## Project Structure for Large Projects

```
project/
├── .github/
│   ├── workflows/        # CI for each worktree pattern
│   └── dependabot.yml
├── docs/
│   ├── architecture/     # ADRs, diagrams
│   ├── specs/            # Feature specs
│   └── runbooks/         # Operational docs
├── scripts/
│   ├── setup-worktree.sh # Automation
│   ├── checkpoint.sh     # Integration checkpoints
│   └── rollback.sh       # Rollback automation
├── worktrees/            # Git worktrees (gitignored)
│   ├── feature-*/
│   ├── refactor-*/
│   └── hotfix-*/
├── src/
│   ├── {domain}/         # Domain-driven structure
│   │   ├── api/
│   │   ├── domain/
│   │   ├── infrastructure/
│   │   └── tests/
│   └── shared/           # Cross-cutting concerns
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── contract/         # API contracts
│   └── e2e/
└── .gitignore            # Ignores worktrees/
```

## Automation Scripts

### setup-worktree.sh

```bash
#!/bin/bash
# Usage: ./scripts/setup-worktree.sh <name> <branch> [base=main]

NAME=$1
BRANCH=$2
BASE=${3:-main}

set -e

ROOT=$(git rev-parse --show-toplevel)
WORKTREE_DIR="$ROOT/worktrees/$NAME"

echo "Creating worktree: $WORKTREE_DIR"
git worktree add "$WORKTREE_DIR" -b "$BRANCH" "$BASE"

cd "$WORKTREE_DIR"

# Install dependencies
if [ -f package.json ]; then npm ci; fi
if [ -f requirements.txt ]; then pip install -r requirements.txt; fi
if [ -f Cargo.toml ]; then cargo build; fi

# Run initial tests
echo "Running baseline tests..."
npm test 2>/dev/null || python -m pytest 2>/dev/null || cargo test 2>/dev/null

echo "Worktree ready at: $WORKTREE_DIR"
echo "Branch: $BRANCH (tracking $BASE)"
```

### checkpoint.sh

```bash
#!/bin/bash
# Usage: ./scripts/checkpoint.sh [worktree-path]

WT_PATH=${1:-.}
cd "$WT_PATH"

set -e

echo "=== Integration Checkpoint ==="

# 1. Fetch latest main
git fetch origin main

# 2. Check for conflicts
if git merge-tree $(git merge-base HEAD origin/main) HEAD origin/main | grep -q "<<<<<<<"; then
    echo "❌ CONFLICTS with main - resolve before checkpoint"
    exit 1
fi

# 3. Merge main
git merge origin/main --no-ff -m "checkpoint: sync with main $(date +%Y-%m-%d)"

# 4. Run test suite
echo "Running tests..."
if ! npm test 2>/dev/null && ! python -m pytest 2>/dev/null && ! cargo test 2>/dev/null; then
    echo "❌ Tests failed"
    exit 1
fi

# 5. Lint & typecheck
npm run lint 2>/dev/null || true
npm run typecheck 2>/dev/null || true

# 6. Build
npm run build 2>/dev/null || cargo build --release 2>/dev/null || true

# 7. Tag checkpoint
TAG="checkpoint-$(date +%Y%m%d-%H%M%S)"
git tag "$TAG"
echo "✅ Checkpoint tagged: $TAG"

# 8. Push
git push origin HEAD --tags
echo "✅ Pushed to remote"
```

### rollback.sh

```bash
#!/bin/bash
# Usage: ./scripts/rollback.sh <worktree-name> [strategy]
# Strategies: abandon, reset, revert, main-revert

WT_NAME=$1
STRATEGY=${2:-abandon}

ROOT=$(git rev-parse --show-toplevel)
WT_PATH="$ROOT/worktrees/$WT_NAME"

case $STRATEGY in
  abandon)
    echo "Removing worktree..."
    git worktree remove "$WT_PATH" --force
    git branch -D "$WT_NAME" 2>/dev/null || true
    ;;
  reset)
    echo "Resetting to main..."
    cd "$WT_PATH"
    git fetch origin main
    git reset --hard origin/main
    git clean -fd
    ;;
  revert)
    echo "Reverting last commit..."
    cd "$WT_PATH"
    git revert HEAD --no-edit
    ;;
  main-revert)
    echo "Reverting merge on main..."
    cd "$ROOT"
    LAST_MERGE=$(git log --merges -1 --format="%H")
    git revert "$LAST_MERGE" -m 1 --no-edit
    ;;
  *)
    echo "Unknown strategy: $STRATEGY"
    exit 1
    ;;
esac

echo "Rollback complete"
```

## Integration with Other Skills

- **swarm-orchestrator**: Workers use `workspace: branch` for isolation
- **subagent-delegation**: Delegation briefs reference worktree paths
- **verification-before-completion**: Each slice verifies before checkpoint
- **dev-flow**: Vertical slices map to dev-flow tasks
- **using-git-worktrees**: Direct worktree management

## Checklist: Large Project Health

### Daily
- [ ] All worktrees synced with main
- [ ] No worktree > 2 days without checkpoint
- [ ] CI passing on all active worktrees

### Weekly
- [ ] Merge all feature branches to integration branch
- [ ] Run full test suite on integration branch
- [ ] Review worktree disk usage (clean old ones)
- [ ] Update dependency audit

### Per Feature
- [ ] Spec written and approved
- [ ] Vertical slices defined
- [ ] Each slice: test → implement → verify → checkpoint
- [ ] Integration tests pass
- [ ] PR created with spec link
- [ ] Worktree cleaned up after merge

## Troubleshooting

| Issue | Diagnosis | Fix |
|-------|-----------|-----|
| `worktree add` fails | Path exists, branch exists | `git worktree list`, `git branch -D`, remove dir |
| Merge conflicts at checkpoint | Diverged from main | Rebase or merge main early, smaller slices |
| Tests pass in worktree fail on main | Env differences | Use same CI config, check Node/python versions |
| Disk full | Too many worktrees | `git worktree prune`, remove abandoned |
| CI timeout | Heavy tests in parallel | Stagger CI, use `--max-parallel` |

## Example: 3-Month Project Plan

```
Month 1: Foundation
  Week 1: Setup, CI, architecture decisions (ADRs)
  Week 2-3: Core domain models, database layer (Slice 1)
  Week 4: Checkpoint 1 - Core domain working

Month 2: Features
  Week 1-2: Feature A (3 slices) - Auth, Users, Permissions
  Week 3: Checkpoint 2 - Feature A integrated
  Week 4: Feature B (2 slices) - API, Webhooks

Month 3: Polish & Ship
  Week 1: Feature C - UI, Dashboard
  Week 2: Checkpoint 3 - All features integrated
  Week 3: Performance, security, accessibility
  Week 4: Release prep, docs, rollback drills
```

Each week ends with a **checkpoint** - working software integrated to main.