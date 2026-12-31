#!/usr/bin/env python3
"""
Terminal Dashboard - Visual terminal experience for omni-agent.

Provides:
- Live progress bars for installs, syncs, swarms
- Spinner/status indicators with colors
- Compact summary tables (skills installed, models synced, tokens saved)
- Tree-view for skill packs
- Real-time token usage tracker
- Cross-platform ANSI handling (Windows/WSL/macOS/Linux)
"""

import sys
import os
import time
import threading
from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from typing import Dict, List, Optional, Any, Callable
from contextlib import contextmanager
import shutil


# Platform detection
IS_WINDOWS = sys.platform.startswith('win')
IS_WSL = 'microsoft' in os.uname().release.lower() if hasattr(os, 'uname') else False
IS_MACOS = sys.platform == 'darwin'
IS_LINUX = sys.platform.startswith('linux') and not IS_WSL


class Color:
    """ANSI color codes with cross-platform support."""
    
    # Check if colors are supported
    @staticmethod
    def supported() -> bool:
        if IS_WINDOWS:
            # Windows 10+ supports ANSI
            return True
        return sys.stdout.isatty()
    
    # Basic colors
    RESET = '\033[0m'
    BOLD = '\033[1m'
    DIM = '\033[2m'
    UNDERLINE = '\033[4m'
    
    # Foreground colors
    BLACK = '\033[30m'
    RED = '\033[31m'
    GREEN = '\033[32m'
    YELLOW = '\033[33m'
    BLUE = '\033[34m'
    MAGENTA = '\033[35m'
    CYAN = '\033[36m'
    WHITE = '\033[37m'
    GRAY = '\033[90m'
    
    # Bright foreground
    BRIGHT_RED = '\033[91m'
    BRIGHT_GREEN = '\033[92m'
    BRIGHT_YELLOW = '\033[93m'
    BRIGHT_BLUE = '\033[94m'
    BRIGHT_MAGENTA = '\033[95m'
    BRIGHT_CYAN = '\033[96m'
    BRIGHT_WHITE = '\033[97m'
    
    # Background colors
    BG_BLACK = '\033[40m'
    BG_RED = '\033[41m'
    BG_GREEN = '\033[42m'
    BG_YELLOW = '\033[43m'
    BG_BLUE = '\033[44m'
    BG_MAGENTA = '\033[45m'
    BG_CYAN = '\033[46m'
    BG_WHITE = '\033[47m'
    
    @classmethod
    def disable(cls):
        """Disable all colors."""
        for attr in dir(cls):
            if not attr.startswith('_') and attr.isupper():
                setattr(cls, attr, '')
    
    @classmethod
    def enable(cls):
        """Re-enable colors."""
        # Re-initialize (would need to store originals)
        pass


# Unicode/ASCII fallback
class Symbols:
    """Unicode symbols with ASCII fallback."""
    
    @staticmethod
    def supports_unicode() -> bool:
        try:
            '✓'.encode(sys.stdout.encoding or 'utf-8')
            return True
        except (UnicodeEncodeError, AttributeError):
            return False
    
    if supports_unicode():
        CHECK = '✓'
        CROSS = '✗'
        ARROW = '→'
        STAR = '★'
        SPINNER_FRAMES = ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏']
        PROGRESS_FULL = '█'
        PROGRESS_EMPTY = '░'
        PROGRESS_PARTIAL = '▓'
        TREE_BRANCH = '├──'
        TREE_LAST = '└──'
        TREE_VERTICAL = '│'
        BOX_TOP_LEFT = '┌'
        BOX_TOP_RIGHT = '┐'
        BOX_BOTTOM_LEFT = '└'
        BOX_BOTTOM_RIGHT = '┘'
        BOX_HORIZONTAL = '─'
        BOX_VERTICAL = '│'
        BOX_T_DOWN = '┬'
        BOX_T_UP = '┴'
        BOX_T_RIGHT = '├'
        BOX_T_LEFT = '┤'
        BOX_CROSS = '┼'
    else:
        CHECK = '[OK]'
        CROSS = '[FAIL]'
        ARROW = '->'
        STAR = '*'
        SPINNER_FRAMES = ['|', '/', '-', '\\']
        PROGRESS_FULL = '#'
        PROGRESS_EMPTY = '-'
        PROGRESS_PARTIAL = '='
        TREE_BRANCH = '+--'
        TREE_LAST = '+--'
        TREE_VERTICAL = '|'
        BOX_TOP_LEFT = '+'
        BOX_TOP_RIGHT = '+'
        BOX_BOTTOM_LEFT = '+'
        BOX_BOTTOM_RIGHT = '+'
        BOX_HORIZONTAL = '-'
        BOX_VERTICAL = '|'
        BOX_T_DOWN = '+'
        BOX_T_UP = '+'
        BOX_T_RIGHT = '+'
        BOX_T_LEFT = '+'
        BOX_CROSS = '+'


