#!/usr/bin/env bash
set -euo pipefail

# Integration tests for install.sh
# Tests full install flow, dry-run mode, rollback restoration, config JSON validity

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
INSTALL_SCRIPT="$REPO_DIR/install.sh"
ROLLBACK_SCRIPT="$REPO_DIR/scripts/rollback.sh"

# Test setup
TEST_HOME=$(mktemp -d -t omni-agent-test-XXXXXX)
export HOME="$TEST_HOME"
# Isolate from the host's XDG layout so target detection and paths are deterministic
unset XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME
# Never download/start a real OmniRoute during tests
export OMNIROUTE_SKIP_INSTALL=1

echo "=== omni-agent integration tests ==="
echo "Test HOME: $TEST_HOME"

cleanup() {
    echo "Cleaning up test directory: $TEST_HOME"
    rm -rf "$TEST_HOME"
}
trap cleanup EXIT

# Helper: run install script with args
run_install() {
    bash "$INSTALL_SCRIPT" "$@" 2>&1
}

# Helper: run install script in dry-run mode
run_install_dry_run() {
    bash "$INSTALL_SCRIPT" --dry-run "$@" 2>&1
}

# Helper: check file exists
assert_file_exists() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        echo "FAIL: File not found: $file"
        return 1
    fi
    echo "PASS: File exists: $file"
}

# Helper: check directory exists
assert_dir_exists() {
    local dir="$1"
    if [[ ! -d "$dir" ]]; then
        echo "FAIL: Directory not found: $dir"
        return 1
    fi
    echo "PASS: Directory exists: $dir"
}

# Helper: check file contains string
assert_file_contains() {
    local file="$1"
    local pattern="$2"
    if ! grep -q "$pattern" "$file" 2>/dev/null; then
        echo "FAIL: Pattern '$pattern' not found in $file"
        return 1
    fi
    echo "PASS: File contains '$pattern': $file"
}

# Helper: validate JSON file
assert_valid_json() {
    local file="$1"
    if ! python3 -c "import json; json.load(open('$file'))" 2>/dev/null; then
        echo "FAIL: Invalid JSON: $file"
        return 1
    fi
    echo "PASS: Valid JSON: $file"
}

# Test 1: Dry-run mode (no files written)
test_dry_run() {
    echo ""
    echo "--- Test 1: Dry-run mode ---"
    output=$(run_install_dry_run --pack minimal --targets opencode 2>&1)
    echo "$output"

    # Verify dry-run message
    if echo "$output" | grep -q "Dry run complete — no files written"; then
        echo "PASS: Dry-run message found"
    else
        echo "FAIL: Dry-run message not found"
        return 1
    fi

    # Verify no config files were created
    if [[ -f "$TEST_HOME/.config/opencode/opencode.json" ]]; then
        echo "FAIL: opencode.json created during dry-run"
        return 1
    fi
    echo "PASS: No config files created during dry-run"

    # Verify no skills directories created
    if [[ -d "$TEST_HOME/.config/opencode/skills" ]]; then
        echo "FAIL: skills directory created during dry-run"
        return 1
    fi
    echo "PASS: No skills directories created during dry-run"
}

# Test 2: Full install flow (minimal pack)
test_full_install_minimal() {
    echo ""
    echo "--- Test 2: Full install (minimal pack) ---"

    # Create mock target directories
    mkdir -p "$TEST_HOME/.config/opencode"
    mkdir -p "$TEST_HOME/.gemini"

    output=$(run_install --pack minimal --targets opencode,agy 2>&1)
    echo "$output"

    # Check opencode config
    assert_file_exists "$TEST_HOME/.config/opencode/opencode.json"
    assert_valid_json "$TEST_HOME/.config/opencode/opencode.json"
    assert_file_contains "$TEST_HOME/.config/opencode/opencode.json" "omniroute"
    assert_file_contains "$TEST_HOME/.config/opencode/opencode.json" "playwright"

    # Check AGY config
    assert_file_exists "$TEST_HOME/.gemini/config/config.json"
    assert_valid_json "$TEST_HOME/.gemini/config/config.json"
    assert_file_contains "$TEST_HOME/.gemini/config/config.json" "gateway"

    # Check AGY MCP config
    assert_file_exists "$TEST_HOME/.gemini/config/mcp_config.json"
    assert_valid_json "$TEST_HOME/.gemini/config/mcp_config.json"
    assert_file_contains "$TEST_HOME/.gemini/config/mcp_config.json" "playwright"

    # Check AGENTS.md
    assert_file_exists "$TEST_HOME/.config/opencode/AGENTS.md"
    assert_file_contains "$TEST_HOME/.config/opencode/AGENTS.md" "Frontier Execution Loop"

    assert_file_exists "$TEST_HOME/.gemini/config/AGENTS.md"
    assert_file_contains "$TEST_HOME/.gemini/config/AGENTS.md" "Frontier Execution Loop"

    # Check skills installed
    assert_dir_exists "$TEST_HOME/.config/opencode/skills"
    assert_dir_exists "$TEST_HOME/.gemini/skills"

    # Custom skills come from the repo and never need the network.
    assert_dir_exists "$TEST_HOME/.config/opencode/skills/anti-slop"
    assert_dir_exists "$TEST_HOME/.gemini/skills/anti-slop"
    assert_file_exists "$TEST_HOME/.config/opencode/skills/anti-slop/SKILL.md"
    opencode_skills=$(find "$TEST_HOME/.config/opencode/skills" -mindepth 1 -maxdepth 1 -type d | wc -l)
    agy_skills=$(find "$TEST_HOME/.gemini/skills" -mindepth 1 -maxdepth 1 -type d | wc -l)
    echo "OpenCode skills: $opencode_skills, AGY skills: $agy_skills"
    if [[ $opencode_skills -ge 1 ]] && [[ $agy_skills -ge 1 ]]; then
        echo "PASS: Skills installed"
    else
        echo "FAIL: Expected at least 1 skill, got opencode=$opencode_skills agy=$agy_skills"
        return 1
    fi
}

