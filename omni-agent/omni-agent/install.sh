#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACK="top80"
TARGETS="auto"
DRY_RUN=0
USE_OMNIROUTE=1

usage() {
  cat << 'HELP'
Usage: ./install.sh [--pack top80|minimal|builder|creator|all] [--targets auto|opencode,agy,claude,codex] [--no-omniroute] [--dry-run]

Fully automated setup: installs curated GitHub skills, custom MIT skills,
shared Frontier Execution Loop AGENTS.md, OmniRoute + OpenRouter :free models,
Playwright MCP, live model sync, and runs doctor verification.
HELP
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --pack) PACK="$2"; shift 2 ;;
    --targets) TARGETS="$2"; shift 2 ;;
    --no-omniroute) USE_OMNIROUTE=0; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown flag: $1"; usage; exit 1 ;;
  esac
done

echo "omni-agent installer | pack=$PACK | targets=$TARGETS | omniroute=$USE_OMNIROUTE | dry_run=$DRY_RUN"

python3 - "$SCRIPT_DIR" "$PACK" "$TARGETS" "$DRY_RUN" "$USE_OMNIROUTE" << 'PY'
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.request
from datetime import datetime
from pathlib import Path

repo_dir = Path(sys.argv[1])
pack = sys.argv[2]
targets_arg = sys.argv[3]
dry_run = sys.argv[4] == "1"
use_omniroute = sys.argv[5] == "1"

manifest = json.loads((repo_dir / "skills-manifest.json").read_text(encoding="utf-8"))
if pack not in manifest["packs"]:
    raise SystemExit(f"Invalid pack '{pack}'. Choose from: {', '.join(manifest['packs'])}")

selected_ids = set(manifest["packs"][pack])
home = Path.home()
ts = datetime.now().strftime("%Y%m%d_%H%M%S")

# 1. Detect targets
mapping = {
    "opencode": home / ".config/opencode/skills",
    "agy": home / ".gemini/skills",
    "claude": home / ".claude/skills",
    "codex": home / ".codex/skills",
}
target_dirs = {}
if targets_arg == "auto":
    if (home / ".config/opencode").exists() or shutil.which("opencode"):
        target_dirs["opencode"] = mapping["opencode"]
    if (home / ".gemini").exists() or shutil.which("agy"):
        target_dirs["agy"] = mapping["agy"]
    if (home / ".claude").exists() or shutil.which("claude"):
        target_dirs["claude"] = mapping["claude"]
    if (home / ".codex").exists() or shutil.which("codex"):
        target_dirs["codex"] = mapping["codex"]
else:
    for t in [x.strip() for x in targets_arg.split(",") if x.strip()]:
        if t in mapping:
            target_dirs[t] = mapping[t]

if not target_dirs:
    print("No target agent directories detected. Pass --targets opencode,agy to force.")
    sys.exit(0)

print("Targets:", {k: str(v) for k, v in target_dirs.items()})
if dry_run:
    print("Would install/start OmniRoute:", use_omniroute)
    print("Would merge OpenRouter :free models + Playwright MCP into OpenCode/AGY configs")
    print("Selected upstream skills:", sorted(selected_ids))
    print("Dry run complete — no files written.")
    sys.exit(0)

def backup(path: Path):
    if path.exists():
        shutil.copy2(path, f"{path}.bak.{ts}")

def omniroute_live(url="http://127.0.0.1:20128/v1/models"):
    try:
        with urllib.request.urlopen(url, timeout=2) as r:
            return r.status == 200
    except Exception:
        return False

# 2. Install & start OmniRoute automatically if requested
if use_omniroute:
    if not omniroute_live():
        omni_bin = shutil.which("omniroute")
        if not omni_bin and shutil.which("npm"):
            print("[omniroute] Installing globally via npm ...")
            subprocess.run(["npm", "install", "-g", "omniroute"], check=False)
            omni_bin = shutil.which("omniroute")
        if omni_bin:
            print("[omniroute] Starting local router on http://127.0.0.1:20128 ...")
            with open("/tmp/omniroute.log", "ab") as logf:
                subprocess.Popen([omni_bin], stdout=logf, stderr=logf, start_new_session=True)
            for _ in range(15):
                if omniroute_live():
                    print("[omniroute] Live!")
                    break
                time.sleep(1)
        else:
            print("[omniroute] Skipped auto-install (npm or permissions unavailable).")
    else:
        print("[omniroute] Already live on http://127.0.0.1:20128")