class Spinner:
    """Animated spinner for long-running operations."""
    
    def __init__(self, message: str = "", color: str = Color.CYAN):
        self.message = message
        self.color = color
        self._running = False
        self._thread: Optional[threading.Thread] = None
        self._frame = 0
    
    def start(self):
        self._running = True
        self._thread = threading.Thread(target=self._spin, daemon=True)
        self._thread.start()
    
    def stop(self, success: bool = True, final_message: str = ""):
        self._running = False
        if self._thread:
            self._thread.join(timeout=0.5)
        # Clear line and show final status
        symbol = Symbols.CHECK if success else Symbols.CROSS
        color = Color.GREEN if success else Color.RED
        msg = final_message or self.message
        print(f"\r{color}{symbol}{Color.RESET} {msg}")
    
    def _spin(self):
        while self._running:
            frame = Symbols.SPINNER_FRAMES[self._frame % len(Symbols.SPINNER_FRAMES)]
            print(f"\r{self.color}{frame}{Color.RESET} {self.message}", end='', flush=True)
            self._frame += 1
            time.sleep(0.08)


class ProgressBar:
    """Animated progress bar."""
    
    def __init__(self, total: int = 100, width: int = 40, 
                 label: str = "", color: str = Color.BLUE,
                 show_percent: bool = True, show_count: bool = True):
        self.total = max(1, total)
        self.width = width
        self.label = label
        self.color = color
        self.show_percent = show_percent
        self.show_count = show_count
        self.current = 0
        self._start_time = time.time()
        self._last_update = 0
    
    def update(self, current: int):
        self.current = min(current, self.total)
        self._render()
    
    def increment(self, amount: int = 1):
        self.update(self.current + amount)
    
    def _render(self):
        percent = self.current / self.total
        filled = int(self.width * percent)
        bar = (self.color + Symbols.PROGRESS_FULL * filled + 
               Color.RESET + Symbols.PROGRESS_EMPTY * (self.width - filled))
        
        elapsed = time.time() - self._start_time
        if self.current > 0 and percent < 1.0:
            eta = elapsed / percent * (1 - percent)
            eta_str = f" ETA: {eta:.0f}s"
        elif percent >= 1.0:
            eta_str = f" Done in {elapsed:.1f}s"
        else:
            eta_str = ""
        
        parts = []
        if self.label:
            parts.append(f"{self.label}:")
        parts.append(f"[{bar}]")
        
        if self.show_percent:
            parts.append(f"{percent*100:.0f}%")
        if self.show_count:
            parts.append(f"({self.current}/{self.total})")
        parts.append(eta_str)
        
        print("\r" + " ".join(parts), end='', flush=True)
        
        if self.current >= self.total:
            print()  # Newline on completion
    
    def finish(self):
        self.update(self.total)


class StatusIndicator:
    """Compact status indicator for tasks/operations."""
    
    STATUSES = {
        'pending': (Color.GRAY, '⏳'),
        'running': (Color.CYAN, '⟳'),
        'success': (Color.GREEN, Symbols.CHECK),
        'failed': (Color.RED, Symbols.CROSS),
        'warning': (Color.YELLOW, '⚠'),
        'skipped': (Color.GRAY, '⊘'),
    }
    
    @classmethod
    def render(cls, status: str, label: str = "", details: str = "") -> str:
        color, symbol = cls.STATUSES.get(status, (Color.WHITE, '?'))
        parts = [f"{color}{symbol}{Color.RESET}"]
        if label:
            parts.append(f"{Color.BOLD}{label}{Color.RESET}")
        if details:
            parts.append(f"{Color.DIM}{details}{Color.RESET}")
        return " ".join(parts)


