---
name: design-tokens
description: "Manage design tokens (colors, spacing, typography) as a single source of truth and export them to CSS, Tailwind, or theme files for consistent vibecoder UIs."
---
# `design-tokens`

One source of truth for colors, spacing, typography, and radii. Export to CSS custom properties, Tailwind config, or theme JSON so every vibe-coded UI stays consistent.

## Why it exists
Vibe-coded apps drift visually fast. Design tokens keep spacing, color, and type locked across components without a design team.

## When to trigger
- You're picking colors and keep guessing hex codes
- Multiple components have inconsistent spacing
- You want a dark mode toggle that just works

## How to run
Define tokens:
```json
{
  "color": { "brand": "#6366f1", "surface": "#ffffff" },
  "spacing": { "1": "0.25rem", "2": "0.5rem" }
}
```
Export:
- CSS: `--brand: #6366f1;`
- Tailwind: `theme.extend.colors.brand`
- Theme JSON for your component library

## Connected nodes
[[frontend-design]] | [[data-dashboard-design]] | [[vibe-coding]] | [[impeccable]]

Change one token, update the whole app.
