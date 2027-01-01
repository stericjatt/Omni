#!/usr/bin/env bash
# Platform detection and cross-platform utilities for omni-agent
# Source this file: source "$(dirname "$0")/platform.sh"

set -euo pipefail

# Detect OS and architecture
detect_platform() {
  local uname_s
  uname_s="$(uname -s 2>/dev/null || echo unknown)"

  case "$uname_s" in
    Linux*)     PLATFORM_OS="linux" ;;
    Darwin*)    PLATFORM_OS="macos" ;;
    CYGWIN*|MINGW*|MSYS*) PLATFORM_OS="windows" ;;
    *)          PLATFORM_OS="unknown" ;;
  esac

  # Additional Windows detection via env vars
  if [[ -n "${OS:-}" && "$OS" == "Windows_NT" ]] || [[ -n "${WINDIR:-}" ]]; then
    PLATFORM_OS="windows"
  fi

  case "$(uname -m 2>/dev/null || echo unknown)" in
    x86_64|amd64)   PLATFORM_ARCH="x64" ;;
    aarch64|arm64)  PLATFORM_ARCH="arm64" ;;
    armv7l|armv7)   PLATFORM_ARCH="arm" ;;
    *)              PLATFORM_ARCH="unknown" ;;
  esac

  export PLATFORM_OS PLATFORM_ARCH
}

# Get user's home directory (cross-platform)
get_home_dir() {
  # HOME first (tests, Git Bash), then USERPROFILE on Windows
  echo "${HOME:-${USERPROFILE:-}}"
}

# Get config directory: same ~/.config layout on every OS (OpenCode reads ~/.config/opencode)
get_config_dir() {
  local home
  home="$(get_home_dir)"

  if [[ -n "${XDG_CONFIG_HOME:-}" ]]; then
    echo "$XDG_CONFIG_HOME"
  else
    echo "$home/.config"
  fi
}

# Get data directory
get_data_dir() {
  local home
  home="$(get_home_dir)"

  if [[ -n "${XDG_DATA_HOME:-}" ]]; then
    echo "$XDG_DATA_HOME"
  else
    echo "$home/.local/share"
  fi
}

# Get shell profile files (cross-platform)
get_shell_profiles() {
  local home
  home="$(get_home_dir)"

  if [[ "$PLATFORM_OS" == "windows" ]]; then
    # PowerShell profile and POSIX profiles for Git Bash
    echo "$home/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1"
    echo "$home/.bashrc"  # Git Bash
    echo "$home/.zshrc"   # Git Bash / WSL
  else
    echo "$home/.bashrc"
    echo "$home/.zshrc"
    echo "$home/.profile"
    echo "$home/.bash_profile"
  fi
}

# Get Claude config directory (cross-platform: ~/.claude on every OS)
get_claude_config_dir() {
  echo "$(get_home_dir)/.claude"
}

# Get Codex config directory (cross-platform: ~/.codex on every OS)
get_codex_config_dir() {
  echo "$(get_home_dir)/.codex"
}

# Get AGY config directory (cross-platform)
get_agy_config_dir() {
  echo "$(get_home_dir)/.gemini/config"
}

# Get OpenCode config directory (cross-platform)
get_opencode_config_dir() {
  echo "$(get_config_dir)/opencode"
}

# Check if a command exists (cross-platform)
command_exists() {
  # Works in bash on Linux, macOS, and Windows Git Bash
  command -v "$1" >/dev/null 2>&1
}

# Get command path (cross-platform)
get_command_path() {
  command -v "$1" 2>/dev/null || true
}

# Python command (python3 on Unix, python or python3 on Windows)
get_python_cmd() {
  if command_exists python3; then
    echo "python3"
  elif command_exists python; then
    echo "python"
  else
    echo "python3"  # default fallback
  fi
}

# Node/npm command (handles npx)
get_npm_cmd() {
  if command_exists npm; then
    echo "npm"
  else
    echo "npm"
  fi
}

# Check if npx is available
get_npx_cmd() {
  if command_exists npx; then
    echo "npx"
  elif [[ "$PLATFORM_OS" == "windows" ]] && command_exists npx.cmd; then
    echo "npx.cmd"
  else
    echo "npx"
  fi
}

# Start a background process (cross-platform)
start_background_process() {
  local cmd=("$@")
  local log_file="${1:-/dev/null}"

  if [[ "$PLATFORM_OS" == "windows" ]]; then
    # Git Bash / WSL fallback
    nohup "${cmd[@]}" >>"$log_file" 2>&1 &
  else
    # Unix: use start_new_session via setsid or nohup
    if command_exists setsid; then
      setsid "${cmd[@]}" >>"$log_file" 2>&1 &
    else
      nohup "${cmd[@]}" >>"$log_file" 2>&1 &
    fi
  fi
}

# Check if a local HTTP endpoint is reachable
check_http_endpoint() {
  local url="$1"
  local timeout="${2:-3}"

  if command_exists curl; then
    curl -sf --max-time "$timeout" "$url" >/dev/null 2>&1
  elif command_exists wget; then
    wget --spider --timeout="$timeout" -q "$url" >/dev/null 2>&1
  elif [[ "$PLATFORM_OS" == "windows" ]] && command_exists powershell.exe; then
    powershell.exe -NoProfile -Command "try { Invoke-WebRequest -Uri '$url' -TimeoutSec $timeout -UseBasicParsing } catch { exit 1 }" >/dev/null 2>&1
  else
    return 1
  fi
}

# Path normalization (convert to native format)
normalize_path() {
  local path="$1"

  if [[ "$PLATFORM_OS" == "windows" ]]; then
    # Convert forward slashes to backslashes for native Windows commands
    echo "$path" | sed 's|/|\\|g'
  else
    echo "$path"
  fi
}

# Initialize platform detection on source
detect_platform

# Export functions for use in other scripts
export -f get_home_dir get_config_dir get_data_dir command_exists get_command_path
export -f get_claude_config_dir get_codex_config_dir get_agy_config_dir get_opencode_config_dir
export -f get_python_cmd get_npm_cmd get_npx_cmd start_background_process check_http_endpoint
export -f normalize_path get_shell_profiles
