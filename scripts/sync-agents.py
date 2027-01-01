#!/usr/bin/env python3
"""Agent-neutral sync: render AGENTS.md + skills-manifest.json to 6 agent configs.

Supported agents: opencode, agy, claude, codex, cursor, gemini.
Idempotent: writes only when content differs. Dry-run: --dry-run (no writes).
"""
import argparse
import json
import os
import sys
from pathlib import Path

# ANSI color codes
CYAN = '\033[0;36m'
GREEN = '\033[0;32m'
YELLOW = '\033[0;33m'
RED = '\033[0;31m'
RESET = '\033[0m'
BOLD = '\033[1m'

AGENTS = ["opencode", "agy", "claude", "codex", "cursor", "gemini"]


def _native(path):
    """Convert a Git Bash path like /c/Users/x to C:/Users/x on Windows."""
    if not path or os.name != "nt" or not path.startswith("/"):
        return path
    if len(path) > 2 and path[2] == "/" and path[1].isalpha():
        return path[1].upper() + ":" + path[2:]
    return path


def home():
    return Path(_native(os.environ.get("HOME") or os.environ.get("USERPROFILE") or ""))


def get_config_dir():
    xdg = os.environ.get("XDG_CONFIG_HOME")
    return Path(_native(xdg)) if xdg else home() / ".config"


def load_manifest(root):
    return json.loads((root / "skills-manifest.json").read_text())


def agent_paths(root, dry):
    cd = get_config_dir()
    h = home()
    return {
        "opencode": cd / "opencode" / "opencode.json",
        "agy": h / ".gemini" / "config" / "config.json",
        "claude": h / ".claude" / "CLAUDE.md",
        "codex": h / ".codex" / "AGENTS.md",
        "cursor": h / ".cursor" / "rules" / "omni-agent.md",
        "gemini": h / ".gemini" / "skills" / "omni-agent.md",
    }


def load_agents_md(root):
    path = root / "configs" / "AGENTS.md"
    if path.exists():
        return path.read_text()
    return "# Engineering Operating Rules\n\n(No AGENTS.md found at configs/AGENTS.md)\n"


def skills_list(manifest):
    return manifest.get("custom_skills", []) + [s.get("id") for s in manifest.get("skills", [])]


def render_opencode(manifest, agents_md, skills):
    """Render OpenCode additions: skill packs and instructions (merged into existing config)."""
    # Only skill metadata and instructions; existing providers/models/MCP are preserved on merge
    oc = {"skill": {"packs": {}}}
    for pack_name, skill_ids in manifest.get("packs", {}).items():
        oc["skill"]["packs"][pack_name] = skill_ids
    # Add AGENTS.md as an instruction file
    oc["instructions"] = agents_md
    return json.dumps(oc, indent=2) + "\n"


def render_agy(manifest, agents_md, skills):
    """Render AGY additions: skill packs and instructions (merged into existing config)."""
    # Only skills and instructions; gateway/models/apiKey are owned by install.sh and are preserved on merge
    agy = {"skills": {"packs": {}}}
    for pack_name, skill_ids in manifest.get("packs", {}).items():
        agy["skills"]["packs"][pack_name] = skill_ids
    agy["instructions"] = agents_md
    return json.dumps(agy, indent=2) + "\n"


def render_claude(manifest, agents_md, skills):
    """Render CLAUDE.md with skill references and instructions."""
    lines = [
        "# CLAUDE.md - Omni Agent Configuration",
        "",
        "## Skills Available",
        f"Total: {len(skills)} skills ({len(manifest.get('custom_skills', []))} custom, {len(manifest.get('skills', []))} upstream)",
        "",
        "### Packs",
    ]
    for pack_name, skill_ids in manifest.get("packs", {}).items():
        lines.append(f"- **{pack_name}**: {', '.join(skill_ids[:10])}{'...' if len(skill_ids) > 10 else ''}")
    lines.extend([
        "",
        "---",
        "",
        "## Operating Instructions",
        agents_md,
    ])
    return "\n".join(lines) + "\n"


def render_codex(manifest, agents_md, skills):
    """Render Codex AGENTS.md with skill references."""
    lines = [
        "# AGENTS.md - Omni Agent Configuration for Codex",
        "",
        f"## Skill Packs ({len(manifest.get('packs', {}))} packs, {len(skills)} total skills)",
        "",
    ]
    for pack_name, skill_ids in manifest.get("packs", {}).items():
        lines.append(f"- **{pack_name}**: {', '.join(skill_ids[:8])}{'...' if len(skill_ids) > 8 else ''}")
    lines.extend([
        "",
        "---",
        "",
        "## Operating Rules",
        agents_md,
    ])
    return "\n".join(lines) + "\n"