class Table:
    """Compact table renderer."""
    
    def __init__(self, columns: List[Dict[str, Any]]):
        """
        columns: List of dicts with keys: key, header, width, align, color
        """
        self.columns = columns
        self.rows: List[Dict[str, Any]] = []
    
    def add_row(self, row: Dict[str, Any]):
        self.rows.append(row)
    
    def render(self) -> str:
        if not self.rows:
            return ""
        
        # Calculate column widths
        col_widths = {}
        for col in self.columns:
            key = col['key']
            header = col.get('header', key)
            width = col.get('width', len(header))
            max_content = max(len(str(row.get(key, ''))) for row in self.rows)
            col_widths[key] = max(width, max_content, len(header))
        
        lines = []
        
        # Header
        header_parts = []
        for col in self.columns:
            key = col['key']
            header = col.get('header', key)
            align = col.get('align', 'left')
            width = col_widths[key]
            color = col.get('color', '')
            
            if align == 'right':
                header_parts.append(f"{color}{header:>{width}}{Color.RESET}")
            elif align == 'center':
                header_parts.append(f"{color}{header:^{width}}{Color.RESET}")
            else:
                header_parts.append(f"{color}{header:<{width}}{Color.RESET}")
        
        lines.append("  ".join(header_parts))
        lines.append("  ".join(Color.DIM + "─" * col_widths[col['key']] + Color.RESET 
                             for col in self.columns))
        
        # Rows
        for row in self.rows:
            row_parts = []
            for col in self.columns:
                key = col['key']
                align = col.get('align', 'left')
                width = col_widths[key]
                color = col.get('color', '')
                value = str(row.get(key, ''))
                
                if align == 'right':
                    row_parts.append(f"{color}{value:>{width}}{Color.RESET}")
                elif align == 'center':
                    row_parts.append(f"{color}{value:^{width}}{Color.RESET}")
                else:
                    row_parts.append(f"{color}{value:<{width}}{Color.RESET}")
            
            lines.append("  ".join(row_parts))
        
        return "\n".join(lines)
    
    def print(self):
        print(self.render())


class TreeView:
    """Tree-view renderer for hierarchical data."""
    
    def __init__(self, root_label: str = ""):
        self.root_label = root_label
        self.nodes: Dict[str, Dict] = {}
        self.children: Dict[str, List[str]] = {}
        self.root_id = "root"
        self.nodes[self.root_id] = {"label": root_label, "data": None}
        self.children[self.root_id] = []
    
    def add_node(self, parent_id: str, node_id: str, label: str, 
                 data: Any = None, expanded: bool = True):
        self.nodes[node_id] = {"label": label, "data": data, "expanded": expanded}
        self.children[node_id] = []
        if parent_id in self.children:
            self.children[parent_id].append(node_id)
    
    def render(self, node_id: str = None, prefix: str = "", is_last: bool = True) -> List[str]:
        if node_id is None:
            node_id = self.root_id
        
        lines = []
        node = self.nodes[node_id]
        kids = self.children.get(node_id, [])
        
        if node_id != self.root_id:
            connector = Symbols.TREE_LAST if is_last else Symbols.TREE_BRANCH
            lines.append(f"{prefix}{connector} {node['label']}")
            new_prefix = prefix + (("    " if is_last else Symbols.TREE_VERTICAL + "   "))
        else:
            new_prefix = prefix
        
        for i, child_id in enumerate(kids):
            child_last = (i == len(kids) - 1)
            lines.extend(self.render(child_id, new_prefix, child_last))
        
        return lines
    
    def print(self):
        for line in self.render():
            print(line)


class TokenTracker:
    """Real-time token usage tracker."""
    
    def __init__(self):
        self.usage: Dict[str, Dict[str, int]] = {}  # model -> {input, output, total}
        self._lock = threading.Lock()
        self.daily_limit: Optional[int] = None
        self.free_tier_models: Set[str] = set()
    
    def add_usage(self, model: str, input_tokens: int, output_tokens: int):
        with self._lock:
            if model not in self.usage:
                self.usage[model] = {"input": 0, "output": 0, "total": 0}
            self.usage[model]["input"] += input_tokens
            self.usage[model]["output"] += output_tokens
            self.usage[model]["total"] += input_tokens + output_tokens
    
    def get_summary(self) -> Dict[str, Any]:
        with self._lock:
            total_input = sum(m["input"] for m in self.usage.values())
            total_output = sum(m["output"] for m in self.usage.values())
            total = sum(m["total"] for m in self.usage.values())
            
            return {
                "by_model": dict(self.usage),
                "totals": {"input": total_input, "output": total_output, "total": total},
                "daily_limit": self.daily_limit,
                "remaining": self.daily_limit - total if self.daily_limit else None
            }
    
    def render(self) -> str:
        summary = self.get_summary()
        lines = []
        
        lines.append(f"{Color.BOLD}Token Usage Summary{Color.RESET}")
        lines.append(f"{Color.DIM}{'─' * 40}{Color.RESET}")
        
        # Per model
        table = Table([
            {"key": "model", "header": "Model", "width": 25},
            {"key": "input", "header": "Input", "align": "right", "width": 12},
            {"key": "output", "header": "Output", "align": "right", "width": 12},
            {"key": "total", "header": "Total", "align": "right", "width": 12, "color": Color.BOLD},
        ])
        
        for model, data in summary["by_model"].items():
            is_free = model in self.free_tier_models
            color = Color.GREEN if is_free else Color.WHITE
            table.add_row({
                "model": f"{color}{model}{Color.RESET}",
                "input": f"{data['input']:,}",
                "output": f"{data['output']:,}",
                "total": f"{data['total']:,}"
            })
        
        lines.append(table.render())
        lines.append(f"{Color.DIM}{'─' * 40}{Color.RESET}")
        
        totals = summary["totals"]
        lines.append(f"{Color.BOLD}Total:{Color.RESET} {totals['total']:,} tokens "
                    f"({totals['input']:,} in / {totals['output']:,} out)")
        
        if summary["daily_limit"]:
            remaining = summary["remaining"]
            pct = (remaining / summary["daily_limit"]) * 100 if summary["daily_limit"] > 0 else 0
            color = Color.GREEN if pct > 50 else Color.YELLOW if pct > 20 else Color.RED
            lines.append(f"{Color.BOLD}Daily Limit:{Color.RESET} {summary['daily_limit']:,} "
                        f"({color}{remaining:,} remaining, {pct:.0f}%{Color.RESET})")
        
        return "\n".join(lines)


