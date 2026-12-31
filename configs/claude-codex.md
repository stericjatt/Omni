# Claude Code & Codex CLI Setup

## 1. Shared Execution Rules
Copy `configs/AGENTS.md` to:
- **Claude Code:** `~/.claude/CLAUDE.md`
- **Codex CLI:** `~/.codex/AGENTS.md`

## 2. Skills Directory
Copy installed skills from `~/.config/opencode/skills/*` into:
- **Claude Code:** `~/.claude/skills/`
- **Codex CLI:** `~/.codex/skills/`

## 3. Playwright MCP
Add to your MCP config:
```json
{
  "mcpServers": {
    "playwright": {
      "command": "npx",
      "args": ["-y", "@playwright/mcp@latest"]
    }
  }
}
```
For Claude Code CLI:
```bash
claude mcp add playwright npx -- -y @playwright/mcp@latest
```

## 4. Free-Tier Routing
Export `OPENROUTER_API_KEY` from https://openrouter.ai/keys (no credit card required for `:free` models) or start a local router such as OmniRoute on `http://127.0.0.1:20128/v1`.
