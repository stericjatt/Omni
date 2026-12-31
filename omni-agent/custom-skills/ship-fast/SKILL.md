---
name: ship-fast
description: "A pre-flight checklist to take any vibe-coded app to production: env vars, build, smoke test, deploy, rollback plan. Ship today, not 'when it's ready.'"
---
# `ship-fast`

The vibecoder's deploy checklist. Env vars, build, smoke test, deploy, rollback plan. Designed to get an app to production in one sitting, not over a week of polish.

## Why it exists
Most vibe-coded apps never leave localhost. `ship-fast` gives a minimal, ordered list so you ship today and iterate from real users — the whole point of moving fast.

## When to trigger
- App works locally, you want it live
- You're deploying for the first time or to a new target
- You need a pre-flight checklist before `git push`

## Checklist
1. Env vars set (`DATABASE_URL`, `API_KEY`, `PORT`)
2. Build passes (`npm run build` / equivalent)
3. Smoke test hits `/health` or root route
4. Deploy target chosen (Vercel, Netlify, Cloudflare, Docker, fly)
5. Rollback plan noted (`git revert`, previous deployment)
6. Monitor: errors + uptime after deploy

## Connected nodes
[[deploy-checklist]] | [[vibe-coding]] | [[perf-audit]] | [[security-scan]]

Ship imperfect software to real users. Improve it in public.