class Dashboard:
    """Main dashboard orchestrator."""
    
    def __init__(self, title: str = "Omni-Agent Dashboard"):
        self.title = title
        self.sections: List[Callable[[], str]] = []
        self._running = False
        self._thread: Optional[threading.Thread] = None
        self._refresh_rate = 2.0  # seconds
        self._lock = threading.Lock()
        self.spinners: Dict[str, Spinner] = {}
        self.progress_bars: Dict[str, ProgressBar] = {}
    
    def add_section(self, render_func: Callable[[], str]):
        """Add a section to the dashboard."""
        with self._lock:
            self.sections.append(render_func)
    
    def start(self, refresh_rate: float = 2.0):
        """Start live dashboard updates."""
        self._refresh_rate = refresh_rate
        self._running = True
        self._thread = threading.Thread(target=self._render_loop, daemon=True)
        self._thread.start()
    
    def stop(self):
        """Stop live dashboard."""
        self._running = False
        if self._thread:
            self._thread.join(timeout=1.0)
        # Final render
        self.render_once()
    
    def _render_loop(self):
        while self._running:
            self.render_once()
            time.sleep(self._refresh_rate)
    
    def render_once(self):
        """Render dashboard once."""
        # Clear screen (ANSI)
        print("\033[2J\033[H", end='')
        
        # Title
        term_width = shutil.get_terminal_size().columns
        print(f"{Color.BOLD}{Color.CYAN}{self.title}{Color.RESET}")
        print(f"{Color.DIM}{'═' * min(term_width, 80)}{Color.RESET}")
        print()
        
        # Sections
        for section in self.sections:
            try:
                output = section()
                if output:
                    print(output)
                    print()
            except Exception as e:
                print(f"{Color.RED}Error rendering section: {e}{Color.RESET}")
                print()
    
    def create_spinner(self, name: str, message: str, color: str = Color.CYAN) -> Spinner:
        """Create and track a spinner."""
        spinner = Spinner(message, color)
        self.spinners[name] = spinner
        return spinner
    
    def create_progress(self, name: str, total: int, **kwargs) -> ProgressBar:
        """Create and track a progress bar."""
        pb = ProgressBar(total, **kwargs)
        self.progress_bars[name] = pb
        return pb


# Convenience functions for common dashboard patterns
def create_install_dashboard(skills: List[str]) -> Dashboard:
    """Create a dashboard for skill installation."""
    db = Dashboard("Skill Installation")
    
    progress = db.create_progress("install", len(skills), label="Installing", width=30)
    status_lines = {s: "pending" for s in skills}
    
    def render():
        lines = []
        for skill in skills:
            status = status_lines.get(skill, "pending")
            lines.append(StatusIndicator.render(status, skill))
        return "\n".join(lines)
    
    db.add_section(render)
    return db


