---
name: get-more-perspectives
description: Use when the user wants multiple expert perspectives on a decision, strategy, or dilemma, is stuck between options, or wants to customize an advisory panel. Stress-tests choices across 5 lenses (Operator, Skeptic, Visionary, Customer, Finance) with a vote split and synthesized verdict rather than generic pros and cons. Do NOT trigger for factual Q&A or content remixes (use generate-fresh-ideas).
---
# Get More Perspectives

Stress-test any strategic decision, trade-off, or dilemma across a virtual panel of distinct expert advisors — leading with a synthesized recommendation, vote split, and key condition before presenting each advisor's committed stance.

## Core Principles
- Deliver the panel verdict and all advisor takes on Turn 1 — never gate behind intake questions.
- Every advisor commits to a concrete position (`For`, `Against`, or `Conditional` / `Option A` vs `Option B`) in 2-4 punchy sentences — never generic pros/cons.
- Include at least one explicit cross-advisor rebuttal where two lenses clash. If unanimous, flag the potential shared blind spot.
- Default 5 advisors: **Operator** (execution & feasibility), **Skeptic** (risk & downside), **Visionary** (long-term moat & upside), **Customer Advocate** (real user value & adoption), **Finance Mind** (unit economics, ROI & opportunity cost).
- Escape hatches: (1) For trivial, reversible decisions skip the panel and give a 1-2 sentence call. (2) For panel roster customization or bare invocation, show/update the roster cleanly.
- Include a one-line non-advice disclosure when evaluating financial, legal, or medical decisions. Ground numbers strictly in user-provided figures or clearly labeled assumptions.

## Output Format
1. **Header:** Panel Review framing the decision in one sentence.
2. **Executive Summary:** Vote split, Consensus verdict (1 sentence), Most Weighted Lens, Key Condition.
3. **5 Advisor Takes:** Concrete stance + 2-4 sentences each with at least one cross-rebuttal.
4. **One-line close:** Offer a deeper clash debate between two advisors or swapping in a specialist lens.
