#!/usr/bin/env bash
# omni-agent installer - cross-platform (Linux, macOS, Windows via Git Bash/WSL)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/scripts/platform.sh"

PACK="top80"
TARGETS="auto"
DRY_RUN=0
USE_OMNIROUTE=1
SWARM=0
DASHBOARD=0
TEAM_CONFIG=0
DESKTOP_DASHBOARD=0
PARALLEL_CLONES=8
CACHE_DIR="${OMNI_AGENT_CACHE:-$HOME/.cache/omni-agent}"
NO_CACHE=0
BASE_URL="${OMNIROUTE_BASE_URL:-http://127.0.0.1:20128}"
API_KEY="${OMNIROUTE_API_KEY:-sk_omniroute}"

usage() {
  cat << 'HELP'
Usage: ./install.sh [--pack top80|minimal|builder|creator|all|token-optimized|precision|swarm-ready|learning|vibecoder] 
                    [--targets auto|opencode,agy,claude,codex] [--no-omniroute] [--dry-run] [--swarm] [--dashboard]
                    [--team-config] [--desktop-dashboard] [--parallel N] [--cache-dir DIR] [--no-cache]

Fully automated setup: installs curated GitHub skills, custom MIT skills,
shared Frontier Execution Loop AGENTS.md, OmniRoute + OpenRouter :free models,
Playwright MCP, live model sync with cross-CLI model translation, and runs doctor verification.

Options:
  --pack              Skill pack to install (default: top80)
  --targets           Target agents (default: auto)
  --no-omniroute      Disable OmniRoute gateway
  --dry-run           Preview changes without applying
  --swarm             Install swarm orchestrator
  --dashboard         Install terminal dashboard
  --team-config       Enable team config synchronization (Plexus-style)
  --desktop-dashboard Enable desktop dashboard integration
  --parallel N        Max parallel git clones (default: 8)
  --cache-dir DIR     Cache directory for cloned repos (default: ~/.cache/omni-agent)
  --no-cache          Disable cache, always fresh clone
  --help, -h          Show this help
HELP
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --pack) [[ $# -ge 2 ]] || { echo "Error: --pack needs a value (try --help)" >&2; exit 1; }; PACK="$2"; shift 2 ;;
    --targets) [[ $# -ge 2 ]] || { echo "Error: --targets needs a value (try --help)" >&2; exit 1; }; TARGETS="$2"; shift 2 ;;
    --no-omniroute) USE_OMNIROUTE=0; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --swarm) SWARM=1; shift ;;
    --dashboard) DASHBOARD=1; shift ;;
    --team-config) TEAM_CONFIG=1; shift ;;
    --desktop-dashboard) DESKTOP_DASHBOARD=1; shift ;;
    --parallel) [[ $# -ge 2 ]] || { echo "Error: --parallel needs a value (try --help)" >&2; exit 1; }; PARALLEL_CLONES="$2"; shift 2 ;;
    --cache-dir) [[ $# -ge 2 ]] || { echo "Error: --cache-dir needs a value (try --help)" >&2; exit 1; }; CACHE_DIR="$2"; shift 2 ;;
    --no-cache) NO_CACHE=1; CACHE_DIR=""; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Error: unknown flag: $1 (try --help)"; usage; exit 1 ;;
  esac
done

# Timer functions
timer_start() { echo $(date +%s.%N); }
timer_elapsed() { echo "$(echo "$(date +%s.%N) - $1" | bc -l 2>/dev/null || echo "0")"; }
format_time() { printf "%.2fs" "$1"; }

START_TOTAL=$(timer_start)
echo "omni-agent installer | pack=$PACK | targets=$TARGETS | omniroute=$USE_OMNIROUTE | swarm=$SWARM | dashboard=$DASHBOARD | team-config=$TEAM_CONFIG | desktop-dashboard=$DESKTOP_DASHBOARD | dry_run=$DRY_RUN | parallel=$PARALLEL_CLONES"
echo "Platform: $PLATFORM_OS ($PLATFORM_ARCH)"

PYTHON_CMD="$(get_python_cmd)"
export PYTHON_CMD

# Pass monotonic start time to Python
PY_START=$("$PYTHON_CMD" -c "import time; print(time.perf_counter())")

"$PYTHON_CMD" - "$SCRIPT_DIR" "$PACK" "$TARGETS" "$DRY_RUN" "$USE_OMNIROUTE" "$SWARM" "$DASHBOARD" "$TEAM_CONFIG" "$DESKTOP_DASHBOARD" "$PARALLEL_CLONES" "$CACHE_DIR" "$NO_CACHE" "$PY_START" "$BASE_URL" "$API_KEY" << 'PYEOF'
import json
import os
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime
from pathlib import Path
import re

repo_dir = Path(sys.argv[1])
pack = sys.argv[2]
targets_arg = sys.argv[3]
dry_run = sys.argv[4] == "1"
use_omniroute = sys.argv[5] == "1"
swarm = sys.argv[6] == "1"
dashboard = sys.argv[7] == "1"
team_config = sys.argv[8] == "1"
desktop_dashboard = sys.argv[9] == "1"
parallel_clones = int(sys.argv[10])
cache_dir = sys.argv[11]
no_cache = sys.argv[12] == "1"
start_total = float(sys.argv[13])
BASE_URL = sys.argv[14]
API_KEY = sys.argv[15]

manifest = json.loads((repo_dir / "skills-manifest.json").read_text(encoding="utf-8"))
if pack not in manifest["packs"]:
    raise SystemExit(f"Invalid pack '{pack}'. Choose from: {', '.join(manifest['packs'])}")

selected_ids = set(manifest["packs"][pack])

# On Windows, npm/omniroute/claude are .cmd shims: run them through cmd.exe
CMD = [os.environ.get("COMSPEC", "cmd.exe"), "/c"] if os.name == "nt" else []

# Cross-platform home and config detection
def _native_path(path):
    """Convert a Git Bash path like /c/Users/x to C:/Users/x on Windows."""
    if not path or os.name != "nt" or not path.startswith("/"):
        return path
    import re as _re
    m = _re.match(r"^/([a-zA-Z])/(.*)$", path)
    if m:
        return f"{m.group(1).upper()}:/{m.group(2)}"
    cygpath = shutil.which("cygpath")
    if cygpath:
        try:
            res = subprocess.run([cygpath, "-w", path], capture_output=True, text=True, timeout=10)
            if res.returncode == 0 and res.stdout.strip():
                return res.stdout.strip()
        except Exception:
            pass
    return path

def get_home_dir():
    # HOME first (tests, Linux, macOS, Git Bash), then USERPROFILE on Windows
    for key in ("HOME", "USERPROFILE"):
        value = os.environ.get(key)
        if value:
            return Path(_native_path(value))
    return Path.home()

def get_config_dir():
    # Same ~/.config layout on every OS (OpenCode reads ~/.config/opencode)
    xdg = os.environ.get("XDG_CONFIG_HOME")
    if xdg:
        return Path(_native_path(xdg))
    return get_home_dir() / ".config"

def get_data_dir():
    xdg = os.environ.get("XDG_DATA_HOME")
    if xdg:
        return Path(_native_path(xdg))
    return get_home_dir() / ".local" / "share"

def get_shell_profiles():
    home = get_home_dir()
    if os.name == "nt":
        return [
            home / "Documents" / "WindowsPowerShell" / "Microsoft.PowerShell_profile.ps1",
            home / ".bashrc",
            home / ".zshrc",
        ]
    return [
        home / ".bashrc",
        home / ".zshrc",
        home / ".profile",
        home / ".bash_profile",
    ]

home = get_home_dir()
config_dir = get_config_dir()
ts = datetime.now().strftime("%Y%m%d_%H%M%S")

def backup_target(path: Path) -> Path:
    """Return a unique .bak.<timestamp> path so fast reruns never collide."""
    base = f"{path}.bak.{ts}"
    candidate = Path(base)
    n = 1
    while candidate.exists():
        candidate = Path(f"{base}_{n}")
        n += 1
    return candidate

def backup(path: Path):
    if path.exists():
        dst = backup_target(path)
        if path.is_dir():
            shutil.move(str(path), str(dst))
        else:
            shutil.copy2(path, dst)

# Timer functions
stage_timers = {}
def stage_start(name):
    stage_timers[name] = time.perf_counter()
    print(f"\033[0;36m[{name}]\033[0m Starting...")

def stage_end(name):
    if name in stage_timers:
        elapsed = time.perf_counter() - stage_timers[name]
        print(f"\033[0;32m[{name}]\033[0m Completed in {elapsed:.2f}s")

def print_progress(name, current, total, bar_length=20):
    if total <= 0:
        return
    filled = int(bar_length * current / total)
    bar = "[" + "#" * filled + "-" * (bar_length - filled) + "]"
    print(f"\033[0;36m[{name}]\033[0m {bar} {current}/{total}", end="\r")
    if current == total:
        print()


def merge_omni_section(dest: Path, new_content: str):
    """Merge new Omni content into <!-- omni:start --> ... <!-- omni:end --> section.
    - If markers exist: replace everything between first start and last end (inclusive).
    - If no markers: append new section with markers.
    - Strips orphan markers before appending.
    """
    dest.parent.mkdir(parents=True, exist_ok=True)
    existing = dest.read_text(encoding="utf-8") if dest.exists() else ""
    
    start_marker = "<!-- omni:start -->"
    end_marker = "<!-- omni:end -->"
    
    # Find first start and last end
    start_idx = existing.find(start_marker)
    end_idx = existing.rfind(end_marker)
    
    if start_idx != -1 and end_idx != -1 and start_idx < end_idx:
        # Markers exist and are properly ordered - replace the entire section
        before = existing[:start_idx]
        after = existing[end_idx + len(end_marker):]
        # Ensure proper newlines
        if before and not before.endswith("\n"):
            before += "\n"
        if after and not after.startswith("\n"):
            after = "\n" + after
        merged = before + start_marker + "\n" + new_content + "\n" + end_marker + after
    else:
        # No valid markers - strip any orphan markers and append new section
        cleaned = existing
        # Remove any orphan start/end markers
        cleaned = re.sub(r"<!-- omni:start -->\s*", "", cleaned)
        cleaned = re.sub(r"<!-- omni:end -->\s*", "", cleaned)
        # Trim trailing whitespace
        cleaned = cleaned.rstrip()
        # Append new section
        if cleaned and not cleaned.endswith("\n"):
            cleaned += "\n"
        merged = cleaned + "\n\n" + start_marker + "\n" + new_content + "\n" + end_marker + "\n"
    
    dest.write_text(merged, encoding="utf-8")


def load_json_or_fail(path: Path, label: str):
    """Load JSON from path, raising an error if malformed.
    Returns parsed dict or {} if file doesn't exist.
    """
    if not path.exists():
        return {}
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        raise SystemExit(f"[{label}] Malformed JSON in {path}: {e}. Refusing to overwrite. Fix the file or remove it to proceed.")

# 1. Detect targets with cross-platform paths
mapping = {
    "opencode": config_dir / "opencode" / "skills",
    "agy": home / ".gemini" / "skills",
    "claude": home / ".claude" / "skills",
    "codex": home / ".codex" / "skills",
}
target_dirs = {}
if targets_arg == "auto":
    for name, path in mapping.items():
        config_parent = path.parent
        cli_name = name if name != "agy" else "agy"
        if config_parent.exists() or shutil.which(cli_name):
            target_dirs[name] = path
else:
    for t in [x.strip() for x in targets_arg.split(",") if x.strip()]:
        if t in mapping:
            target_dirs[t] = mapping[t]

if not target_dirs:
    print("No target agent directories detected. Pass --targets opencode,agy,claude,codex to force.")
    if not dry_run:
        sys.exit(0)
else:
    print("Targets:", {k: str(v) for k, v in target_dirs.items()})
if dry_run:
    print("Would install/start OmniRoute:", use_omniroute)
    print("Would merge OpenRouter :free models + Playwright MCP into OpenCode/AGY configs")
    print("Selected upstream skills:", sorted(selected_ids))
    print("Dry run complete — no files written.")
    sys.exit(0)

# Install swarm orchestrator & terminal dashboard scripts if requested
if swarm:
    stage_start("swarm_orchestrator")
    for label, sdir in target_dirs.items():
        sdir.mkdir(parents=True, exist_ok=True)
        dst = sdir / "swarm-orchestrator"
        if dst.exists():
            backup(dst)
        shutil.copy2(repo_dir / "scripts/swarm_orchestrator.py", dst)
    print(f"[swarm] Installed swarm_orchestrator.py to {len(target_dirs)} target(s)")
    stage_end("swarm_orchestrator")

if dashboard:
    stage_start("terminal_dashboard")
    for label, sdir in target_dirs.items():
        sdir.mkdir(parents=True, exist_ok=True)
        dst = sdir / "terminal-dashboard"
        if dst.exists():
            backup(dst)
        shutil.copy2(repo_dir / "scripts/terminal_dashboard.py", dst)
    print(f"[dashboard] Installed terminal_dashboard.py to {len(target_dirs)} target(s)")
    stage_end("terminal_dashboard")

if team_config:
    stage_start("team_config")
    for label, sdir in target_dirs.items():
        sdir.mkdir(parents=True, exist_ok=True)
        dst = sdir / "team-config-sync"
        if dst.exists():
            backup(dst)
        shutil.copytree(repo_dir / "custom-skills" / "team-config-sync", dst)
    print(f"[team-config] Installed team-config-sync to {len(target_dirs)} target(s)")
    stage_end("team_config")

if desktop_dashboard:
    stage_start("desktop_dashboard")
    for label, sdir in target_dirs.items():
        sdir.mkdir(parents=True, exist_ok=True)
        dst = sdir / "desktop-dashboard"
        if dst.exists():
            backup(dst)
        shutil.copytree(repo_dir / "custom-skills" / "desktop-dashboard", dst)
    print(f"[desktop-dashboard] Installed desktop-dashboard to {len(target_dirs)} target(s)")
    stage_end("desktop_dashboard")

def omniroute_live(url="http://127.0.0.1:20128/v1/models"):
    try:
        with urllib.request.urlopen(url, timeout=2) as r:
            return r.status == 200
    except Exception:
        return False

# 2. Install & start OmniRoute automatically if requested
stage_start("omniroute")
if use_omniroute:
    skip_install = os.environ.get("OMNIROUTE_SKIP_INSTALL") == "1"
    if not omniroute_live() and skip_install:
        print("[omniroute] Auto-install skipped (OMNIROUTE_SKIP_INSTALL=1).")
    elif not omniroute_live():
        omni_bin = shutil.which("omniroute")
        if not omni_bin and shutil.which("npm"):
            print("[omniroute] Installing globally via npm ...")
            subprocess.run(CMD + ["npm", "install", "-g", "omniroute"], check=False)
            omni_bin = shutil.which("omniroute")
        if omni_bin:
            print("[omniroute] Starting local router on http://127.0.0.1:20128 ...")
            log_path = Path("/tmp/omniroute.log") if os.name != "nt" else Path(os.environ.get("TEMP", "C:\\Windows\\Temp")) / "omniroute.log"
            log_path.parent.mkdir(parents=True, exist_ok=True)
            with open(log_path, "ab") as logf:
                if os.name == "nt":
                    subprocess.Popen(CMD + [omni_bin], stdout=logf, stderr=logf,
                                     creationflags=subprocess.CREATE_NEW_PROCESS_GROUP | subprocess.DETACHED_PROCESS)
                else:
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
stage_end("omniroute")

# 3. Export OMNIROUTE_API_KEY placeholder to shell profiles
stage_start("shell_profiles")
rc_modified = []
for rc_path in get_shell_profiles():
    rc = Path(rc_path)
    if rc.exists():
        content = rc.read_text(encoding="utf-8", errors="ignore")
        if "OMNIROUTE_API_KEY" not in content:
            backup(rc)
            if str(rc).endswith(".ps1"):
                line = '\n# Added by omni-agent\nif (-not $env:OMNIROUTE_API_KEY) { $env:OMNIROUTE_API_KEY = "sk_omniroute" }\n'
            else:
                line = '\n# Added by omni-agent\nexport OMNIROUTE_API_KEY="${OMNIROUTE_API_KEY:-sk_omniroute}"\n'
            with rc.open("a", encoding="utf-8") as f:
                f.write(line)
            print(f"[env] Added OMNIROUTE_API_KEY default to {rc}")
            rc_modified.append(str(rc))
stage_end("shell_profiles")

# 4. Non-destructively merge OmniRoute, OpenRouter :free & Playwright MCP into configs
stage_start("config_merge")
tpl_oc = json.loads((repo_dir / "configs/opencode.template.json").read_text(encoding="utf-8"))
if "opencode" in target_dirs:
    oc_path = config_dir / "opencode" / "opencode.json"
    oc_path.parent.mkdir(parents=True, exist_ok=True)
    backup(oc_path)
    oc = load_json_or_fail(oc_path, "opencode")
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
    agy_cfg_path = home / ".gemini" / "config" / "config.json"
    agy_cfg_path.parent.mkdir(parents=True, exist_ok=True)
    backup(agy_cfg_path)
    agy_cfg = load_json_or_fail(agy_cfg_path, "agy")
    if use_omniroute:
        # Only add OmniRoute gateway if no custom gateway exists
        existing_gateway = agy_cfg.get("gateway", {})
        existing_url = existing_gateway.get("url", "")
        # Preserve custom gateway (any non-OmniRoute URL)
        if not existing_url or existing_url == "http://127.0.0.1:20128":
            agy_cfg.setdefault("gateway", {})
            agy_cfg["gateway"].update({
                "enabled": True,
                "url": "http://127.0.0.1:20128",
                "apiKey": "{env:OMNIROUTE_API_KEY}",
                "wireProtocol": "openai",
            })
        else:
            print(f"[agy] Preserving custom gateway: {existing_url}")
    agy_cfg_path.write_text(json.dumps(agy_cfg, indent=2) + "\n", encoding="utf-8")

    agy_mcp_path = home / ".gemini" / "config" / "mcp_config.json"
    backup(agy_mcp_path)
    agy_mcp = load_json_or_fail(agy_mcp_path, "agy-mcp")
    agy_mcp.setdefault("mcpServers", {})
    agy_mcp["mcpServers"].setdefault("playwright", {"command": "npx", "args": ["-y", "@playwright/mcp@latest"]})
    agy_mcp_path.write_text(json.dumps(agy_mcp, indent=2) + "\n", encoding="utf-8")
    print(f"[agy] Merged OmniRoute gateway + Playwright MCP -> {agy_cfg_path}, {agy_mcp_path}")

if "claude" in target_dirs:
    if use_omniroute:
        claude_settings_path = home / ".claude" / "settings.json"
        claude_settings_path.parent.mkdir(parents=True, exist_ok=True)
        backup(claude_settings_path)
        claude_cfg = load_json_or_fail(claude_settings_path, "claude")
        claude_cfg.setdefault("env", {})
        claude_cfg["env"].setdefault("ANTHROPIC_BASE_URL", "http://127.0.0.1:20128")
        claude_cfg["env"].setdefault("ANTHROPIC_AUTH_TOKEN", "{env:OMNIROUTE_API_KEY}")
        claude_settings_path.write_text(json.dumps(claude_cfg, indent=2) + "\n", encoding="utf-8")
        print(f"[claude] Merged OmniRoute ANTHROPIC_BASE_URL -> {claude_settings_path}")
    if shutil.which("claude"):
        subprocess.run(CMD + ["claude", "mcp", "add", "playwright", "npx", "--", "-y", "@playwright/mcp@latest"], check=False)
stage_end("config_merge")

# 5. Install custom MIT skills & AGENTS.md
stage_start("custom_skills")
selected_custom = sorted(
    cs.name for cs in (repo_dir / "custom-skills").iterdir()
    if cs.is_dir() and (cs / "SKILL.md").is_file() and cs.name in selected_ids
)
for label, sdir in target_dirs.items():
    sdir.mkdir(parents=True, exist_ok=True)
    for name in selected_custom:
        cs = repo_dir / "custom-skills" / name
        dst = sdir / name
        if dst.exists():
            backup_dir = backup_target(dst)
            shutil.move(str(dst), str(backup_dir))
        shutil.copytree(cs, dst)

agents_map = {
    "opencode": config_dir / "opencode" / "AGENTS.md",
    "agy": home / ".gemini" / "config" / "AGENTS.md",
    "claude": home / ".claude" / "CLAUDE.md",
    "codex": home / ".codex" / "AGENTS.md",
}
# Load the new AGENTS.md content from the template
new_agents_content = (repo_dir / "configs/AGENTS.md").read_text(encoding="utf-8")
for label in target_dirs:
    dest = agents_map[label]
    dest.parent.mkdir(parents=True, exist_ok=True)
    merge_omni_section(dest, new_agents_content)
    print(f"[{label}] Merged AGENTS.md -> {dest}")
stage_end("custom_skills")

# 6. Clone unique upstream repos (parallel with caching) and copy selected skills
stage_start("git_clones")
cloned = {}
upstream_installed = 0
upstream_cap = manifest.get("top80_max_upstream_skills") if pack == "top80" else None

# Prepare cache directory
if cache_dir and not no_cache:
    cache_path = Path(cache_dir)
    cache_path.mkdir(parents=True, exist_ok=True)
else:
    cache_path = None

# Get unique repos to clone
repos_to_clone = []
seen_repos = set()
for entry in manifest["skills"]:
    if entry["id"] not in selected_ids:
        continue
    url = entry["repo"]
    if url in seen_repos:
        continue
    seen_repos.add(url)
    repos_to_clone.append((url, entry))

def clone_repo(url, entry, dest_repo):
    """Return the path of a ready repo clone, or None on failure. Reads cached repos in place (no full copy)."""
    if cache_path and not no_cache:
        cache_repo_name = url.replace("https://", "").replace("/", "_").replace(".git", "")
        cached_repo = cache_path / cache_repo_name
        if cached_repo.exists():
            # Cache TTL: skip git pull if cache is less than 24h old
            cache_age_hours = (time.time() - cached_repo.stat().st_mtime) / 3600
            if cache_age_hours < 24:
                print(f"Using cached repo: {url} (age: {cache_age_hours:.1f}h)")
                return str(cached_repo)
            print(f"Cache expired (>24h), updating: {url}")
            upd = subprocess.run(["git", "-C", str(cached_repo), "pull", "--depth", "1", "--quiet"], capture_output=True, text=True, timeout=60)
            if upd.returncode == 0:
                os.utime(cached_repo, None)
                return str(cached_repo)
            print(f"  [SKIP] Cache update failed for {url}; re-cloning")
            shutil.rmtree(cached_repo, ignore_errors=True)
            res = subprocess.run(["git", "clone", "--depth", "1", "--quiet", url, str(cached_repo)], capture_output=True, text=True, timeout=120)
            if res.returncode == 0:
                return str(cached_repo)
            print(f"  [SKIP] Failed to clone {url}: {res.stderr.strip()[:120]}")
            return None
        print(f"Cloning {url} (cached)...")
        res = subprocess.run(["git", "clone", "--depth", "1", "--quiet", url, str(cached_repo)], capture_output=True, text=True, timeout=120)
        if res.returncode == 0:
            return str(cached_repo)
        print(f"  [SKIP] Failed to clone {url}: {res.stderr.strip()[:120]}")
        return None
    else:
        print(f"Cloning {url} ...")
        res = subprocess.run(["git", "clone", "--depth", "1", "--quiet", url, str(dest_repo)], capture_output=True, text=True, timeout=120)
        if res.returncode == 0:
            return str(dest_repo)
        print(f"  [SKIP] Failed to clone {url}: {res.stderr.strip()[:120]}")
        return None

with tempfile.TemporaryDirectory(prefix="omni-agent-") as tmp:
    tmp_path = Path(tmp)
    
    # Clone repos in parallel
    clone_futures = {}
    with ThreadPoolExecutor(max_workers=parallel_clones) as executor:
        for url, entry in repos_to_clone:
            dest_repo = tmp_path / f"repo_{len(clone_futures)}"
            future = executor.submit(clone_repo, url, entry, dest_repo)
            clone_futures[future] = (url, entry, dest_repo)
        
        for future in as_completed(clone_futures):
            url, entry, dest_repo = clone_futures[future]
            repo_path = future.result()
            cloned[url] = Path(repo_path) if repo_path else None

    # Process each skill entry
    total_skills = sum(1 for e in manifest["skills"] if e["id"] in selected_ids)
    current_skill = 0
    
    for entry in manifest["skills"]:
        if entry["id"] not in selected_ids:
            continue
        url = entry["repo"]
        src_root = cloned.get(url)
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
                    shutil.move(str(dst), str(backup_target(dst)))
                shutil.copytree(actual_src, dst, ignore=shutil.ignore_patterns(".git"))
            upstream_installed += 1
            current_skill += 1
            print_progress("git_clones", current_skill, total_skills)
            print(f"  [OK] {entry['id']} ({len(src_dirs)} skill folder(s))")

print(f"Installed {len(list((target_dirs[list(target_dirs)[0]]).iterdir()))} total skills in target dir")
print(f"Upstream skills installed: {upstream_installed}")
print(f"Custom skills installed: {len(selected_custom)}")
stage_end("git_clones")

# 7. Auto-sync live models with cross-CLI translation if OmniRoute is reachable
if use_omniroute and omniroute_live():
    # Use model_translator for cross-CLI translation
    subprocess.run([sys.executable, str(repo_dir / "scripts/model_translator.py"), "--base-url", BASE_URL, "--api-key", API_KEY], check=False)
    # Legacy sync for backward compat
    subprocess.run([sys.executable, str(repo_dir / "scripts/sync-models.py")], check=False)


# 8. Auto-run doctor verification
subprocess.run(["bash", str(repo_dir / "scripts/doctor.sh")], check=False)

# Total time
total_elapsed = time.perf_counter() - start_total
print(f"\n=== Total install time: {total_elapsed:.2f}s ===")
PYEOF
