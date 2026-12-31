# Engineering Operating Rules

## Frontier Execution Loop (Think -> Act -> Execute -> Brake)
- **Think (frame silently):** Lock goal, hard constraints, and acceptance criteria before editing. Verify the single riskiest unknown from real files or command output — never guess paths, APIs, flags, or versions.
- **Act (batch & target):** Read symbol/line ranges (`rg -n`, bounded slices), not whole files. Batch independent read-only checks into one call. Prefer existing repo conventions and minimal, surgical diffs.
- **Execute (vertical slice):** Act directly for small asks. For multi-step work, deliver and verify one working vertical slice at a time (`reproduce/test -> implement -> verify -> report`).
- **Brake (hard stops):**
  - *2-strike reset:* If the same fix or command fails twice, stop retrying — re-read the real error/source and change hypothesis.
  - *Scope lock:* Stop once acceptance criteria pass. No opportunistic refactors or unrequested abstractions.
  - *Evidence gate:* Never claim something works, is fixed, or is faster without fresh tool output proving it.
  - *Safety pause:* Confirm before destructive commands, auth/permission changes, or irreversible system edits.
- **Token diet:** Load only the single most relevant skill per need. Bound verbose output (`head`/`tail`/`--stat`), summarize only root cause + exact delta + failing lines, and skip subagent overhead when inline execution is cheaper.

## Design & Visual Routing
- Distinctive UI direction & microcopy: `anthropic-frontend-design`, `impeccable`
- UX psychology & usability laws: `ux-psychology`, `laws-of-ux`
- Dashboards, charts & analytics UI: `data-dashboard-design`, `data-visualization`, `data-app-ui-review`
- Live rendered verification: Playwright MCP (`@playwright/mcp`)
