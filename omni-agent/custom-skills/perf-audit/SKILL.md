---
name: perf-audit
description: "Quick performance audit for vibecoder apps: bundle size, render-blocking resources, slow queries, and a top-3 fix list. Fast, not exhaustive."
---
# `perf-audit`

A fast, opinionated performance audit. Bundle size, render-blocking resources, slow queries — and a top-3 list of fixes that actually matter. Not exhaustive, just effective.

## Why it exists
Vibe-coded apps start fast and get slow. This skill surfaces the few fixes with the biggest impact so performance stays good without a dedicated perf engineer.

## When to trigger
- App feels sluggish in production
- Lighthouse score dropped
- You're about to ship and want a sanity check

## What it checks
- Bundle/JS size over budget
- Render-blocking CSS/JS in `<head>`
- N+1 queries or slow API endpoints
- Uncompressed images/assets

## Output
```
Top 3 fixes:
1. Defer below-the-fold JS (-800ms)
2. Add index on bookmarks.user_id (-400ms)
3. Compress hero image (-120KB)
```

## Connected nodes
[[perf-audit]] | [[data-visualization]] | [[ship-fast]] | [[deploy-checklist]]

Ship fast, then stay fast.
