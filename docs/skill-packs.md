# Skill Packs Reference

## Overview

Skill packs are curated collections of skills installed by omni-agent. Each pack targets a specific workflow. Packs are defined in `skills-manifest.json` and combine **custom MIT skills** (authored in this repo) with **upstream skills** (cloned from GitHub at install time).

## Pack Comparison

| Pack | Skills | Best For | Install Time |
|------|--------|----------|--------------|
| `minimal` | 9 | Fast setup, core design/psychology | ~30s |
| `builder` | 23 | Full-stack apps, dashboards, data | ~60s |
| `creator` | 15 | Content, marketing, slides, video | ~45s |
| `top80` | 100 skills (82 custom + 18 upstream, capped) | **Maximum capability** | ~2-3min |
| `all` | 48 (all manifest skills) | Everything available | ~2min |
| `token-optimized` | 13 | Token efficiency, cost control | ~45s |
| `precision` | 10 | Precision, verification, debugging | ~45s |
| `swarm-ready` | 10 | Swarm orchestration, multi-agent | ~45s |
| `learning` | 10 | Learning, skill building | ~45s |
| `vibecoder` | 100 | Full vibecoder stack | ~2-3min |

## Pack Contents

### `minimal` (9 skills)
Core design, UX psychology, and execution fundamentals.

