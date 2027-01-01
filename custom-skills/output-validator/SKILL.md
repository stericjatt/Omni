---
name: output-validator
description: "Validates model outputs against schemas, constraints, tests - auto-retries on failure with feedback"
---
# `output-validator`

**Cluster:** Quality & Verification  
**Status:** Enabled (core packs: precision, swarm-ready)

## When It Triggers
- Code generation (syntax, types, tests)
- Structured output (JSON, YAML, TOML schemas)
- Command generation (bash -n, dry-run)
- File edits (diff validity, no regressions)
- User-defined constraints

## Validation Layers

### 1. Syntax / Parse Check
| Output Type | Validator | Tool |
|-------------|-----------|------|
| Python | `python3 -m py_compile` | stdlib |
| JavaScript | `node --check` | Node.js |
| TypeScript | `tsc --noEmit` | TypeScript |
| JSON | `jq empty` | jq |
| YAML | `yamllint -d relaxed` | yamllint |
| Bash | `bash -n` | bash |
| SQL | `sqlfluff lint` | sqlfluff |

### 2. Schema Validation
- JSON Schema (Draft 2020-12)
- OpenAPI 3.0 / 3.1
- Protobuf / Avro (if definitions present)
- Custom: `zod`, `pydantic`, `joi` schemas in project

### 3. Semantic / Constraint Validation
- **Tests**: Run project test suite on generated code
- **Types**: `mypy`, `pyright`, `tsc` strict mode
- **Lint**: Project's configured linter (ruff, eslint, etc.)
- **Custom rules**: User-defined predicates (e.g., "no console.log", "max 50 lines")

### 4. Regression Check
- Diff vs baseline (if exists)
- Run related tests only (affected file detection)
- Performance: benchmark if flagged

## Retry Logic
```
Attempt 1: Generate → Validate
    ↓ fail
Attempt 2: Generate + error feedback → Validate
    ↓ fail
Attempt 3: Generate + error + simpler approach hint → Validate
    ↓ fail
Escalate to user with all 3 attempts + errors
```
- Max 3 auto-retries
- Each retry adds validation error to prompt context
- Tracks `validation_retries` metric per task type

## Integration
- **verification-gate**: Final gate before commit/PR
- **systematic-debug-verify**: Uses validator for bug fix verification
- **swarm-coordinator**: Validates worker outputs before aggregation
- **learning-loop**: Records validation failures as negative examples

## Metrics
- First-pass validation rate (target >80%)
- Auto-retry success rate (target >50% of failures)
- False positive rate (valid code rejected, target <2%)
- Validation latency (target <5s for syntax, <30s for tests)

## Connected Nodes
[[verification-gate]] | [[precision-enforcer]] | [[systematic-debug-verify]] | [[swarm-coordinator]] | [[benchmark-runner]]