---
name: security-scan
description: "Lightweight security scan for vibecoder apps: exposed secrets, open dependencies, common injection points, and an actionable fix list."
---
# `security-scan`

A lightweight security scan: exposed secrets, vulnerable dependencies, common injection points, and an actionable fix list. Catch the obvious issues before shipping.

## Why it exists
Vibe-coded apps often ship with secrets in code and unpatched dependencies. This skill flags the low-hanging fruit so you fix it in minutes, not after an incident.

## When to trigger
- Before any production deploy
- After adding a new dependency
- You hardcoded an API key and want to find all of them

## What it scans
- Secrets in source (`API_KEY=`, `sk-...`, `password=`)
- Dependency vulnerabilities (`npm audit` / `pip-audit`)
- Common injection: raw SQL, innerHTML with user input
- Exposed routes without auth

## Output
```
1. Move DATABASE_URL to env (high)
2. Update lodash (medium)
3. Sanitize user input in /search (medium)
```

## Connected nodes
[[security-scan]] | [[ship-fast]] | [[deploy-checklist]] | [[verification-gate]]

Security is a checklist, not a fortress — start with the obvious.
