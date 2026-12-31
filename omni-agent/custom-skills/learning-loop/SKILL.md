---
name: learning-loop
description: "Captures successful patterns, failed approaches, user corrections - builds personal skill library, improves future performance"
---
# `learning-loop`

**Cluster:** Self-Improvement & Adaptation  
**Status:** Enabled (core packs: learning, swarm-ready)

## When It Triggers
- Task completes (success or failure)
- User provides explicit correction/feedback
- Subagent returns result (delegation outcome)
- Periodic review (daily/weekly)

## Learning Capture

### What Gets Recorded
| Event Type | Data Captured | Retention |
|------------|---------------|-----------|
| Task Success | Approach, tools, skills used, duration, tokens | 90 days |
| Task Failure | Error, hypothesis tried, why it failed, fix | 180 days |
| User Correction | Original output, corrected version, pattern | Permanent |
| Skill Effectiveness | Before/after metrics per skill invocation | 90 days |

### Pattern Extraction
```python
# Pseudocode for pattern mining
patterns = cluster(task_embeddings, min_samples=3)
for pattern in patterns:
    if pattern.success_rate > 0.7 and pattern.count > 5:
        promote_to_skill(pattern)
```

## Personal Skill Library
- Location: `~/.omni-agent/learned-skills/`
- Format: Standard SKILL.md + usage metadata
- Auto-generated from repeated successful patterns
- User can promote/demote/delete

## Feedback Loops

### Explicit (User → System)
- `/learn "pattern description"` → creates/updates skill
- Thumbs up/down on responses → weights patterns
- Correction: "Actually, do X instead" → negative example

### Implicit (System → System)
- Successful task → reinforce skill weights
- Failed task → reduce skill weight, try alternatives
- Token savings → reinforce `token-optimizer` patterns
- User re-asks → detect clarification gap

## Integration
- **skill-factory**: Generates new skills from learned patterns
- **prompt-refiner**: Improves prompts based on what worked
- **model-router**: Learns which models excel at which tasks
- **swarm-coordinator**: Learns optimal worker compositions

## Privacy
- Local-only by default (no cloud sync)
- Optional encrypted backup to user's GitHub/Gist
- Explicit opt-in for any telemetry

## Connected Nodes
[[skill-factory]] | [[prompt-refiner]] | [[model-router]] | [[swarm-coordinator]] | [[self-prompt-refiner]]