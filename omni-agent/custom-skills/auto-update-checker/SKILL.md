---
id: auto-update-checker
name: Auto Update Checker
description: Automatically checks for skill updates from upstream repos, notifies on new versions, and enables one-click updates. Supports scheduled checks and changelog previews.
category: maintenance
tags: [update, automation, skills, github, maintenance]
version: 1.0.0
author: Omni Team
license: MIT
---

# Auto Update Checker

Automatically monitors upstream skill repositories for updates, presents changelogs, and enables safe one-click updates with rollback.

## Features

- **Scheduled checks**: Daily/weekly automatic scan of all installed skill sources
- **Changelog preview**: Shows what changed before updating (commits, releases, breaking changes)
- **One-click update**: Update single skill or all skills with `omni-agent skill update <name>`
- **Rollback safety**: Automatic backup before updates, instant rollback on failure
- **Selective updates**: Pin skills to specific versions, ignore pre-releases
- **Cross-agent**: Works for opencode, agy, claude, codex, cursor, gemini skill dirs
- **Notification hooks**: Desktop notify, webhook, email, Slack on updates available

## Installation

```bash
omni-agent skill install auto-update-checker
omni-agent auto-update-checker enable --schedule daily
omni-agent auto-update-checker check --all
```

## Commands

| Command | Description |
|---------|-------------|
| `auto-update-checker check` | Check all skills for updates |
| `auto-update-checker check <skill>` | Check specific skill |
| `auto-update-checker update` | Update all outdated skills |
| `auto-update-checker update <skill>` | Update specific skill |
| `auto-update-checker schedule` | Configure check schedule |
| `auto-update-checker pin <skill>@<version>` | Pin skill to version |
| `auto-update-checker unpin <skill>` | Remove version pin |
| `auto-update-checker log` | Show update history |
| `auto-update-checker rollback <skill>` | Rollback last update |

## Configuration

```json
{
  "autoUpdateChecker": {
    "schedule": "daily",
    "checkTime": "03:00",
    "notify": ["desktop", "webhook"],
    "webhookUrl": "https://hooks.example.com/skills",
    "includePrereleases": false,
    "autoUpdate": false,
    "backupDir": ".omni/backups",
    "maxBackups": 10,
    "ignoredSkills": ["custom-fork"]
  }
}
```

## Competitor Parity

- **AI Agent Skills**: `sync --check`, weekly stale-skill check → matched + scheduling
- **Plexus**: One-click skill updates, auto-snapshot before update → matched + rollback
- **Universal Agentic Setup**: Dry-run by default, idempotent → matched
- **Refract**: 184 commands including update → we add focused update CLI