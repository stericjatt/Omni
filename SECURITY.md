# Security Policy

## Supported versions

Only the `main` branch receives security fixes.

## Reporting a vulnerability

Report privately through a GitHub Security Advisory:
https://github.com/stericjatt/Omni/security/advisories/new

Do not open a public issue. Include affected files, reproduction steps, and impact.
We aim to acknowledge within 7 days and credit reporters on request.

## Scope

Installer, rollback, doctor, and skill-sync scripts, plus config templates.
OmniRoute, Playwright MCP, and OpenRouter are third-party and out of scope.

## Secrets

No credentials are stored in this repository or in generated configs. Configs reference
environment variables (`OMNIROUTE_API_KEY`, `OPENROUTER_API_KEY`); OmniRoute binds to
127.0.0.1 only. Keep keys in your shell environment and never commit `.env` or `.bak.*`.
