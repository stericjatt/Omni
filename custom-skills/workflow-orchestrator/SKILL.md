---
id: workflow-orchestrator
name: Workflow Orchestrator
description: Define, run, and monitor multi-step workflows with parallel stages, conditional branching, retries, and visual progress. YAML-based with Python/JS extension points.
category: automation
tags: [workflow, orchestration, pipeline, parallel, automation, ci-cd]
version: 1.0.0
author: Omni Team
license: MIT
---

# Workflow Orchestrator

A powerful workflow engine for multi-step automation. Define workflows in YAML, run with visual progress, parallel execution, retries, and subagent delegation.

## Features

- **YAML workflows**: Declarative syntax with stages, steps, parallel groups, conditionals
- **Parallel execution**: `parallel:` blocks run steps concurrently with configurable concurrency
- **Subagent delegation**: `agent:` steps spawn isolated subagents with custom briefs
- **Visual progress**: Real-time TUI with stage status, timing, logs, resource usage
- **Retry & recovery**: Exponential backoff, max retries, failure policies (continue/abort/retry)
- **Conditional branching**: `when:` expressions on step outputs, env vars, file existence
- **Artifact passing**: Steps produce/consume typed artifacts (files, JSON, markdown)
- **Checkpoint/resume**: Persist state, resume from failure, manual approval gates
- **Template library**: Common workflows (release, deploy, test, refactor, audit, migrate)
- **Extension points**: Custom step types in Python/JS, webhook notifications

## Installation

```bash
omni-agent skill install workflow-orchestrator
omni-agent workflow init  # Creates .omni/workflows/ with templates
```

## Commands

| Command | Description |
|---------|-------------|
| `workflow run <name>` | Run workflow with visual TUI |
| `workflow run <name> --headless` | Run without TUI (CI mode) |
| `workflow list` | List available workflows |
| `workflow create <name>` | Create workflow interactively |
| `workflow edit <name>` | Edit workflow in $EDITOR |
| `workflow validate <name>` | Validate workflow syntax |
| `workflow status <run-id>` | Show running/completed run status |
| `workflow logs <run-id>` | Show run logs |
| `workflow retry <run-id> [--from-step]` | Retry failed run |
| `workflow template list` | List built-in templates |
| `workflow template use <template>` | Scaffold from template |

## Workflow Definition

```yaml
# .omni/workflows/release.yaml
name: Release Workflow
version: 1.0.0
description: Full release pipeline with verification gates

env:
  NODE_ENV: production

stages:
  - name: Prepare
    steps:
      - id: version-bump
        run: npm version ${{inputs.version}} --no-git-tag-version
        outputs: { version: "stdout" }
      - id: changelog
        run: conventional-changelog -p angular -i CHANGELOG.md -s
        needs: [version-bump]

  - name: Test & Verify
    parallel: true
    maxConcurrency: 3
    steps:
      - id: unit-tests
        run: npm test -- --coverage
        retry: 1
      - id: lint
        run: npm run lint
      - id: typecheck
        run: npm run typecheck
      - id: security-audit
        run: npm audit --audit-level=high

  - name: Build
    steps:
      - id: build
        run: npm run build
        needs: [unit-tests, lint, typecheck, security-audit]
        outputs: { artifact: "dist/" }

  - name: Verify Build
    steps:
      - id: smoke-test
        agent: tester
        brief: "Run smoke tests on built artifact at ${{steps.build.outputs.artifact}}"
        needs: [build]

  - name: Release
    when: "${{inputs.dry_run}} == 'false'"
    steps:
      - id: tag
        run: git tag v${{steps.version-bump.outputs.version}}
      - id: push
        run: git push --follow-tags
      - id: publish
        run: npm publish
        needs: [tag, push]
```

## Built-in Templates

| Template | Description |
|----------|-------------|
| `release` | Semver bump, changelog, test, build, publish |
| `deploy` | Multi-env deploy with approval gates |
| `refactor` | Safe refactor: test, change, verify, commit |
| `audit` | Security, deps, performance, code quality |
| `migrate` | Database/schema migration with rollback |
| `test-matrix` | Multi-version/os test matrix |
| `skill-sync` | Sync skills across agents/machines |
| `agent-setup` | Full agent config bootstrap |

## Competitor Parity

- **Refract**: Plan/build execution workflows → matched + YAML + parallel + subagents
- **Universal Agentic Setup**: Config engine → we add workflow layer on top
- **Plexus**: Desktop automation → we add TUI + headless CI mode
- **AI Agent Skills**: Skill update automation → we generalize to any workflow