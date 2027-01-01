---
name: refactor-safely
description: "Refactor code with guardrails: tests first, small diffs, behavior-preserving, with a rollback plan. For vibecoders who want clean code without breaking things."
---
# `refactor-safely`

Clean up code without breaking it. The rule: tests pass before and after every small diff, each change is behavior-preserving, and you can roll back in one command.

## Why it exists
Vibe-coding produces working code fast — then it gets messy. This skill lets vibecoders refactor with confidence instead of fear, borrowing safety from test-driven and continuous-delivery practices.

## When to trigger
- Code works but is hard to read or change
- You're adding a feature to a file you don't understand
- You want to extract a function, rename, or reorganize

## How to run
1. Run existing tests → green baseline
2. Make one small, behavior-preserving change
3. Re-run tests → still green
4. Commit or `git stash` if red (rollback)
5. Repeat until clean

## Guardrails
- No feature changes during refactor
- One diff at a time, <50 lines when possible
- Always a rollback (`git diff --stat`, `git checkout -- .`)
- If a test turns red, revert immediately

## Connected nodes
[[test-driven-vibe]] | [[systematic-debug-verify]] | [[verification-gate]] | [[precision-enforcer]]

Refactor is a series of tiny safe steps, not one big rewrite.
