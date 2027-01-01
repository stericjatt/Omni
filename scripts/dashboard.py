#!/usr/bin/env python3
"""Omni local dashboard (stdlib http.server only)."""
import json
import os
import subprocess
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
from urllib.parse import urlparse

# ANSI color codes
CYAN = '\033[0;36m'
GREEN = '\033[0;32m'
YELLOW = '\033[0;33m'
RED = '\033[0;31m'
RESET = '\033[0m'
BOLD = '\033[1m'

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "skills-manifest.json"


def manifest():
    try:
        return json.loads(MANIFEST.read_text())
    except Exception:
        return {}


HTML = """<!doctype html>
<html><head><meta charset=utf-8><title>Omni Dashboard</title>
<style>body{font-family:system-ui,sans-serif;margin:2rem;max-width:900px;}
h1{color:#1565c0;} .card{border:1px solid #ddd;border-radius:8px;padding:1rem;margin:.5rem 0;}
button{padding:.6rem 1rem;border:none;background:#1565c0;color:#fff;border-radius:6px;cursor:pointer;}
pre{background:#f5f5f5;padding:1rem;border-radius:6px;overflow:auto;max-height:300px;}</style>
</head><body>
<h1>Omni Agent Dashboard</h1>
<div class=card>
  <p>Skills: {skills} (custom {custom}, upstream {upstream})</p>
  <p>Packs: {packs}</p>
  <p>Default pack: {default_pack}</p>
  <p>Agent targets: opencode, agy, claude, codex, cursor, gemini</p>
  <button onclick="fetch('/sync',{method:'POST'}).then(r=>r.text()).then(t=>document.getElementById('out').textContent=t)">Sync Now</button>
  <pre id=out>Ready.</pre>
</div>
</body></html>"""


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if urlparse(self.path).path == "/":
            m = manifest()
            html = (
                HTML.replace("{skills}", str(len(m.get("custom_skills", [])) + len(m.get("skills", []))))
                .replace("{custom}", str(len(m.get("custom_skills", []))))
                .replace("{upstream}", str(len(m.get("skills", []))))
                .replace("{packs}", ", ".join(m.get("packs", {}).keys()))
                .replace("{default_pack}", m.get("default_pack", "top80"))
            )
            self.send_response(200)
            self.send_header("Content-Type", "text/html")
            self.end_headers()
            self.wfile.write(html.encode())
        else:
            self.send_response(404)
            self.end_headers()

    def do_POST(self):
        if urlparse(self.path).path == "/sync":
            # Require authentication via OMNI_DASHBOARD_TOKEN env var
            expected_token = os.environ.get("OMNI_DASHBOARD_TOKEN")
            if expected_token:
                auth_header = self.headers.get("Authorization", "")
                if not auth_header.startswith("Bearer ") or auth_header[7:] != expected_token:
                    self.send_response(401)
                    self.send_header("Content-Type", "text/plain")
                    self.end_headers()
                    self.wfile.write(b"Unauthorized: Invalid or missing token")
                    return
            elif not expected_token:
                # No token configured - deny access for security
                self.send_response(401)
                self.send_header("Content-Type", "text/plain")
                self.end_headers()
                self.wfile.write(b"Unauthorized: Dashboard token not configured. Set OMNI_DASHBOARD_TOKEN.")
                return
            
            try:
                r = subprocess.run(["bash", str(ROOT / "scripts" / "sync-skills.sh")], capture_output=True, text=True, timeout=300)
                out = (r.stdout or "") + (r.stderr or "")
                if r.returncode != 0:
                    out += f"\nExit code: {r.returncode}"
            except Exception as e:
                out = f"Error: {e}"
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.end_headers()
            self.wfile.write(out.encode())
        else:
            self.send_response(404)
            self.end_headers()

    def log_message(self, *args):
        pass


def print_banner(port):
    """Print a nice startup banner."""
    width = 60
    print(f"\n{CYAN}{'=' * width}{RESET}")
    print(f"{CYAN}{'=' * width}{RESET}")
    print(f"{BOLD}{CYAN}    OMNI AGENT DASHBOARD{RESET}")
    print(f"{CYAN}{'=' * width}{RESET}")
    print(f"{GREEN}  Listening on:{RESET} http://127.0.0.1:{port} (localhost only)")
    print(f"{YELLOW}  Note:{RESET} LAN access disabled for security; use SSH tunnel for remote access")
    print(f"{CYAN}{'=' * width}{RESET}")
    print(f"{YELLOW}  Press Ctrl+C to stop{RESET}")
    print(f"{CYAN}{'=' * width}{RESET}\n")


def print_status(message):
    """Print a status message with timestamp."""
    timestamp = time.strftime("%H:%M:%S")
    print(f"{CYAN}[{timestamp}]{RESET} {message}")


def print_sync_start():
    """Print sync start message."""
    print(f"\n{CYAN}{'-' * 60}{RESET}")
    print(f"{BOLD}{CYAN}  SYNC TRIGGERED{RESET}")
    print(f"{CYAN}{'-' * 60}{RESET}")


def print_sync_done(success=True, output=""):
    """Print sync completion message."""
    if success:
        print(f"{GREEN}[SUCCESS]{RESET} Sync completed")
    else:
        print(f"{RED}[ERROR]{RESET} Sync failed")
    if output:
        # Print last few lines of output
        lines = output.strip().split('\n')
        for line in lines[-5:]:
            if line.strip():
                print(f"  {line}")
    print(f"{CYAN}{'-' * 60}{RESET}\n")


# Monkey patch to add logging
original_do_POST = Handler.do_POST

def logged_do_POST(self):
    print_sync_start()
    result = original_do_POST(self)
    # We can't easily capture the result here since it's sent via wfile
    print_status("Sync request processed")
    return result

Handler.do_POST = logged_do_POST


if __name__ == "__main__":
    port = int(os.environ.get("OMNI_DASHBOARD_PORT", "8765"))
    srv = HTTPServer(("127.0.0.1", port), Handler)
    print_banner(port)
    
    try:
        srv.serve_forever()
    except KeyboardInterrupt:
        print(f"\n{YELLOW}[INFO]{RESET} Shutting down dashboard...")
        print(f"{GREEN}[SUCCESS]{RESET} Dashboard stopped")