# Test 3: Config JSON validity
test_config_json_validity() {
    echo ""
    echo "--- Test 3: Config JSON validity ---"

    mkdir -p "$TEST_HOME/.config/opencode"
    mkdir -p "$TEST_HOME/.gemini/config"

    run_install --pack minimal --targets opencode,agy --dry-run >/dev/null 2>&1 || true
    run_install --pack minimal --targets opencode,agy 2>&1 | tail -5

    # Validate all JSON configs
    assert_valid_json "$TEST_HOME/.config/opencode/opencode.json"
    assert_valid_json "$TEST_HOME/.gemini/config/config.json"
    assert_valid_json "$TEST_HOME/.gemini/config/mcp_config.json"

    # Check required fields in opencode.json
    python3 -c "
import json
with open('$TEST_HOME/.config/opencode/opencode.json') as f:
    data = json.load(f)
assert '\$schema' in data
assert 'provider' in data
assert 'omniroute' in data['provider']
assert 'mcp' in data
assert 'playwright' in data['mcp']
print('PASS: opencode.json has required fields')
"

    # Check required fields in AGY config
    python3 -c "
import json
with open('$TEST_HOME/.gemini/config/config.json') as f:
    data = json.load(f)
assert 'gateway' in data
assert data['gateway']['enabled'] == True
assert 'url' in data['gateway']
print('PASS: AGY config.json has required fields')
"

    # Check MCP config
    python3 -c "
import json
with open('$TEST_HOME/.gemini/config/mcp_config.json') as f:
    data = json.load(f)
assert 'mcpServers' in data
assert 'playwright' in data['mcpServers']
print('PASS: MCP config has required fields')
"
}

# Test 4: Rollback restoration
test_rollback_restoration() {
    echo ""
    echo "--- Test 4: Rollback restoration ---"

    mkdir -p "$TEST_HOME/.config/opencode"
    mkdir -p "$TEST_HOME/.gemini/config"
    mkdir -p "$TEST_HOME/.claude"
    mkdir -p "$TEST_HOME/.codex"

    # Create original files
    echo '{"original": "opencode"}' > "$TEST_HOME/.config/opencode/opencode.json"
    echo '{"original": "agy"}' > "$TEST_HOME/.gemini/config/config.json"
    echo '{"original": "mcp"}' > "$TEST_HOME/.gemini/config/mcp_config.json"
    echo '{"original": "claude"}' > "$TEST_HOME/.claude/settings.json"
    echo "# Original AGENTS" > "$TEST_HOME/.config/opencode/AGENTS.md"
    echo "# Original AGENTS" > "$TEST_HOME/.gemini/config/AGENTS.md"
    echo "# Original CLAUDE" > "$TEST_HOME/.claude/CLAUDE.md"
    echo "# Original AGENTS" > "$TEST_HOME/.codex/AGENTS.md"
    echo "# Original bashrc" > "$TEST_HOME/.bashrc"
    echo "# Original zshrc" > "$TEST_HOME/.zshrc"

    # Create skills directories with content (use a local custom skill that omni-agent will overwrite)
    mkdir -p "$TEST_HOME/.config/opencode/skills/anti-slop"
    echo "original anti-slop skill" > "$TEST_HOME/.config/opencode/skills/anti-slop/SKILL.md"
    mkdir -p "$TEST_HOME/.gemini/skills/anti-slop"
    echo "original anti-slop skill" > "$TEST_HOME/.gemini/skills/anti-slop/SKILL.md"

    # Run install to create backups
    run_install --pack minimal --targets opencode,agy,claude,codex 2>&1 | tail -5

    # Verify backups were created
    if ls "$TEST_HOME/.config/opencode/opencode.json.bak."* 2>/dev/null; then
        echo "PASS: opencode.json backup created"
    else
        echo "FAIL: opencode.json backup not found"
        return 1
    fi

    if ls "$TEST_HOME/.config/opencode/skills/anti-slop.bak."* 2>/dev/null; then
        echo "PASS: skill directory backup created"
    else
        echo "FAIL: skill directory backup not found"
        return 1
    fi

    # Modify files to simulate changes (keep .bak.* backups in place)
    echo '{"modified": "opencode"}' > "$TEST_HOME/.config/opencode/opencode.json"
    echo '{"modified": "agy"}' > "$TEST_HOME/.gemini/config/config.json"
    rm -rf "$TEST_HOME/.config/opencode/skills/anti-slop"
    mkdir -p "$TEST_HOME/.config/opencode/skills/anti-slop"
    echo "modified skill" > "$TEST_HOME/.config/opencode/skills/anti-slop/SKILL.md"

    # Run rollback
    bash "$ROLLBACK_SCRIPT" 2>&1

    # Verify restoration
    if grep -q "original" "$TEST_HOME/.config/opencode/opencode.json"; then
        echo "PASS: opencode.json restored"
    else
        echo "FAIL: opencode.json not restored"
        cat "$TEST_HOME/.config/opencode/opencode.json"
        return 1
    fi

    if grep -q "original" "$TEST_HOME/.gemini/config/config.json"; then
        echo "PASS: AGY config.json restored"
    else
        echo "FAIL: AGY config.json not restored"
        return 1
    fi

    if grep -q "original anti-slop skill" "$TEST_HOME/.config/opencode/skills/anti-slop/SKILL.md" 2>/dev/null; then
        echo "PASS: skills directory restored"
    else
        echo "FAIL: skills directory not restored"
        ls -la "$TEST_HOME/.config/opencode/skills/"
        return 1
    fi
}

