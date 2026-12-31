---
name: test-driven-vibe
description: "Lightweight TDD for vibecoders: write a failing test first, make it pass, keep going. Tests as a safety net, not a ceremony."
---
# `test-driven-vibe`

TDD for people who hate TDD ceremony. Write one failing test, make it pass, repeat. Tests become a safety net that lets you vibe-code faster, not slower.

## Why it exists
Vibe-coding without tests is technical debt waiting to happen. This skill makes tests lightweight and fun — a net that catches regressions so you can refactor and ship without fear.

## When to trigger
- Before adding a feature or fixing a bug
- You're about to refactor and want a safety net
- You want to prove your code works before deploying

## The micro-loop
1. Write one test that fails for the right reason
2. Write the minimum code to make it pass
3. Run the full suite — green
4. Commit, then write the next test

## Connected nodes
[[refactor-safely]] | [[verification-gate]] | [[benchmark-runner]] | [[test-driven-development]]

Tests aren't gatekeepers — they're permission to move fast and break nothing.