def render_cursor(manifest, agents_md, skills):
    """Render Cursor rule file with skill references."""
    lines = [
        "# Omni Agent Rules for Cursor",
        "",
        f"Skills: {len(skills)} total ({len(manifest.get('custom_skills', []))} custom, {len(manifest.get('skills', []))} upstream)",
        "",
        "## Available Packs",
        "",
    ]
    for pack_name, skill_ids in manifest.get("packs", {}).items():
        lines.append(f"- {pack_name}: {', '.join(skill_ids)}")
    lines.extend([
        "",
        "---",
        "",
        "## Operating Instructions",
        agents_md,
    ])
    return "\n".join(lines) + "\n"


def render_gemini(manifest, agents_md, skills):
    """Render Gemini skill file."""
    lines = [
        "# Omni Agent Skills for Gemini",
        "",
        f"Total skills: {len(skills)}",
        "",
        "## Packs",
        "",
    ]
    for pack_name, skill_ids in manifest.get("packs", {}).items():
        lines.append(f"### {pack_name}")
        for sid in skill_ids:
            lines.append(f"- {sid}")
        lines.append("")
    lines.extend([
        "---",
        "",
        "## Operating Instructions",
        agents_md,
    ])
    return "\n".join(lines) + "\n"


RENDERERS = {
    "opencode": render_opencode,
    "agy": render_agy,
    "claude": render_claude,
    "codex": render_codex,
    "cursor": render_cursor,
    "gemini": render_gemini,
}


def log_info(msg):
    print(f"{CYAN}[SYNC]{RESET} {msg}")


def log_success(msg):
    print(f"{GREEN}[SUCCESS]{RESET} {msg}")


def log_warn(msg):
    print(f"{YELLOW}[WARN]{RESET} {msg}")


def log_error(msg):
    print(f"{RED}[ERROR]{RESET} {msg}", file=sys.stderr)


def log_step(msg):
    print(f"{CYAN}[SYNC]{RESET} {BOLD}{msg}{RESET}")


def render_progress_bar(current, total, width=20):
    """Render a progress bar."""
    if total == 0:
        return "[--------------------]"
    filled = int(width * current / total)
    return "[" + "#" * filled + "-" * (width - filled) + "]"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--agents", default=",".join(AGENTS), help="comma-separated agents")
    args = parser.parse_args()

    root = Path(__file__).resolve().parent.parent
    manifest = load_manifest(root)
    agents = [a.strip() for a in args.agents.split(",") if a.strip()]
    paths = agent_paths(root, args.dry_run)
    skills = skills_list(manifest)
    agents_md = load_agents_md(root)

    total_agents = len(agents)
    log_step(f"Rendering configs for {total_agents} agents...")
    
    if args.dry_run:
        log_info("DRY RUN MODE - no changes will be made")

    for idx, agent in enumerate(agents, 1):
        if agent not in AGENTS:
            log_error(f"unknown agent: {agent}")
            continue
        
        # Progress indicator
        bar = render_progress_bar(idx - 1, total_agents)
        print(f"{CYAN}[SYNC]{RESET} {bar} {agent} ({idx}/{total_agents})")
        
        p = paths[agent]
        renderer = RENDERERS[agent]
        content = renderer(manifest, agents_md, skills)

        if agent in ("opencode", "agy"):
            # Merge into the existing JSON config so providers, models, MCP and apiKey survive.
            try:
                existing = json.loads(p.read_text()) if p.exists() else {}
                if not isinstance(existing, dict):
                    existing = {}
            except Exception:
                existing = {}
            existing.update(json.loads(content))
            content = json.dumps(existing, indent=2) + "\n"

        if args.dry_run:
            print(f"{CYAN}[SYNC]{RESET} (dry-run) would write {p} ({len(content)} bytes)")
            continue
        
        p.parent.mkdir(parents=True, exist_ok=True)
        if p.exists() and p.read_text() == content:
            log_success(f"unchanged: {p}")
        else:
            p.write_text(content)
            log_success(f"wrote: {p}")

    # Final summary
    print()
    if args.dry_run:
        log_info(f"DRY RUN complete - {total_agents} agents previewed")
    else:
        log_success(f"All {total_agents} agent configs rendered successfully")


if __name__ == "__main__":
    main()
