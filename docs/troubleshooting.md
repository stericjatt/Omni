# Troubleshooting Guide

## Common Issues

### "No target agent directories detected"

**Cause**: None of the target CLIs or config directories were found.

**Fix**:
1. Install at least one CLI first:
   ```bash
   npm install -g opencode  # or agy, claude, codex
   ```
2. Or force specific targets:
   ```bash
   ./install.sh --targets opencode,agy
   ```

### OmniRoute Never Goes Live

**Cause**: OmniRoute failed to start or isn't reachable on `http://127.0.0.1:20128`.

**Check**:
```bash
# Check if OmniRoute binary exists
which omniroute

# Check logs
cat /tmp/omniroute.log

# Manually start OmniRoute
npm install -g omniroute
omniroute
```

**Fix**:
```bash
# Skip auto-install and start manually
./install.sh --no-omniroute
omniroute

# Or install OmniRoute globally first
npm install -g omniroute
./install.sh --no-omniroute
```

### "Invalid pack 'X'"

**Cause**: Pack name doesn't match `skills-manifest.json`.

**Fix**: Use one of these pack names:
- `top80` (default)
- `minimal`
- `builder`
- `creator`
- `all`
- `token-optimized`
- `precision`
- `swarm-ready`
- `learning`
- `vibecoder`

```bash
./install.sh --pack top80
```

### Skills Missing After Install

**Cause**: Upstream repo clone failed or skill path doesn't exist.

**Check**:
```bash
# Run doctor to see detailed output
./scripts/doctor.sh
```

**Fix**:
```bash
# Re-run install
./install.sh --pack top80

# Check skills-manifest.json for repo URLs and paths
cat skills-manifest.json
```

### JSON Validation Errors

**Cause**: Corrupted config file.

**Fix**:
```bash
# Restore from backup
./scripts/rollback.sh

# Re-run install
./install.sh --pack top80
```

### Rate-Limit / 429 Errors

**Cause**: Free tier rate limits on OpenRouter `:free` models.

**Understanding**:
- OpenRouter `:free` models are throttled (typically 20 requests/minute, daily caps)
- OmniRoute failover rotates providers, but sustained heavy use will hit ceilings

**Fix**:
1. Reduce concurrency (fewer parallel tasks)
2. Switch to local models when available
3. Plan bulk work in batches
4. Set `OPENROUTER_API_KEY` for additional capacity tiers

```bash
# Set your OpenRouter key (optional)
export OPENROUTER_API_KEY="your-key-here"
```

### Playwright MCP Not Working

**Cause**: MCP server not registered or command failed.

**Check**:
```bash
# Verify Playwright MCP is installed
npx -y @playwright/mcp@latest --version

# Check if registered for Claude Code
claude mcp list
```

**Fix**:
```bash
# Re-run install to register Playwright MCP
./install.sh --pack top80 --targets claude

# Or register manually for Claude Code
claude mcp add playwright npx -- -y @playwright/mcp@latest
```

### AGY Model List Empty or Invalid

**Cause**: `sync-models.py` failed to fetch or validate models.

**Check**:
```bash
# Check OmniRoute is live
curl http://127.0.0.1:20128/v1/models

# Run sync manually with debug
python3 scripts/sync-models.py
```

**Fix**:
```bash
# Ensure OmniRoute is running
omniroute

# Re-sync models
python3 scripts/sync-models.py

# Restore config from backup if corrupted
./scripts/rollback.sh
```

### Config Files Not Being Updated

**Cause**: Dry-run mode or backup protection.

**Check**:
```bash
# Verify dry-run is not active
./install.sh --pack top80 --dry-run  # Shows preview without changes
```

**Fix**:
```bash
# Run without --dry-run
./install.sh --pack top80
```

### Shell Profile Not Updated

**Cause**: Backup exists or profile read-only.

**Check**:
```bash
# Check if OMNIROUTE_API_KEY is in profile
grep OMNIROUTE_API_KEY ~/.bashrc ~/.zshrc
```

**Fix**:
```bash
# Manually add to shell profile
echo 'export OMNIROUTE_API_KEY="${OMNIROUTE_API_KEY:-sk_omniroute}"' >> ~/.bashrc
source ~/.bashrc
```

### Skills Directory Not Created

**Cause**: Insufficient permissions or parent directory doesn't exist.

**Check**:
```bash
# Check permissions
ls -la ~/.config/opencode/
ls -la ~/.gemini/

# Verify target directory exists
mkdir -p ~/.config/opencode/skills
```

**Fix**:
```bash
# Create directories manually
mkdir -p ~/.config/opencode/skills
mkdir -p ~/.gemini/skills
chmod -R 755 ~/.config/opencode ~/.gemini
```

## Debugging Commands

### Check Environment

```bash
# Verify dependencies
./scripts/doctor.sh

# Check installed CLIs
which opencode agy claude codex omniroute
```

### Check OmniRoute Health

```bash
# Test OmniRoute API
curl http://127.0.0.1:20128/v1/models

# Test specific model
curl -X POST http://127.0.0.1:20128/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer sk_omniroute" \
  -d '{"model":"auto/llama","messages":[{"role":"user","content":"OK"}],"max_tokens":32}'
```

### Check Config Files

```bash
# Validate JSON
cat ~/.config/opencode/opencode.json | jq .

# Check AGY config
cat ~/.gemini/config/config.json | jq .

# Verify skills directory
ls -la ~/.config/opencode/skills/
ls -la ~/.gemini/skills/
```

### Check Logs

```bash
# OmniRoute log
cat /tmp/omniroute.log

# Install script output
./install.sh --pack top80 2>&1 | tee install.log
```

## Getting Help

- **GitHub Issues**: https://github.com/stericjatt/Omni/issues
- **Documentation**: See other docs in `/docs` directory
- **OmniRoute**: https://github.com/omniroute/omniroute
- **OpenRouter**: https://openrouter.ai/docs