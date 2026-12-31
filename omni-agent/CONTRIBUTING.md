# Contributing Guidelines

Thank you for contributing to omni-agent! This document outlines how to contribute effectively.

## Quick Start

1. **Fork** the repository
2. **Clone** your fork: `git clone https://github.com/your-username/Omni.git`
3. **Create a branch**: `git checkout -b feature/your-feature`
4. **Make changes** following the guidelines below
5. **Test** your changes: `./scripts/doctor.sh`
6. **Submit a PR** with a clear description

## Types of Contributions

### 🐛 Bug Reports

Use the GitHub issue template. Include:
- OS, CLI versions (`opencode --version`, `agy --version`, etc.)
- Steps to reproduce
- Expected vs actual behavior
- Relevant logs (`./scripts/doctor.sh` output, `/tmp/omniroute.log`)

### 💡 Feature Requests

Open an issue with:
- Clear problem statement
- Proposed solution
- Alternatives considered
- Impact on existing users

### 📝 Documentation

Docs are in `/docs`. Fix typos, add examples, clarify confusing sections.

### 🔧 Code Changes

- **Installer** (`install.sh`): Core logic in embedded Python
- **Sync models** (`scripts/sync-models.py`): Model fetching/testing
- **Doctor** (`scripts/doctor.sh`): Health checks
- **Rollback** (`scripts/rollback.sh`): Backup restoration
- **Configs** (`configs/`): Templates for each CLI
- **Custom skills** (`custom-skills/`): MIT-licensed skills
- **Manifest** (`skills-manifest.json`): Upstream skill sources

### 🎓 New Skills

#### Custom Skills (MIT, in this repo)

1. Create directory: `custom-skills/your-skill-name/`
2. Add `SKILL.md` with frontmatter:
   ```markdown
   ---
   name: your-skill-name
   description: One-line description
   version: 1.0.0
   ---
   ```
3. Add any scripts/references
4. Test: `./install.sh --pack minimal --targets opencode --dry-run`
5. Verify skill appears in `~/.config/opencode/skills/`

#### Upstream Skills (External Repos)

1. Add entry to `skills-manifest.json`:
   ```json
   {
     "id": "unique-id",
     "repo": "https://github.com/owner/repo.git",
     "path": "auto-skill",  // or "all-skills", "all-skills-prefixed:prefix", or explicit path
     "name": "folder-name",
     "license": "MIT"  // or "see upstream"
   }
   ```
2. Add `id` to relevant pack(s) in `packs` section
3. Test install clones correctly

## Code Style

### Shell Scripts (`*.sh`)

- `set -euo pipefail` at top
- Functions for reusable logic
- Descriptive variable names
- Error messages to stderr
- Consistent indentation (2 spaces)

### Python (`*.py`)

- Type hints where practical
- Docstrings for public functions
- `pathlib` over `os.path`
- Standard library preferred
- `ruff` / `black` compatible

### JSON (`*.json`)

- 2-space indentation
- Trailing commas where valid
- Sorted keys for manifest objects

### Markdown (`*.md`)

- GitHub-flavored markdown
- Mermaid diagrams for architecture
- Tables for comparisons
- Alert blocks (`> [!NOTE]`, `> [!WARNING]`, etc.)

## Testing

### Before Submitting

```bash
# 1. Dry run install
./install.sh --pack top80 --dry-run

# 2. Full install (in test environment)
./install.sh --pack minimal --targets opencode

# 3. Run doctor
./scripts/doctor.sh

# 4. Test rollback
./scripts/rollback.sh

# 5. Verify configs are valid JSON
cat ~/.config/opencode/opencode.json | jq .
cat ~/.gemini/config/config.json | jq .
```

### Test Matrix

| Scenario | Command |
|----------|---------|
| Fresh install (all targets) | `./install.sh --pack top80` |
| Minimal pack | `./install.sh --pack minimal` |
| Specific targets | `./install.sh --targets opencode,agy` |
| No OmniRoute | `./install.sh --no-omniroute` |
| Dry run | `./install.sh --dry-run` |
| Rollback | `./scripts/rollback.sh` |
| Model sync | `python3 scripts/sync-models.py` |
| Doctor check | `./scripts/doctor.sh` |

## Pull Request Process

1. **Title**: Clear, imperative ("Add X", "Fix Y", "Update Z")
2. **Description**: What, why, how tested
3. **Linked Issues**: `Fixes #123` or `Relates to #123`
4. **Commits**: Logical, atomic, descriptive messages
5. **CI**: Must pass (if configured)

### PR Checklist

- [ ] Tests pass (`./scripts/doctor.sh`)
- [ ] No breaking changes without migration path
- [ ] Docs updated if user-facing change
- [ ] Manifest version bumped if skills changed
- [ ] Custom skills have `SKILL.md` and tests
- [ ] Upstream skill entries have correct license

## Release Process

Maintainers only:

1. Update version in `skills-manifest.json`
2. Tag release: `git tag v1.2.3`
3. Push tag: `git push origin v1.2.3`
4. GitHub Actions builds/releases (if configured)

## Code of Conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md). By contributing, you agree to uphold it.

## Questions?

Open a GitHub Discussion or issue. We're happy to help!