def create_swarm_dashboard(orchestrator: Any) -> Dashboard:
    """Create a dashboard for swarm monitoring."""
    db = Dashboard("Swarm Monitor")
    
    def render():
        status = orchestrator.get_status()
        lines = []
        lines.append(f"{Color.BOLD}Swarm: {status['name']}{Color.RESET}")
        lines.append(f"Status: {Color.GREEN if status['running'] else Color.RED}"
                    f"{'Running' if status['running'] else 'Stopped'}{Color.RESET}")
        lines.append("")
        lines.append(f"{Color.BOLD}Workers:{Color.RESET}")
        
        for wname, winfo in status['workers'].items():
            status_color = {
                'waiting': Color.GRAY,
                'working': Color.CYAN,
                'stopped': Color.YELLOW,
                'killed': Color.RED,
                'error': Color.RED
            }.get(winfo['status'], Color.WHITE)
            
            task_info = f" → {winfo['current_task']}" if winfo['current_task'] else ""
            lines.append(f"  {status_color}●{Color.RESET} {wname} ({winfo['role']}, {winfo['model']}){task_info}")
        
        lines.append("")
        lines.append(f"{Color.BOLD}Tasks:{Color.RESET}")
        for tid, tinfo in status['tasks'].items():
            status_color = {
                'pending': Color.GRAY,
                'running': Color.CYAN,
                'completed': Color.GREEN,
                'failed': Color.RED,
                'cancelled': Color.YELLOW
            }.get(tinfo['status'], Color.WHITE)
            
            worker_info = f" [{tinfo['worker']}]" if tinfo['worker'] else ""
            lines.append(f"  {status_color}●{Color.RESET} {tinfo['name']} ({tinfo['status']}){worker_info}")
        
        return "\n".join(lines)
    
    db.add_section(render)
    return db


def create_token_dashboard(tracker: TokenTracker) -> Dashboard:
    """Create a dashboard for token tracking."""
    db = Dashboard("Token Usage")
    db.add_section(tracker.render)
    return db


# Context managers for clean UX
@contextmanager
def spinner_context(message: str, color: str = Color.CYAN):
    """Context manager for spinner."""
    spinner = Spinner(message, color)
    spinner.start()
    try:
        yield spinner
        spinner.stop(success=True)
    except Exception as e:
        spinner.stop(success=False, final_message=f"{message} - Failed: {e}")
        raise


@contextmanager
def progress_context(total: int, label: str = "", **kwargs):
    """Context manager for progress bar."""
    pb = ProgressBar(total, label=label, **kwargs)
    try:
        yield pb
        pb.finish()
    except Exception:
        print()  # Ensure newline
        raise


def print_header(title: str, subtitle: str = ""):
    """Print a styled header."""
    term_width = shutil.get_terminal_size().columns
    width = min(term_width, 80)
    print(f"\n{Color.CYAN}{Color.BOLD}{'═' * width}{Color.RESET}")
    print(f"{Color.BOLD}{title}{Color.RESET}")
    if subtitle:
        print(f"{Color.DIM}{subtitle}{Color.RESET}")
    print(f"{Color.CYAN}{'═' * width}{Color.RESET}\n")


def print_section(title: str):
    """Print a section header."""
    print(f"\n{Color.BOLD}{Color.BLUE}{title}{Color.RESET}")
    print(f"{Color.DIM}{'─' * len(title)}{Color.RESET}")


def print_kv(key: str, value: str, key_color: str = Color.CYAN, value_color: str = Color.WHITE):
    """Print a key-value pair."""
    print(f"  {key_color}{key}:{Color.RESET} {value_color}{value}{Color.RESET}")


def print_list(items: List[str], bullet: str = None, color: str = Color.WHITE):
    """Print a list with bullets."""
    bullet = bullet or Symbols.ARROW
    for item in items:
        print(f"  {color}{bullet}{Color.RESET} {item}")


def confirm(prompt: str, default: bool = True) -> bool:
    """Ask for confirmation."""
    suffix = " [Y/n]" if default else " [y/N]"
    while True:
        try:
            resp = input(f"{Color.YELLOW}{prompt}{suffix}{Color.RESET} ").strip().lower()
            if not resp:
                return default
            if resp in ('y', 'yes'):
                return True
            if resp in ('n', 'no'):
                return False
        except (EOFError, KeyboardInterrupt):
            print()
            return False


# Initialize colors based on platform
if not Color.supported():
    Color.disable()

# Export main classes
__all__ = [
    'Color', 'Symbols', 'Spinner', 'ProgressBar', 'StatusIndicator',
    'Table', 'TreeView', 'TokenTracker', 'Dashboard',
    'create_install_dashboard', 'create_swarm_dashboard', 'create_token_dashboard',
    'spinner_context', 'progress_context',
    'print_header', 'print_section', 'print_kv', 'print_list', 'confirm',
    'IS_WINDOWS', 'IS_WSL', 'IS_MACOS', 'IS_LINUX'
]