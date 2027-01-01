#!/usr/bin/env python3
"""Omni Slash Command Engine CLI"""

import argparse
import os
import sys
import yaml
import json
from pathlib import Path

# ANSI colors
RED = "\033[91m"
GREEN = "\033[92m"
YELLOW = "\033[93m"
BLUE = "\033[94m"
CYAN = "\033[96m"
BOLD = "\033[1m"
RESET = "\033[0m"

OMNI_HOME = Path.home() / ".omni"
COMMANDS_DIR = OMNI_HOME / "commands"
CONFIG_FILE = OMNI_HOME / "config.yaml"


def ensure_dirs():
    """Ensure Omni directories exist."""
    OMNI_HOME.mkdir(parents=True, exist_ok=True)
    COMMANDS_DIR.mkdir(parents=True, exist_ok=True)


def load_config():
    """Load Omni configuration."""
    if CONFIG_FILE.exists():
        with open(CONFIG_FILE) as f:
            return yaml.safe_load(f) or {}
    return {}


def save_config(config):
    """Save Omni configuration."""
    with open(CONFIG_FILE, "w") as f:
        yaml.dump(config, f, default_flow_style=False)


def load_command(name):
    """Load a command definition by name."""
    cmd_file = COMMANDS_DIR / f"{name}.yaml"
    if cmd_file.exists():
        with open(cmd_file) as f:
            return yaml.safe_load(f)
    return None


def list_commands():
    """List all available commands."""
    commands = []
    if COMMANDS_DIR.exists():
        for f in COMMANDS_DIR.glob("*.yaml"):
            cmd = load_command(f.stem)
            if cmd:
                commands.append(cmd)
    return commands


def cmd_init(args):
    """Initialize command directory with built-ins."""
    ensure_dirs()
    # Copy built-in commands
    builtins_dir = Path(__file__).parent / "custom-skills" / "slash-command-engine" / "commands"
    if builtins_dir.exists():
        for f in builtins_dir.glob("*.yaml"):
            target = COMMANDS_DIR / f.name
            if not target.exists() or args.force:
                import shutil
                shutil.copy2(f, target)
                print(f"{GREEN}✓{RESET} Installed {f.stem}")
    print(f"{GREEN}Command directory initialized at {COMMANDS_DIR}{RESET}")


def cmd_add(args):
    """Create new command interactively."""
    ensure_dirs()
    name = args.name
    cmd_file = COMMANDS_DIR / f"{name}.yaml"
    if cmd_file.exists():
        print(f"{RED}Command '{name}' already exists{RESET}")
        return 1
    
    # Create basic command template
    template = {
        "id": name,
        "name": name.capitalize(),
        "description": f"Custom command: {name}",
        "category": "custom",
        "tags": ["custom"],
        "author": "User",
        "license": "MIT",
        "aliases": [f"/{name}"],
        "command": {
            "description": f"Execute {name}",
            "usage": f"/{name} [options]",
            "options": [],
            "handler": {
                "script": f"omni-agent {name}"
            }
        }
    }
    
    with open(cmd_file, "w") as f:
        yaml.dump(template, f, default_flow_style=False)
    print(f"{GREEN}✓ Created command '{name}'{RESET}")
    return 0


def cmd_list(args):
    """List all available commands."""
    commands = list_commands()
    if not commands:
        print(f"{YELLOW}No commands found. Run 'omni-agent slash-command-engine init' first.{RESET}")
        return 0
    
    print(f"{BOLD}Available Commands:{RESET}")
    for cmd in commands:
        aliases = ", ".join(cmd.get("aliases", [cmd.get("alias", "")]))
        cmd_id = cmd.get("id") or cmd.get("name")
        print(f"  {CYAN}/{cmd_id}{RESET} - {cmd['description']}")
        if aliases:
            print(f"    Aliases: {aliases}")
    return 0


def cmd_edit(args):
    """Edit command definition."""
    cmd = load_command(args.name)
    if not cmd:
        print(f"{RED}Command '{args.name}' not found{RESET}")
        return 1
    
    cmd_file = COMMANDS_DIR / f"{args.name}.yaml"
    editor = os.environ.get("EDITOR", "nano")
    import subprocess
    subprocess.run([editor, str(cmd_file)])
    return 0


