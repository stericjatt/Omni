# Frequently Asked Questions

## General

### What is omni-agent?

omni-agent is a zero-touch setup tool that automatically configures **OpenCode**, **Antigravity (AGY)**, **Claude Code**, and **Codex CLI** with curated skills, free models via OmniRoute and OpenRouter, and Playwright MCP — all with a single command.

### Is this a fork of another project?

No. This is an original project that curates skills from various upstream GitHub repositories. It does not redistribute third-party code — it clones upstream repos at install time so you always get the latest version directly from each author under their own license.

### What license is this project?

MIT License for all original code, configs, and custom skills in this repository. Upstream skills remain under their respective licenses. See `LICENSE` and `skills-manifest.json`.

### Do I need all four CLIs installed?

No. The installer detects what you have and configures only those. You can also force specific targets with `--targets opencode,agy`.

---

## Installation

### Can I preview what will change before installing?

Yes:
```bash
./install.sh --pack top80 --dry-run
```
This shows all actions without writing any files.

### What does `--no-omniroute` do?

Skips auto-installing and starting OmniRoute. Use this if:
- You already have OmniRoute running
- You want to use a different router
- You're offline or npm is unavailable

### Can I run the installer multiple times?

Yes. It's idempotent:
- Configs are merged non-destructively
- Existing skills are backed up and replaced
- Backups are timestamped (`.bak.YYYYMMDD_HHMMSS`)

### How do I update to latest upstream skills?

Re-run the installer:
```bash
./install.sh --pack top80
```
It clones with `--depth 1`, so each run fetches the latest commit from each upstream repo.

### What if I already have custom configs?

The installer:
1. Backs up your configs (`.bak.YYYYMMDD_HHMMSS`)
2. Merges new providers/models non-destructively
3. Preserves your existing settings

To restore: `./scripts/rollback.sh`

---

## OmniRoute & Models

### What is OmniRoute?

A local AI router (`http://127.0.0.1:20128`) that aggregates multiple model providers (Ollama, local models, cloud APIs) behind a single OpenAI-compatible endpoint. See [omniroute/omniroute](https://github.com/omniroute/omniroute).

### Do I need an API key for OmniRoute?

No. The default key is `sk_omniroute` (no auth required for local). The installer adds `OMNIROUTE_API_KEY` to your shell profile.

### Do I need an OpenRouter API key?

Optional. Without it, you still get OmniRoute models. With `OPENROUTER_API_KEY`, you unlock 7 additional free models. Get a key at [openrouter.ai/keys](https://openrouter.ai/keys).

### Why are some models rate-limited?

OpenRouter `:free` models have provider-enforced limits (typically 20 req/min, daily caps). This is not an OmniRoute limit. See [Model Compatibility](model-compatibility.md#rate-limits).

### How do I use local models (Ollama, etc.)?

Configure them in OmniRoute, then they'll appear in `auto/*` combos. Or add a custom provider in OpenCode/AGY config.

### Can I change the default model?

Yes. After install, edit the config:
- OpenCode: `~/.config/opencode/opencode.json` → `"model": "omniroute/auto/glm"`
- AGY: `~/.gemini/config/config.json` → `"defaultModelId": "auto/glm"`

Or re-run `scripts/sync-models.py` to auto-pick a working default.

---

## Skills

### What's the difference between custom and upstream skills?

| Type | Count | Location | License |
|------|-------|----------|---------|
| Custom | 82 | `custom-skills/` | MIT (this repo) |
| Upstream | 28 available (top80 uses up to 18) | Cloned at install | Various (see manifest) |

Custom skills are authored in this repo. Upstream skills are pulled from GitHub at install time.

### Can I add my own skills?

Yes. Two ways:

1. **Add to `custom-skills/`** — Create a directory with `SKILL.md`, re-run install
2. **Add to `skills-manifest.json`** — Add entry with repo URL, path, and name

### Why are some skills missing after install?

Possible causes:
- Upstream repo clone failed (network, repo moved)
- Skill path in manifest doesn't match repo structure
- `top80` installs 82 custom + up to 18 upstream skills = 100 skills (top80 caps at 100; 100 - 82 custom = 18 upstream max)

Check `./scripts/doctor.sh` output for errors.

### How do I use a skill?

Skills are loaded automatically by each CLI. In your agent conversation, reference the skill by name or let the agent auto-select based on task.

Example (AGY):
```
> Use the first-principles-deconstructor skill to analyze this problem
```

---

## Troubleshooting

### Install fails with "command not found"

Ensure dependencies are installed:
```bash
# Node.js + npm
# Python 3.8+
# git
```

### OmniRoute won't start

```bash
# Check if port 20128 is in use
lsof -i :20128

# Check logs
cat /tmp/omniroute.log

# Manual start
npm install -g omniroute
omniroute
```

### JSON parse error in config

```bash
# Restore from backup
./scripts/rollback.sh

# Re-run install
./install.sh --pack top80
```

### Skills not loading in CLI

1. Verify skills directory exists and has `SKILL.md`:
   ```bash
   ls ~/.config/opencode/skills/your-skill/SKILL.md
   ```
2. Restart the CLI
3. Check CLI-specific skill loading docs

### "Permission denied" on scripts

```bash
chmod +x install.sh scripts/*.sh scripts/*.py
```

---

## Advanced

### Can I use this in CI/CD?

Yes, with `--dry-run` for validation, or full install in a container with the target CLIs pre-installed.

### How do I contribute?

See [CONTRIBUTING.md](../CONTRIBUTING.md).

### Where do I report bugs?

GitHub Issues: https://github.com/stericjatt/Omni/issues

### Can I use omni-agent commercially?

Yes, MIT license permits commercial use. Upstream skills have their own licenses — check each before commercial redistribution.

### Does this work on Windows?

The installer is bash-based (Linux/macOS/WSL). On native Windows, use WSL2 or Git Bash.

### How do I uninstall?

1. Restore configs: `./scripts/rollback.sh`
2. Remove skills directories:
   ```bash
   rm -rf ~/.config/opencode/skills ~/.gemini/skills ~/.claude/skills ~/.codex/skills
   ```
3. Remove OmniRoute (if installed): `npm uninstall -g omniroute`
4. Remove shell profile entries for `OMNIROUTE_API_KEY`

---

## Still Have Questions?

- Check other docs in `/docs`
- Search GitHub Issues
- Open a new issue with details