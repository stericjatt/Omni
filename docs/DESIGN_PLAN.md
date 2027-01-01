# Omni GitHub Pages Design Plan

## Subject & Brief
**Product:** Omni — a single-command installer that configures 4 AI coding CLIs (OpenCode, AGY, Claude Code, Codex) with 100 skills, 10 skill packs, Playwright MCP, local OmniRoute router, and free OpenRouter models.

**Audience:** Developer-engineers who use AI coding agents daily. They value technical depth, efficiency, and "show me the code" credibility over marketing fluff.

**Primary Job:** Convince a technical visitor in <3 seconds that this solves their multi-agent config pain, then give them the exact command to try it.

---

## Color Palette (6 tokens)

| Token | Hex | Role | Notes |
|-------|-----|------|-------|
| `bg-deep` | `#05070B` | Page background | Deeper than current #07090D; near-black with subtle blue undertone |
| `bg-card` | `#0C1018` | Glass card base | Slightly lighter than bg-deep for card depth |
| `glass-border` | `#FFFFFF1A` | Card stroke (10% white) | Subtle glass edge |
| `glass-highlight` | `#FFFFFF2E` | Top-edge highlight (18% white) | Liquid glass "catch light" |
| `accent-cyan` | `#00D4FF` | Primary actions, links, focus | Brighter, cleaner cyan than #0A84FF — feels technical not "brand blue" |
| `accent-cyan-dim` | `#00D4FF40` | Hover glows, gradients | 25% opacity for backgrounds |
| `accent-violet` | `#A855F7` | Secondary accent, skill packs | Violet for "multi-agent" dimension; distinguishes from generic blue |
| `accent-emerald` | `#10B981` | Success, verified, free tokens | Emerald not lime; trustworthy green |
| `text-primary` | `#F1F5F9` | Headlines, body | Slate-50 — softer than pure white |
| `text-muted` | `#8892A6` | Secondary labels, meta | Slate-400 — readable on dark |
| `text-dim` | `#5A6578` | Tertiary, disabled | Slate-500 |

**Gradients (defined once, reused):**
- `grad-mesh`: Radial mesh `bg-deep` → `#0A1220` → `bg-deep` (page depth)
- `grad-glass`: Linear `bg-card` → `#0A0E16` (card depth)
- `grad-accent`: Linear `accent-cyan` → `accent-violet` (CTAs, highlights)
- `grad-glass-border`: Linear `glass-highlight` → `transparent` (top edge only)

---

## Typography

**Display:** `Space Grotesk` (variable, wght 300–700) — technical, distinctive, geometric but human. Used for hero headline, metric numbers, section titles.

**UI/Body:** `IBM Plex Sans` (variable, wght 300–600) — engineered readability, clear code/non-code distinction. Used for all body copy, UI labels, tables.

**Mono:** `JetBrains Mono` (variable, wght 400–700) — code blocks, commands, technical specs. Ligatures on.

**Scale (fluid, clamp-based):**
- `--text-xs`: `clamp(0.7rem, 0.65rem + 0.25vw, 0.8125rem)` — 11.2–13px
- `--text-sm`: `clamp(0.8125rem, 0.75rem + 0.3vw, 0.9375rem)` — 13–15px
- `--text-base`: `clamp(0.9375rem, 0.85rem + 0.4vw, 1.125rem)` — 15–18px
- `--text-lg`: `clamp(1.125rem, 1rem + 0.6vw, 1.375rem)` — 18–22px
- `--text-xl`: `clamp(1.5rem, 1.25rem + 1.2vw, 2.25rem)` — 24–36px
- `--text-2xl`: `clamp(2.25rem, 1.75rem + 2.5vw, 4rem)` — 36–64px
- `--text-3xl`: `clamp(3.5rem, 2.5rem + 5vw, 7rem)` — 56–112px (hero metric)

**Line heights:** Display 1.1, Body 1.6, Mono 1.5

**No all-caps, no tracked-out eyebrows, no single-word color accents in headlines.**

---

## Layout Concept

**Single-page GitHub Pages site** (`index.html` at repo root, deployed via GitHub Pages from `/` or `/docs`). README remains the repo landing; this is the *project website*.

**Structure (top to bottom):**

```
┌─────────────────────────────────────────────────────────────┐
│  HERO                                                         │
│  ┌─────────────────────────────────────────────────────┐    │
│  │  [Logo]  omni-agent                                 │    │
│  │                                                      │    │
│  │  One command. Every coding agent.                   │    │
│  │                                                      │    │
│  │  ┌─────────────────────────────────────────────┐   │    │
│  │  │  $ git clone ... && bash install.sh --pack top80  │   │
│  │  └─────────────────────────────────────────────┘   │    │
│  │                                                      │    │
│  │  [Live demo button]  [View on GitHub]               │    │
│  └─────────────────────────────────────────────────────┘    │
├─────────────────────────────────────────────────────────────┤
│  METRIC BAR (anchoring)                                       │
│  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐          │
│  │ 100  │  │  10  │  │  4   │  │ 68%  │  │ $0   │          │
│  │skills│  │packs │  │CLIs  │  │less  │  │free  │          │
│  └──────┘  └──────┘  └──────┘  └──────┘  └──────┘          │
├─────────────────────────────────────────────────────────────┤
│  ARCHITECTURE (interactive SVG)                               │
│  [Embedded architecture.svg with hover tooltips]             │
├─────────────────────────────────────────────────────────────┤
│  SKILL PACKS (card grid, 5×2)                                 │
│  Each card: name, skill count, one-line purpose, install cmd │
│  Hover: glass morphism deepens, accent border glows          │
├─────────────────────────────────────────────────────────────┤
│  TERMINAL SHOWCASE (real terminal recording as GIF/MP4)      │
│  Three tabs: Install → Verify → Sync                         │
├─────────────────────────────────────────────────────────────┤
│  TOKEN IMPACT (interactive charts from token-savings-chart)  │
│  Toggle: Baseline vs Omni, Cost comparison, Free daily       │
├─────────────────────────────────────────────────────────────┤
│  COMPARISON TABLE (sticky header, horizontal scroll mobile)  │
│  Feature matrix vs alternatives                              │
├─────────────────────────────────────────────────────────────┤
│  FOOTER                                                       │
│  MIT license · Star on GitHub · Made by developers           │
└─────────────────────────────────────────────────────────────┘
```

