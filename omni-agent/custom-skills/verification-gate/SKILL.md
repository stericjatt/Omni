---
name: verification-gate
description: Use before claiming work is complete to run verification commands and require evidence before assertions.
---

# verification-gate

**Summary:** Hard stop before claiming work is complete — requires running verification commands and confirming output before making any success claims; evidence before assertions always.

## When to Use
- Before committing or creating PRs
- Before claiming a feature is complete, fixed, or passing
- After implementing any change that needs validation
- When about to report "done" to the user

## Procedure
1. **Identify acceptance criteria** — What must be true for this to be "done"?
2. **Run verification commands** — Execute the actual tests, checks, or commands that prove the criteria
3. **Confirm output** — Read the actual command output, don't assume success
4. **Only then claim completion** — Never assert success without fresh tool output

## Examples
```bash
# ❌ Bad: "Tests pass" (assumption)
# ✅ Good: Run ./scripts/doctor.sh and show output

# ❌ Bad: "Config is valid" (assumption)
# ✅ Good: Run `bash -n scripts/*.sh && python3 -m py_compile scripts/*.py` and show output
```

## Anti-Patterns to Avoid
- "It should work" without running it
- "The tests passed earlier" (stale)
- "I verified manually" (no evidence)
- Skipping verification because "it's a small change"

## Integration
This skill is automatically invoked by `dev-finish` and `verify-before-completion` workflows.