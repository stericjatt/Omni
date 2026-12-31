---
id: token-budget-tracker
name: Token Budget Tracker
description: Real-time token and cost tracking per model, per session, per project. Alerts at thresholds, exports reports, integrates with billing APIs.
category: observability
tags: [tokens, cost, tracking, budget, billing, analytics, monitoring]
version: 1.0.0
author: Omni Team
license: MIT
---

# Token Budget Tracker

Complete observability for LLM usage. Track tokens and dollars by model, session, project, skill, and agent. Alerts, reports, billing integration.

## Features

- **Real-time tracking**: Hooks into all 6 agents, captures every request/response
- **Multi-dimensional**: By model, session, project, skill, agent, user, time
- **Cost calculation**: Live pricing for OpenAI, Anthropic, Google, OpenRouter, local
- **Budget alerts**: Threshold warnings (daily, weekly, monthly, per-project)
- **Export reports**: CSV, JSON, markdown, Grafana/InfluxDB, Datadog
- **Billing API sync**: Pull actual costs from OpenAI, Anthropic, Google Cloud billing
- **Token receipts**: Per-request receipts with model, tokens, cost, latency, cache hit
- **Anomaly detection**: Spikes, unusual models, runaway loops
- **Team aggregation**: Roll up across team members, compare projects
- **Free tier tracking**: Monitor free tier usage (Gemini, OpenRouter, etc.)

## Installation

```bash
omni-agent skill install token-budget-tracker
omni-agent token-budget-tracker start --daemon
```

## Commands

| Command | Description |
|---------|-------------|
| `token-budget-tracker status` | Current session/project totals |
| `token-budget-tracker report` | Generate report (daily/weekly/monthly/custom) |
| `token-budget-tracker budget set <amount>` | Set budget with period |
| `token-budget-tracker budget alert <threshold>` | Configure alert thresholds |
| `token-budget-tracker export <format>` | Export data (csv/json/md/influx) |
| `token-budget-tracker models` | Breakdown by model |
| `token-budget-tracker skills` | Breakdown by skill |
| `token-budget-tracker agents` | Breakdown by agent |
| `token-budget-tracker anomalies` | Show detected anomalies |
| `token-budget-tracker daemon start/stop/status` | Background tracker |

## Configuration

```json
{
  "tokenBudgetTracker": {
    "storage": ".omni/token-tracker.sqlite",
    "budgets": {
      "daily": 10.00,
      "weekly": 50.00,
      "monthly": 200.00,
      "perProject": { "my-app": 30.00 }
    },
    "alerts": {
      "thresholds": [0.5, 0.75, 0.9, 1.0],
      "channels": ["desktop", "webhook", "email"],
      "webhookUrl": "https://hooks.example.com/budget"
    },
    "pricing": {
      "source": "auto",
      "custom": { "my-model": { "input": 0.001, "output": 0.003 } }
    },
    "billingSync": {
      "openai": { "enabled": true, "apiKey": "${OPENAI_API_KEY}" },
      "anthropic": { "enabled": true, "apiKey": "${ANTHROPIC_API_KEY}" },
      "google": { "enabled": true, "projectId": "my-project" }
    },
    "retentionDays": 90
  }
}
```

## Competitor Parity

- **AI Agent Skills**: Cost tracking skill → we add real-time, multi-agent, billing sync
- **Plexus**: Usage in desktop → we add CLI, daemon, exports, anomalies
- **Universal Agentic Setup**: Token-thrifty routing → we add full tracking + alerts
- **Refract**: Cost in role packs → we make it universal and queryable