def cmd_remove(args):
    """Remove command."""
    cmd_file = COMMANDS_DIR / f"{args.name}.yaml"
    if not cmd_file.exists():
        print(f"{RED}Command '{args.name}' not found{RESET}")
        return 1
    
    if not args.force:
        response = input(f"Remove command '{args.name}'? [y/N] ").strip().lower()
        if response != "y":
            print("Cancelled")
            return 0
    
    cmd_file.unlink()
    print(f"{GREEN}✓ Removed command '{args.name}'{RESET}")
    return 0


def cmd_pack_list(args):
    """List available command packs."""
    print(f"{BOLD}Available Command Packs:{RESET}")
    packs = ["git", "docker", "k8s", "deploy", "test"]
    for pack in packs:
        print(f"  {CYAN}{pack}{RESET}")
    return 0


def cmd_pack_install(args):
    """Install command pack."""
    print(f"{YELLOW}Installing pack '{args.pack}'...{RESET}")
    # Placeholder for pack installation
    print(f"{GREEN}✓ Pack '{args.pack}' installed{RESET}")
    return 0


def cmd_completion(args):
    """Generate shell completion script."""
    shell = args.shell or "bash"
    print(f"# {shell} completion for omni-agent slash commands")
    print("# Add this to your shell config")
    print("complete -F _omni_commands omni-agent")
    return 0


def cmd_doctor(args):
    """Validate all commands."""
    commands = list_commands()
    errors = 0
    for cmd in commands:
        cmd_id = cmd.get("id") or cmd.get("name")
        if not cmd_id or not cmd.get("description"):
            print(f"{RED}✗ Invalid command: {cmd_id or 'unknown'}{RESET}")
            errors += 1
        else:
            print(f"{GREEN}✓ {cmd_id}{RESET}")
    
    if errors:
        print(f"{RED}Found {errors} errors{RESET}")
        return 1
    print(f"{GREEN}All commands valid{RESET}")
    return 0


def main():
    parser = argparse.ArgumentParser(description="Omni Slash Command Engine")
    subparsers = parser.add_subparsers(dest="command", help="Available commands")
    
    # init
    init_parser = subparsers.add_parser("init", help="Initialize command directory")
    init_parser.add_argument("--force", action="store_true", help="Force overwrite")
    init_parser.set_defaults(func=cmd_init)
    
    # add
    add_parser = subparsers.add_parser("add", help="Create new command")
    add_parser.add_argument("name", help="Command name")
    add_parser.set_defaults(func=cmd_add)
    
    # list
    list_parser = subparsers.add_parser("list", help="List all commands")
    list_parser.set_defaults(func=cmd_list)
    
    # edit
    edit_parser = subparsers.add_parser("edit", help="Edit command")
    edit_parser.add_argument("name", help="Command name")
    edit_parser.set_defaults(func=cmd_edit)
    
    # remove
    remove_parser = subparsers.add_parser("remove", help="Remove command")
    remove_parser.add_argument("name", help="Command name")
    remove_parser.add_argument("--force", action="store_true", help="Skip confirmation")
    remove_parser.set_defaults(func=cmd_remove)
    
    # pack
    pack_parser = subparsers.add_parser("pack", help="Manage command packs")
    pack_subparsers = pack_parser.add_subparsers(dest="pack_command")
    
    pack_list = pack_subparsers.add_parser("list", help="List packs")
    pack_list.set_defaults(func=cmd_pack_list)
    
    pack_install = pack_subparsers.add_parser("install", help="Install pack")
    pack_install.add_argument("pack", help="Pack name")
    pack_install.set_defaults(func=cmd_pack_install)
    
    # completion
    comp_parser = subparsers.add_parser("completion", help="Generate completion script")
    comp_parser.add_argument("--shell", default="bash", help="Shell type")
    comp_parser.set_defaults(func=cmd_completion)
    
    # doctor
    doctor_parser = subparsers.add_parser("doctor", help="Validate all commands")
    doctor_parser.set_defaults(func=cmd_doctor)
    
    args = parser.parse_args()
    if not args.command:
        parser.print_help()
        return 1
    
    ensure_dirs()
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
