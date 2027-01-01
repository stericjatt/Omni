---
name: skill-creator-from-needs
description: "Describe a need in plain language and this skill auto-generates a full SKILL.md (frontmatter + body) for Omni, saving manual skill authoring."
---
# `skill-creator-from-needs`

Turn a rough capability request into a complete Omni skill. Feed it a plain-language description ("I need a skill that audits my API endpoints for security holes"), and it drafts a production-grade `SKILL.md`: YAML frontmatter (name + description), a trigger section, an input/output contract, example usage, and connected-node links.

## Why it exists
Omni beats competitors by letting anyone add skills. But writing `SKILL.md` files by hand is tedious and inconsistent. This skill standardizes skill creation so vibecoders can ship new capabilities in seconds, not minutes.

## When to trigger
- You described a capability you want Omni to have
- You're copying a competitor's feature and need an Omni skill to match
- You want to codify a recurring prompt pattern into a reusable skill

## How to run
1. State the need in one sentence: *"I want Omni to review PRs for vibe-coding anti-patterns."*
2. This skill proposes frontmatter: `name`, `description`.
3. It drafts the body: trigger, contract, example output, connected nodes.
4. Review, tweak, save to `custom-skills/<name>/SKILL.md`, then add to `skills-manifest.json`.

## Example input
> "A skill that turns Figma design tokens into CSS variables automatically."

## Example output (frontmatter)
```yaml
---
name: design-tokens-to-css
description: "Converts Figma design tokens into CSS custom properties for vibecoder projects."
---
```

## Connected nodes
[[skill-factory]] | [[prompt-refiner]] | [[find-skills]] | [[top80 pack]]

Keep skills small, single-purpose, and human-readable. A good skill reads like a checklist a person would follow.
