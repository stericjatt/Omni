---
name: skill-factory
description: "Generates new skills from successful patterns - analyzes repetitions, creates SKILL.md, registers in manifest"
---
# `skill-factory`

**Cluster:** Self-Improvement & Adaptation  
**Status:** Enabled (core packs: learning, swarm-ready)

## When It Triggers
- `learning-loop` detects pattern with >5 repetitions, >70% success
- User invokes `/skill-create "pattern description"`
- Swarm workflow discovers reusable coordination pattern
- Periodic audit (weekly) of task patterns

## Skill Generation Pipeline

### 1. Pattern Analysis
```python
pattern = {
    "name": "kebab-case-from-description",
    "trigger": "User asks to create skill/file/command with multi-word name",
    "steps": [
        "Extract keywords",
        "Convert to kebab-case",
        "Check collision in manifest",
        "Create directory + SKILL.md template"
    ],
    "success_rate": 0.92,
    "invocations": 47
}
```

### 2. Template Selection
| Skill Type | Template | Example |
|------------|----------|---------|
| Quality/Validator | `output-validator` pattern | anti-slop, precision-enforcer |
| Optimization | `token-optimizer` pattern | compact-communicator, context-architect |
| Orchestration | `swarm-coordinator` pattern | subagent-orchestrator, adversarial-swarm-council |
| Learning | `learning-loop` pattern | prompt-refiner, skill-factory |
| Domain | Custom | generate-fresh-ideas, feynman-gap-examiner |

### 3. SKILD.md Generation
```markdown
---
name: {kebab_name}
description: "{one_sentence_from_pattern}"
---
# `{kebab_name}`

**Cluster:** {inferred_cluster}  
**Status:** Enabled (core packs: {suggested_packs})

## When It Triggers
{extracted_triggers}

## {Core_Concept}
{extracted_methodology}

## Connected Nodes
{inferred_connections}
```

### 4. Registration
- Add to `skills-manifest.json` (custom section)
- Suggest pack membership based on cluster
- Create directory in `custom-skills/`
- Run validation: `python3 -m py_compile` on any scripts

## Quality Gates
- Must have: name, description, trigger, methodology, connections
- Must pass: lint, no placeholder text, valid markdown
- Must not: duplicate existing skill >80% similarity
- Human approval required before auto-enable

## Integration
- **learning-loop**: Primary pattern source
- **prompt-refiner**: Refines skill descriptions
- **verification-gate**: Validates generated skills
- **swarm-coordinator**: Can spawn skill-factory workers

## Connected Nodes
[[learning-loop]] | [[prompt-refiner]] | [[verification-gate]] | [[swarm-coordinator]] | [[self-prompt-refiner]]