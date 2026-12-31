---
id: vibe-pack-generator
name: Vibe Pack Generator
description: Generate complete, opinionated project starter packs from intent. Scaffolds repo, agents, skills, configs, CI, docs, and first-task workflow in one command.
category: productivity
tags: [scaffolding, starter, generator, vibe-coding, project-setup, bootstrap]
version: 1.0.0
author: Omni Team
license: MIT
---

# Vibe Pack Generator

Turn "I want to build X" into a complete, running project with agents, skills, CI, and first task ready. The ultimate vibe-coding accelerator.

## Features

- **Intent-to-project**: Describe what you're building, get full scaffold
- **Opinionated stacks**: Pre-configured for React/Next, Python/FastAPI, Go, Rust, CLI, Mobile, Electron, Extension
- **Agent bootstrap**: Installs and configures your chosen agents (opencode, agy, claude, etc.)
- **Skill packs**: Auto-selects relevant skills (frontend, testing, deploy, etc.)
- **CI/CD ready**: GitHub Actions, pre-commit, dependabot, release workflow
- **First task workflow**: Generates `/do` workflow for your first feature
- **Documentation**: README, CONTRIBUTING, ARCHITECTURE.md, ADR template
- **Dev container**: .devcontainer for Codespaces, Gitpod, local
- **Extensible**: Create custom vibe packs, share with team

## Installation

```bash
omni-agent skill install vibe-pack-generator
omni-agent vibe-pack generate "SaaS dashboard with auth, billing, admin panel"
```

## Commands

| Command | Description |
|---------|-------------|
| `vibe-pack generate <description>` | Generate project from natural language |
| `vibe-pack list` | List available vibe packs |
| `vibe-pack info <pack>` | Show pack details, stack, skills |
| `vibe-pack create <name>` | Create custom vibe pack interactively |
| `vibe-pack install <pack>` | Install community vibe pack |
| `vibe-pack preview <pack>` | Dry-run: show file tree without writing |

## Built-in Vibe Packs

| Pack | Stack | Skills Included | Agents |
|------|-------|-----------------|--------|
| `saas-dashboard` | Next.js + Tailwind + Prisma + NextAuth | frontend-design, impeccable, data-dashboard-design, auth, billing, deploy-checklist | opencode, agy |
| `api-service` | FastAPI + SQLAlchemy + PostgreSQL | api-contract, test-driven-vibe, security-scan, deploy-checklist, perf-audit | opencode, agy, claude |
| `cli-tool` | Go + Cobra + Viper | command-packs, ship-fast, debug-like-pro, changelog-gen | opencode, agy |
| `browser-extension` | TypeScript + Plasmo + React | frontend-design, impeccable, a11y-check, seo-quick | opencode, agy |
| `electron-app` | Electron + React + Vite | frontend-design, desktop-dashboard, deploy-checklist | opencode, agy |
| `mobile-app` | React Native + Expo | frontend-design, data-visualization, test-driven-vibe | opencode, agy |
| `data-pipeline` | Python + Dagster + DuckDB | data-visualization, data-dashboard-design, workflow-orchestrator | opencode, agy, claude |
| `ai-agent` | Python + LangGraph + FastAPI | multi-agent-bridge, workflow-orchestrator, token-budget-tracker | opencode, agy, claude |
| `static-site` | Astro + MDX + Tailwind | frontend-design, seo-quick, frontend-slides, deploy-checklist | opencode, agy |
| `monorepo` | Turborepo + TypeScript | All relevant skills, command-packs, large-project-workflow | All 6 |

## Generation Flow

```
1. Parse intent → identify domain, complexity, requirements
2. Select best vibe pack (or compose multiple)
3. Scaffold repo structure with templates
4. Install & configure selected agents
5. Sync relevant skill packs per agent
6. Generate CI/CD, dev container, docs
7. Create first-task workflow (/do implement auth)
8. Initialize git, create initial commit
9. Print next steps: cd, install deps, run dev
```

## Custom Vibe Pack Format

```yaml
# .omni/vibe-packs/my-saas.yaml
name: my-saas
description: My company's standard SaaS starter
stack:
  framework: nextjs
  language: typescript
  styling: tailwind
  database: prisma+postgresql
  auth: nextauth
  payments: stripe
  deployment: vercel
skills:
  - frontend-design
  - impeccable
  - data-dashboard-design
  - auth-patterns
  - billing-integration
  - deploy-checklist
  - security-scan
agents: [opencode, agy]
ci:
  - typecheck
  - lint
  - test
  - build
  - deploy-preview
devcontainer: true
firstTask: "Implement user authentication with email/password and OAuth"
```

## Competitor Parity

- **Universal Agentic Setup**: Config engine → we add intent-based generation + first task
- **Plexus**: Desktop project setup → we add CLI, natural language, vibe packs
- **AI Agent Skills**: Skill discovery → we compose full projects from skills
- **Refract**: Role packs → we generate entire repos with workflows