| Skill | Source | Description |
|-------|--------|-------------|
| `frontend-design` | Anthropic | Distinctive UI direction & microcopy |
| `impeccable` | pbakaus | Polish, micro-interactions, refined UX |
| `ux-psychology` | Nuclear-Marmalade | Cognitive biases, persuasion, usability |
| `laws-of-ux` | keysjoao | UX laws (Hick's, Fitts, Miller, etc.) |
| `karpathy-guidelines` | multica-ai | Simplicity-first engineering (Karpathy) |
| `caveman` | juliusbrussee | Terse, zero-preamble communication |
| `i-have-adhd` | ayghri | ADHD-friendly workflows, focus tools |
| `find-skills` | vercel-labs | Skill discovery & recommendation |
| `anti-slop` | — | Visual refinement, anti-AI-design |

### `builder` (23 skills)
`minimal` + full-stack, dashboard, and data skills.

| Skill | Source | Description |
|-------|--------|-------------|
| `grill-me` | mattpocock | Stress-test decisions, find blind spots |
| `planning-with-files` | OthmanAdi | File-based planning, task decomposition |
| `mem-search` | HermeticOrmus | 3-layer recall (semantic/episodic/procedural) |
| `data-dashboard-design` | asgard-ai-platform | Dashboard layout, KPI cards, charts |
| `data-visualization` | NTCoding | Chart selection, D3/Observable patterns |
| `data-app-ui-review` | ethicalcapital | Data app critique, accessibility |
| `understand-anything` | KnowifyLab | Feynman-style explanation, concept breakdown |
| `prompt-master` | nidhinjs | Prompt engineering patterns |
| `pdf` | Anthropic | PDF generation, reports |
| `skill-creator` | Anthropic | Create new skills from scratch |

### `creator` (15 skills)
Design + content, marketing, slides, and creative skills.

| Skill | Source | Description |
|-------|--------|-------------|
| `humanizer` | blader | Natural, human-like writing |
| `marketingskills` | coreyhaines31 | Copywriting, positioning, launch |
| `frontend-slides` | zarazhangrui | Presentation decks in React/MDX |
| `algorithmic-art` | Anthropic | Generative art, creative coding |
| `theme-factory` | Anthropic | Design system creation |
| `herk-edit-kit` | nateherkai | Video editing, motion graphics |
| `obsidian-skills` | obsidianmd | Obsidian workflows, PKM |
| `caveman` | juliusbrussee | Terse communication |

### `top80` (100 skills) — **Default & Recommended**
82 custom MIT skills + 28 upstream skills (top80 installs 100: 82 custom + 18 upstream, capped).

#### Custom Skills (82, MIT-licensed, in `custom-skills/`)

| Skill | Purpose |
|-------|---------|
| `adversarial-swarm-council` | Multi-perspective debate, red-teaming |
| `asymmetric-bet-designer` | High-upside, low-downside decision design |
| `attention-energy-architect` | Cognitive load management, focus allocation |
| `cognitive-bias-redteam` | Systematic bias detection & mitigation |
| `decision-journal-postmortem` | Decision logging, retrospective analysis |
| `deep-mesh-synthesis` | Cross-domain insight synthesis |
| `deliberate-reference-first` | Reference-driven reasoning, anti-hallucination |
| `digital-attention-detoxer` | Notification management, deep work |
| `diplomatic-conflict-translator` | Conflict reframing, constructive dialogue |
| `feynman-gap-examiner` | Knowledge gap detection via Feynman technique |
| `first-principles-deconstructor` | Problem decomposition to fundamentals |
| `generate-fresh-ideas` | Creative ideation, lateral thinking |
| `get-more-perspectives` | Stakeholder simulation, perspective-taking |
| `misinformation-triage-engine` | Claim verification, source evaluation |
| `open-public-good-builder` | Public goods, open-source contribution |
| `plain-language-democratizer` | Jargon removal, accessibility |
| `precision-cadence-reasoner` | Structured reasoning, step validation |
| `quiet-leverage-builder` | High-impact, low-visibility work |
| `self-prompt-refiner` | Prompt optimization, iterative refinement |
| `strategic-no-editor` | Boundary setting, scope protection |
| `systematic-debug-verify` | Hypothesis-driven debugging, verification |
| `taste-calibration-curator` | Aesthetic judgment, design taste |

#### Upstream Skills (28, from manifest)

| Category | Skills |
|----------|--------|
| **Design & UX** | `frontend-design`, `impeccable`, `ux-psychology`, `laws-of-ux`, `ui-ux-pro-max`, `web-design-guidelines` |
| **Data & Dashboards** | `data-dashboard-design`, `data-visualization`, `data-app-ui-review` |
| **Creative** | `algorithmic-art`, `theme-factory`, `frontend-slides` |
| **Engineering** | `karpathy-guidelines`, `react-best-practices` |
| **Decision Making** | `grill-me`, `planning-with-files`, `mem-search`, `first-principles-deconstructor`, `cognitive-bias-redteam` |
| **Communication** | `caveman`, `i-have-adhd`, `humanizer`, `plain-language-democratizer` |
| **Productivity** | `find-skills`, `prompt-master`, `pdf`, `skill-creator`, `understand-anything`, `herk-edit-kit`, `marketingskills`, `obsidian-skills` |

### `all` (48 skills)
All skills defined in the manifest (no `top80` cap).

## Choosing a Pack

```mermaid
flowchart TD
    A[What's your primary work?] --> B{Code-heavy?}
    B -->|Yes| C{Full-stack / Data?}
    C -->|Yes| D[builder]
    C -->|No| E[top80]
    B -->|No| F{Content / Marketing?}
    F -->|Yes| G[creator]
    F -->|No| H{Quick setup?}
    H -->|Yes| I[minimal]
    H -->|No| J[top80]
```

### Recommendations

| Profile | Recommended Pack |
|---------|------------------|
| **Full-stack developer** | `builder` or `top80` |
| **Data/ML engineer** | `builder` or `top80` |
| **Designer / Frontend** | `top80` (includes `ui-ux-pro-max`) |
| **Content creator / Marketer** | `creator` |
| **New to AI coding agents** | `minimal` |
| **Maximum capability** | `top80` |
| **Research / Analysis** | `top80` (includes `understand-anything`, `grill-me`) |
| **Token efficiency / Cost control** | `token-optimized` |
| **Precision / Verification / Debugging** | `precision` |
| **Multi-agent / Swarm orchestration** | `swarm-ready` |
| **Learning / Skill building** | `learning` |
| **Full vibecoder stack** | `vibecoder` |

## Installing a Pack

```bash
# Default (top80)
./install.sh

# Specific pack
./install.sh --pack minimal
./install.sh --pack builder
./install.sh --pack creator
./install.sh --pack all
./install.sh --pack token-optimized
./install.sh --pack precision
./install.sh --pack swarm-ready
./install.sh --pack learning
./install.sh --pack vibecoder

# Combine with targets
./install.sh --pack builder --targets opencode,agy
```

## Customizing Packs

Edit `skills-manifest.json` to create custom packs:

```json
{
  "packs": {
    "my-pack": [
      "frontend-design",
      "caveman",
      "grill-me",
      "first-principles-deconstructor"
    ]
  }
}
```

Then install:
```bash
./install.sh --pack my-pack
```

## Skill Structure

Each skill is a directory with at minimum:

```
skill-name/
├── SKILL.md          # Required: Skill definition
├── scripts/          # Optional: Executable scripts
├── references/       # Optional: Reference documents
└── ...               # Other assets
```

### SKILL.md Format

```markdown
---
name: skill-name
description: One-line description
version: 1.0.0
---

# Skill Name

## When to Use
...

## Instructions
...

## Examples
...
```

## Upstream Skill Sources

All upstream skills are cloned **directly from original repositories** at install time. See `skills-manifest.json` for the full source list with licenses.

| Repo | Skills | License |
|------|--------|---------|
| anthropics/skills | 6 | See upstream |
| pbakaus/impeccable | 1 | Apache-2.0 |
| Nuclear-Marmalade/ux-psychology-skill | 1 | See upstream |
| keysjoao/laws-of-ux-skills | 1 | See upstream |
| asgard-ai-platform/skills | 1 | See upstream |
| ethicalcapital/skills | 1 | See upstream |
| NTCoding/claude-skillz | 1 | See upstream |
| mattpocock/skills | 1 | MIT |
| vercel-labs/skills | 2 | MIT |
| juliusbrussee/caveman | 1 | MIT |
| blader/humanizer | 1 | See upstream |
| multica-ai/andrej-karpathy-skills | 1 | MIT |
| OthmanAdi/planning-with-files | 1 | See upstream |
| ayghri/i-have-adhd | 1 | MIT |
| HermeticOrmus/mem-search-skills | 1 | See upstream |
| nidhinjs/prompt-master | 1 | See upstream |
| zarazhangrui/frontend-slides | 1 | See upstream |
| obsidianmd/obsidian-skills | 1 | See upstream |
| coreyhaines31/marketingskills | 1 | See upstream |
| KnowifyLab/Understand-Anything | 1 | See upstream |
| nateherkai/herk-edit-kit | 1 | MIT |
| nextlevelbuilder/ui-ux-pro-max-skill | 1 | See upstream |
| vercel-labs/agent-skills | 2 | MIT |

> **License Compliance**: This repo does not redistribute third-party skills. It stores a manifest pointing to upstream repos so you always pull the latest version directly from each author under their own license.

## Verifying Installed Skills

```bash
# Check skills in each target
ls ~/.config/opencode/skills/
ls ~/.gemini/skills/
ls ~/.claude/skills/
ls ~/.codex/skills/

# Run doctor for validation
./scripts/doctor.sh
```

Expected output:
```
  [OK] OpenCode skills: 100 valid SKILL.md folders
  [OK] AGY skills: 100 valid SKILL.md folders
```

## Updating Skills

```bash
# Re-run install to get latest upstream versions
./install.sh --pack top80

# Or specific target
./install.sh --pack top80 --targets opencode
```

The installer clones with `--depth 1` for speed. Re-running fetches latest commits.

## Creating Your Own Skills

Use the `skill-creator` skill (in `builder`, `top80`, `all` packs):

```bash
# After installing with skill-creator
# Use the skill to generate a new skill scaffold
```

Or manually:
1. Create directory in `custom-skills/your-skill/`
2. Add `SKILL.md` with frontmatter
3. Add any scripts/references
4. Re-run install to deploy