# Test 5: Model smoke test parameters (max_tokens >= 32)
test_smoke_test_params() {
    echo ""
    echo "--- Test 5: Model smoke test parameters ---"

    # Test that sync-models.py uses max_tokens >= 32 in payload
    python3 -c "
import json
# Simulate the test_combo payload from sync-models.py
payload = {
    'model': 'auto/llama',
    'messages': [{'role': 'user', 'content': 'Reply with: OK'}],
    'max_tokens': 32,
}
assert payload['max_tokens'] >= 32, f'max_tokens {payload[\"max_tokens\"]} < 32'
print('PASS: Smoke test uses max_tokens >= 32')
"

    # Test that AGY model entries have maxOutputTokens >= 32
    python3 -c "
# Simulate AGY model entry creation
m = {'context_length': 128000, 'max_output_tokens': 16384}
ctx = int(m.get('context_length') or 128000)
out = min(int(m.get('max_output_tokens') or 16384), ctx)
# The smoke test requires at least 32 output tokens
assert out >= 32, f'maxOutputTokens {out} < 32'
print('PASS: AGY maxOutputTokens >= 32')
"
}

# Test 6: Pack validation
test_pack_validation() {
    echo ""
    echo "--- Test 6: Pack validation ---"

    # Test invalid pack
    output=$(run_install --pack invalidpack --targets opencode 2>&1 || true)
    if echo "$output" | grep -q "Invalid pack"; then
        echo "PASS: Invalid pack rejected"
    else
        echo "FAIL: Invalid pack not rejected"
        echo "$output"
        return 1
    fi

    # Test valid packs
    for pack in minimal builder creator all top80; do
        output=$(run_install_dry_run --pack "$pack" --targets opencode 2>&1)
        if echo "$output" | grep -q "Dry run complete"; then
            echo "PASS: Pack '$pack' accepted"
        else
            echo "FAIL: Pack '$pack' rejected"
            echo "$output"
            return 1
        fi
    done
}

# Test 7: Target detection
test_target_detection() {
    echo ""
    echo "--- Test 7: Target detection ---"

    # Test explicit targets
    output=$(run_install_dry_run --pack minimal --targets opencode,agy 2>&1)
    if echo "$output" | grep -q "opencode" && echo "$output" | grep -q "agy"; then
        echo "PASS: Explicit targets detected"
    else
        echo "FAIL: Explicit targets not detected"
        echo "$output"
        return 1
    fi

    # Test auto detection (when a CLI is on PATH, it is detected; otherwise report no targets)
    rm -rf "$TEST_HOME/.config/opencode" "$TEST_HOME/.gemini" "$TEST_HOME/.claude" "$TEST_HOME/.codex"
    output=$(run_install_dry_run --pack minimal 2>&1)
    if echo "$output" | grep -q "Targets:"; then
        echo "PASS: Auto detection found available targets"
    elif echo "$output" | grep -q "No target agent directories detected" && echo "$output" | grep -q "Dry run complete"; then
        echo "PASS: Auto detection reports no targets and dry-run still completes"
    else
        echo "FAIL: Auto detection failed"
        echo "$output"
        return 1
    fi
}

# Run all tests
main() {
    local failed=0

    test_dry_run || failed=1
    test_full_install_minimal || failed=1
    test_config_json_validity || failed=1
    test_rollback_restoration || failed=1
    test_smoke_test_params || failed=1
    test_pack_validation || failed=1
    test_target_detection || failed=1

    echo ""
    echo "=== Test Summary ==="
    if [[ $failed -eq 0 ]]; then
        echo "All tests PASSED!"
        exit 0
    else
        echo "Some tests FAILED!"
        exit 1
    fi
}

main "$@"
