---
id: integration-tester
name: Integration Tester
description: End-to-end testing for agent configurations. Validates skills, MCP servers, commands, workflows, and cross-agent compatibility. Runs in isolated environments with visual reports.
category: testing
tags: [testing, e2e, integration, validation, ci, quality, regression]
version: 1.0.0
author: Omni Team
license: MIT
---

# Integration Tester

Comprehensive test suite for your agent setup. Validates skills load, MCP servers connect, commands execute, workflows run, and cross-agent compatibility works. CI-ready with visual reports.

## Features

- **Skill validation**: Checks SKILL.md syntax, required files, entry points, dependencies
- **MCP server health**: Starts each server, runs capability check, validates tools respond
- **Command execution**: Runs every `/command` and CLI command, verifies exit codes, output
- **Workflow runs**: Executes workflows in test mode, checks stage completion, artifacts
- **Cross-agent matrix**: Tests same config in opencode, agy, claude, codex, cursor, gemini
- **Isolated environments**: Docker/podman containers or temp dirs for clean test runs
- **Visual reports**: HTML report with pass/fail, timing, logs, screenshots, diffs
- **Regression detection**: Compares against baseline, flags behavior changes
- **Flaky test detection**: Re-runs failed tests, marks flaky, suggests fixes
- **Performance baselines**: Tracks command latency, token usage, memory over time

## Installation

```bash
omni-agent skill install integration-tester
omni-agent integration-tester run --all
```

## Commands

| Command | Description |
|---------|-------------|
| `integration-tester run` | Run full test suite |
| `integration-tester run --skills` | Test only skills |
| `integration-tester run --mcp` | Test only MCP servers |
| `integration-tester run --commands` | Test only commands |
| `integration-tester run --workflows` | Test only workflows |
| `integration-tester run --agents <list>` | Test specific agents |
| `integration-tester run --ci` | CI mode: JUnit XML, exit codes |
| `integration-tester report` | Open HTML report |
| `integration-tester baseline` | Capture current as baseline |
| `integration-tester diff` | Compare against baseline |
| `integration-tester flaky` | Show flaky tests |

## Test Definition

```yaml
# .omni/tests/integration.yaml
version: 1.0
environment:
  type: docker
  image: node:20-bookworm
  env:
    NODE_ENV: test

testSuites:
  - name: Skills
    tests:
      - id: skill-load
        description: "All skills load without errors"
        run: omni-agent skill list --validate
        expect: { exitCode: 0 }
      - id: skill-deps
        description: "Skill dependencies resolvable"
        run: omni-agent skill deps check
        expect: { exitCode: 0 }

  - name: MCP Servers
    tests:
      - id: playwright-health
        description: "Playwright MCP starts and responds"
        mcp: playwright
        call: browser_navigate
        args: { url: "about:blank" }
        expect: { success: true }

  - name: Commands
    tests:
      - id: sync-skills
        description: "sync-skills dry-run works"
        run: omni-agent sync-skills --dry-run
        expect: { exitCode: 0, stdoutContains: "Dry run" }

  - name: Workflows
    tests:
      - id: release-workflow
        description: "Release workflow validates"
        workflow: release
        mode: validate
        expect: { valid: true }

  - name: Cross-Agent
    matrix:
      agents: [opencode, agy, claude]
    tests:
      - id: config-load
        description: "Unified config loads in each agent"
        run: omni-agent config validate --agent ${{agent}}
        expect: { exitCode: 0 }
```

## CI Integration

```yaml
# .github/workflows/integration-test.yml
name: Integration Tests
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - run: npm ci
      - run: ./install.sh --headless --agents opencode,agy
      - run: omni-agent integration-tester run --ci --junit results.xml
      - uses: actions/upload-artifact@v4
        with:
          name: integration-report
          path: .omni/test-reports/
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: junit-results
          path: results.xml
```

## Competitor Parity

- **AI Agent Skills**: Skill validation → we add full E2E + MCP + workflows + cross-agent
- **Plexus**: Desktop validation → we add CI, isolated envs, visual reports
- **Universal Agentic Setup**: Dry-run validation → we add regression, flaky detection, baselines
- **Refract**: Command testing → we generalize to skills, MCP, workflows, agents