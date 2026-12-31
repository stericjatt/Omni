---
name: prompt-to-app
description: "Convert a single natural-language prompt into a runnable app scaffold (frontend + backend + config), skipping boilerplate entirely."
---
# `prompt-to-app`

One prompt → one runnable app. Give Omni a description and it generates the full scaffold: frontend, backend, config, dev script. No boilerplate to delete, no starter-kit archaeology.

## Why it exists
Competitors make you pick a framework, clone a template, then adapt. Omni skips straight to code that runs. The fastest path from idea to `localhost`.

## When to trigger
- "Build me a X" with no existing repo
- You need a throwaway prototype to validate an idea
- You want a scaffold to learn a new stack

## How to run
```
Prompt: "A JSON API that stores bookmarks, with a React frontend."
```
Output:
- `server.py` (or `index.ts`) + routes
- `frontend/` scaffold
- `.env.example`, `requirements.txt` / `package.json`
- README with `dev` command

## Connected nodes
[[vibe-coding]] | [[ship-fast]] | [[api-contract]] | [[db-schema]]

Treat output as a v1 to iterate on, not final architecture. Ship it, then tighten with `refactor-safely`.