# 3. Export OMNIROUTE_API_KEY placeholder cleanly to shell profile if unset
rc_modified = []
for rc_name in (".bashrc", ".zshrc"):
    rc = home / rc_name
    if rc.exists():
        content = rc.read_text(encoding="utf-8", errors="ignore")
        if "OMNIROUTE_API_KEY" not in content:
            backup(rc)
            with rc.open("a", encoding="utf-8") as f:
                f.write('\n# Added by omni-agent\nexport OMNIROUTE_API_KEY="${OMNIROUTE_API_KEY:-sk_omniroute}"\n')
            print(f"[env] Added OMNIROUTE_API_KEY default to {rc}")
            rc_modified.append(str(rc))

# 4. Non-destructively merge OmniRoute, OpenRouter :free & Playwright MCP into configs
tpl_oc = json.loads((repo_dir / "configs/opencode.template.json").read_text(encoding="utf-8"))
if "opencode" in target_dirs:
    oc_path = home / ".config/opencode/opencode.json"
    oc_path.parent.mkdir(parents=True, exist_ok=True)
    backup(oc_path)
    try:
        oc = json.loads(oc_path.read_text(encoding="utf-8")) if oc_path.exists() else {}
    except Exception:
        oc = {}
    oc.setdefault("$schema", tpl_oc["$schema"])
    oc.setdefault("provider", {})
    for pname, pval in tpl_oc["provider"].items():
        if pname not in oc["provider"]:
            oc["provider"][pname] = pval
        else:
            oc["provider"][pname].setdefault("models", {})
            for mk, mv in pval.get("models", {}).items():
                oc["provider"][pname]["models"].setdefault(mk, mv)
    oc.setdefault("mcp", {})
    oc["mcp"].setdefault("playwright", tpl_oc["mcp"]["playwright"])
    oc.setdefault("model", tpl_oc["model"])
    oc_path.write_text(json.dumps(oc, indent=2) + "\n", encoding="utf-8")
    print(f"[opencode] Merged OmniRoute + OpenRouter :free + Playwright MCP -> {oc_path}")

if "agy" in target_dirs:
    agy_cfg_path = home / ".gemini/config/config.json"
    agy_cfg_path.parent.mkdir(parents=True, exist_ok=True)
    backup(agy_cfg_path)
    try:
        agy_cfg = json.loads(agy_cfg_path.read_text(encoding="utf-8")) if agy_cfg_path.exists() else {}
    except Exception:
        agy_cfg = {}
    if use_omniroute:
        agy_cfg.setdefault("gateway", {})
        agy_cfg["gateway"].update({
            "enabled": True,
            "url": "http://127.0.0.1:20128",
            "apiKey": os.environ.get("OMNIROUTE_API_KEY", "sk_omniroute"),
            "wireProtocol": "openai",
        })
    agy_cfg_path.write_text(json.dumps(agy_cfg, indent=2) + "\n", encoding="utf-8")

    agy_mcp_path = home / ".gemini/config/mcp_config.json"
    backup(agy_mcp_path)
    raw = agy_mcp_path.read_text(encoding="utf-8").strip() if agy_mcp_path.exists() else ""
    agy_mcp = json.loads(raw) if raw else {}
    agy_mcp.setdefault("mcpServers", {})
    agy_mcp["mcpServers"].setdefault("playwright", {"command": "npx", "args": ["-y", "@playwright/mcp@latest"]})
    agy_mcp_path.write_text(json.dumps(agy_mcp, indent=2) + "\n", encoding="utf-8")
    print(f"[agy] Merged OmniRoute gateway + Playwright MCP -> {agy_cfg_path}, {agy_mcp_path}")

if "claude" in target_dirs:
    if use_omniroute:
        claude_settings_path = home / ".claude/settings.json"
        claude_settings_path.parent.mkdir(parents=True, exist_ok=True)
        backup(claude_settings_path)
        try:
            claude_cfg = json.loads(claude_settings_path.read_text(encoding="utf-8")) if claude_settings_path.exists() else {}
        except Exception:
            claude_cfg = {}
        claude_cfg.setdefault("env", {})
        claude_cfg["env"].setdefault("ANTHROPIC_BASE_URL", "http://127.0.0.1:20128")
        claude_cfg["env"].setdefault("ANTHROPIC_AUTH_TOKEN", os.environ.get("OMNIROUTE_API_KEY", "sk_omniroute"))
        claude_settings_path.write_text(json.dumps(claude_cfg, indent=2) + "\n", encoding="utf-8")
        print(f"[claude] Merged OmniRoute ANTHROPIC_BASE_URL -> {claude_settings_path}")
    if shutil.which("claude"):
        subprocess.run(["claude", "mcp", "add", "playwright", "npx", "--", "-y", "@playwright/mcp@latest"], check=False)

