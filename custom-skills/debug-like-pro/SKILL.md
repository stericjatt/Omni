---
name: debug-like-pro
description: "Debug systematically: reproduce, isolate, fix, verify. Replaces guesswork with a repeatable loop for vibecoders who hate staring at stack traces."
---
# `debug-like-pro`

Stop guessing. Reproduce the bug, isolate the cause, apply a minimal fix, verify with a test, then move on. A repeatable loop so vibecoders spend less time staring at stack traces.

## Why it exists
Vibe-coding moves fast — bugs move faster. This skill turns panic into a routine. Borrows from systematic debugging without the ceremony.

## When to trigger
- An error you can't explain
- Behavior that's wrong but no crash
- A regression after a recent change

## The loop
1. **Reproduce**: write the smallest input that triggers it
2. **Isolate**: bisect code/logging until one line is responsible
3. **Fix**: smallest change that resolves it
4. **Verify**: add a regression test, run the suite
5. **Document**: one-line comment or changelog entry so it doesn't recur

## Connected nodes
[[systematic-debug-verify]] | [[verification-gate]] | [[test-driven-vibe]] | [[precision-enforcer]]

If you can't reproduce it, you can't fix it. Log first, guess second.
