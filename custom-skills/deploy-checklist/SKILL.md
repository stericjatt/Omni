---
name: deploy-checklist
description: "A concise, environment-agnostic pre-deploy checklist: tests, build, env vars, smoke test, rollback. For shipping vibecoder apps with confidence."
---
# `deploy-checklist`

A short, environment-agnostic pre-deploy checklist. Tests, build, env vars, smoke test, rollback. Keep it to one screen so you actually use it.

## Why it exists
Deploys fail for silly reasons: missing env var, unbuilt assets, no smoke test. This checklist catches them before users do.

## When to trigger
- Every `git push` to production or staging
- Before deploying to a new target
- After a dependency or config change

## Checklist (one screen)
1. CI/tests green
2. Build artifact produced
3. Required env vars present in target
4. Smoke test: app responds on target
5. Rollback: previous deploy tagged, `git revert` ready
6. Post-deploy: check errors + uptime for 10 minutes

## Connected nodes
[[ship-fast]] | [[deploy-checklist]] | [[perf-audit]] | [[security-scan]]

If it's not on the checklist, it didn't happen.