# 5. Install custom MIT skills & AGENTS.md
for label, sdir in target_dirs.items():
    sdir.mkdir(parents=True, exist_ok=True)
    for cs in (repo_dir / "custom-skills").iterdir():
        if cs.is_dir() and (cs / "SKILL.md").is_file():
            dst = sdir / cs.name
            if dst.exists():
                backup_dir = Path(f"{dst}.bak.{ts}")
                if dst.is_dir():
                    shutil.move(str(dst), str(backup_dir))
                else:
                    shutil.move(str(dst), str(backup_dir))
            shutil.copytree(cs, dst)

agents_map = {
    "opencode": home / ".config/opencode/AGENTS.md",
    "agy": home / ".gemini/config/AGENTS.md",
    "claude": home / ".claude/CLAUDE.md",
    "codex": home / ".codex/AGENTS.md",
}
for label in target_dirs:
    dest = agents_map[label]
    dest.parent.mkdir(parents=True, exist_ok=True)
    backup(dest)
    shutil.copy2(repo_dir / "configs/AGENTS.md", dest)
    print(f"[{label}] Installed AGENTS.md -> {dest}")

# 6. Clone unique upstream repos once and copy selected skills
cloned = {}
upstream_installed = 0
upstream_cap = manifest.get("top80_max_upstream_skills") if pack == "top80" else None
with tempfile.TemporaryDirectory(prefix="omni-agent-") as tmp:
    tmp_path = Path(tmp)
    for entry in manifest["skills"]:
        if entry["id"] not in selected_ids:
            continue
        url = entry["repo"]
        if url not in cloned:
            dest_repo = tmp_path / f"repo_{len(cloned)}"
            print(f"Cloning {url} ...")
            res = subprocess.run(["git", "clone", "--depth", "1", url, str(dest_repo)], capture_output=True, text=True)
            if res.returncode != 0:
                print(f"  [SKIP] Failed to clone {url}: {res.stderr.strip()[:120]}")
                cloned[url] = None
                continue
            cloned[url] = dest_repo
        src_root = cloned[url]
        if not src_root:
            continue
        mode = entry["path"]
        if mode == "auto-skill":
            matches = list(src_root.rglob("SKILL.md"))
            src_dirs = [(matches[0].parent, entry["name"])] if matches else []
        elif mode == "all-skills":
            src_dirs = [(p.parent, p.parent.name) for p in src_root.rglob("SKILL.md") if ".git" not in p.parts]
        elif mode.startswith("all-skills-prefixed:"):
            prefix = mode.split(":", 1)[1]
            src_dirs = [(p.parent, f"{prefix}{p.parent.name}") for p in src_root.rglob("SKILL.md") if ".git" not in p.parts]
        else:
            p = src_root / mode
            src_dirs = [(p, entry["name"])] if (p / "SKILL.md").is_file() else []

        for src_d, out_name in src_dirs:
            if upstream_cap is not None and upstream_installed >= upstream_cap:
                break
            for label, sdir in target_dirs.items():
                actual_src = src_d
                if label == "agy" and entry.get("alt_path_agy"):
                    alt = src_root / entry["alt_path_agy"]
                    if (alt / "SKILL.md").is_file():
                        actual_src = alt
                dst = sdir / out_name
                if dst.exists():
                    shutil.move(str(dst), f"{dst}.bak.{ts}")
                shutil.copytree(actual_src, dst, ignore=shutil.ignore_patterns(".git"))
            upstream_installed += 1
        print(f"  [OK] {entry['id']} ({len(src_dirs)} skill folder(s))")

print(f"Installed {len(list((target_dirs[list(target_dirs)[0]]).iterdir()))} total skills in target dir")
print(f"Upstream skills installed: {upstream_installed}")
print(f"Custom skills installed: {len([cs for cs in (repo_dir / 'custom-skills').iterdir() if cs.is_dir() and (cs / 'SKILL.md').is_file()])}")

# 7. Auto-sync live models if OmniRoute is reachable
if use_omniroute and omniroute_live():
    subprocess.run([sys.executable, str(repo_dir / "scripts/sync-models.py")], check=False)

# 8. Auto-run doctor verification
subprocess.run([str(repo_dir / "scripts/doctor.sh")], check=False)
PY