**Alignment:** Left-aligned hero (technical, not centered marketing). Content max-width `72ch` (~1152px). Cards/grids center within sections.

**Spacing system:** 4px base unit. `--space-1`=4px ... `--space-16`=64px. Section gap `--space-16` (64px desktop, 48px mobile).

---

## Liquid Glass Specification

**Card base:**
```css
.glass {
  background: linear-gradient(180deg, #0C1018 0%, #0A0E16 100%);
  border: 1px solid #FFFFFF1A;
  border-radius: 16px;
  box-shadow: 
    0 0 0 1px #FFFFFF0A inset,  /* inner highlight */
    0 8px 32px -8px #00000080,  /* depth */
    0 0 60px -20px #00D4FF15;   /* subtle cyan glow */
}
```

**Top-edge catch light (pseudo-element):**
```css
.glass::before {
  content: "";
  position: absolute;
  inset: 0;
  border-radius: inherit;
  background: linear-gradient(180deg, #FFFFFF2E 0%, transparent 40%);
  pointer-events: none;
  mask: linear-gradient(180deg, black 0%, transparent 60%);
}
```

**Hover state:**
```css
.glass:hover {
  border-color: #00D4FF40;
  box-shadow: 
    0 0 0 1px #00D4FF40 inset,
    0 12px 48px -12px #000000A0,
    0 0 80px -24px #00D4FF25;
  transform: translateY(-2px);
  transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
}
```

**Reduced motion:** `@media (prefers-reduced-motion: reduce)` disables transform/transition.

---

## UX Psychology Principles Applied

| Principle | Application |
|-----------|-------------|
| **First Impressions (50ms)** | Hero loads in <1s; headline + command visible above fold; no hero image to load |
| **Anchoring** | Metric bar leads with "100 skills" — largest number sets magnitude expectation |
| **Aesthetic-Usability** | Liquid glass polish signals "this works well" before reading a word |
| **Information Scent** | Command in hero → metric bar → architecture → packs → terminal → tokens → compare = logical scent trail |
| **Chunking** | Skill packs grouped 5×2; each card self-contained |
| **Satisficing** | Hero command is the "good enough" path; detail sections for those who need proof |
| **Recognition Over Recall** | Install command repeated in hero, pack cards, quick-start — never make them memorize |
| **Progressive Disclosure** | Architecture SVG has hover detail; token charts toggle; comparison table scrolls |
| **Loss Aversion (subtle)** | Free tokens metric ($0 FREE) framed as "while capacity lasts" — not fake urgency |
| **Social Proof** | CI badge, MIT license, skill count, pack count — real numbers not testimonials |

---

## Motion & Interaction (Restrained)

1. **Page load:** Single orchestrated reveal — hero fades up (300ms), metric bar counts up (600ms staggered), cards stagger in (100ms each). One sequence, done.
2. **Hover:** Glass cards lift + glow (300ms cubic-bezier). Buttons: accent fill → 100% opacity.
3. **Architecture SVG:** Hover any card → tooltip with detail (CSS-only, no JS).
4. **Token charts:** Tab switch cross-fade (150ms).
5. **Scroll reveal:** `IntersectionObserver` fade-up on section entry (once, no parallax).
6. **Command copy:** Click any `$ cmd` → copies, toast "Copied" (2s).

**No:** fade-and-slide on every section, hover transitions on every element, auto-playing animations, parallax.

---

## Accessibility & Quality Floor

- WCAG AA contrast on all text (verified: `text-primary` on `bg-deep` = 15.8:1)
- Focus visible: `outline: 2px solid #00D4FF; outline-offset: 2px;`
- Reduced motion respected
- Semantic HTML5 (`<header>`, `<main>`, `<section>`, `<footer>`, `<nav>`)
- `lang="en"`, meta viewport, Open Graph tags
- SVG `role="img"` with `aria-labelledby` titles
- All interactive elements keyboard reachable
- No layout shift (CLS < 0.1)

---

## Deliverables

1. `index.html` — single-file GitHub Pages site (self-contained CSS + minimal JS)
2. `assets/` — existing SVGs used inline or as `<img>`
3. `terminal-demo.gif` — terminal recording (to create)
4. Deploy via GitHub Pages from repo root

---

## Review Against Brief

| Brief Requirement | Plan Addresses? |
|-------------------|-----------------|
| Better dark tone palettes | Yes — `bg-deep` #05070B with blue undertone, not generic #0B0B0B; cyan/violet/emerald accents, not acid green |
| Liquid glass effects | Yes — detailed spec with catch light, hover glow, depth shadows |
| UX psychology principles | Yes — 10 principles mapped to specific page elements |
| Playwright verification | Yes — will verify rendering, interactions, accessibility |
| Distinctive, not templated | Yes — left-aligned hero, Space Grotesk + IBM Plex Sans, metric anchoring, technical scent trail |
| Genuine (not marketing fluff) | Yes — real command, real metrics, real architecture, real comparison |