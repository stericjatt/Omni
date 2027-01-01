---
id: prompt-library-curator
name: Prompt Library Curator
description: Curate, version, and share prompt templates across projects and teams. Variable substitution, A/B testing, usage analytics, and prompt optimization suggestions.
category: productivity
tags: [prompts, templates, library, versioning, ab-testing, optimization]
version: 1.0.0
author: Omni Team
license: MIT
---

# Prompt Library Curator

A version-controlled prompt library with variable substitution, A/B testing, usage tracking, and AI-powered optimization suggestions.

## Features

- **Template engine**: Handlebars-style `{{variable}}` substitution with defaults, conditionals, loops
- **Version control**: Git-backed prompt versions, diff view, rollback, branching for experiments
- **A/B testing**: Run prompt variants, track metrics (latency, quality, cost), auto-promote winners
- **Usage analytics**: Which prompts used most, by whom, in which context, success rates
- **Optimization suggestions**: AI analyzes prompts, suggests improvements (clarity, specificity, few-shot)
- **Team sharing**: Publish prompts to team registry, fork, PR improvements
- **Cross-agent**: Same prompt works in opencode, agy, claude, codex, cursor, gemini
- **Prompt packs**: Curated collections (code-review, debugging, planning, writing, analysis)
- **Import/export**: Markdown, JSON, YAML, CSV for migration

## Installation

```bash
omni-agent skill install prompt-library-curator
omni-agent prompt-library init  # Creates .omni/prompts/ with starter packs
```

## Commands

| Command | Description |
|---------|-------------|
| `prompt-library list` | List all prompts with tags |
| `prompt-library search <query>` | Search prompts by content/tags |
| `prompt-library show <name>` | Display prompt with variables |
| `prompt-library run <name>` | Execute prompt with interactive variable input |
| `prompt-library create <name>` | Create new prompt interactively |
| `prompt-library edit <name>` | Edit prompt in $EDITOR |
| `prompt-library version <name>` | Show version history |
| `prompt-library ab-test <name> <variant>` | Run A/B test between versions |
| `prompt-library optimize <name>` | Get AI optimization suggestions |
| `prompt-library pack install <pack>` | Install prompt pack (code-review, etc.) |
| `prompt-library export <format>` | Export library (md/json/yaml/csv) |
| `prompt-library import <file>` | Import prompts from file |

## Prompt Template Format

```markdown
---
id: code-review
name: Code Review
version: 2.1.0
tags: [review, code-quality, security]
variables:
  - name: language
    type: choice
    choices: [typescript, python, go, rust]
    default: typescript
  - name: focus
    type: multi-choice
    choices: [security, performance, readability, tests]
    default: [security, readability]
  - name: severity
    type: choice
    choices: [strict, balanced, lenient]
    default: balanced
---

You are an expert {{language}} code reviewer. Focus on: {{#each focus}}{{this}}{{#unless @last}}, {{/unless}}{{/each}}.
Severity: {{severity}}.

Review this code:
```{{language}}
{{code}}
```

Provide: 1) Summary 2) Issues by severity 3) Suggestions 4) Approved/Needs Changes
```

## Competitor Parity

- **Refract**: Role packs with prompts → we add versioning, A/B testing, analytics
- **AI Agent Skills**: Prompt discovery → we add curation, optimization, team sharing
- **Universal Agentic Setup**: Config templates → we specialize for prompts with variables
- **Plexus**: Team prompt sharing → we add registry, forks, PRs, usage tracking