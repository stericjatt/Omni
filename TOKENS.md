# Token economics and savings

Omni pairs lean rules, bounded reads, surgical edits, and free-model routing through OmniRoute. The table and sections below list the savings vectors and the arithmetic behind the README charts.

---

## Savings vectors

| Vector | Mechanism | Typical reduction | Category |
| :--- | :--- | :--- | :--- |
| Caveman output compression | Short prose, no preamble or recap, structured answers | 50% – 70% | Output tokens |
| Mem-search recall | 3-layer index and search instead of reading whole files | ~10x recall efficiency | Input tokens |
| Bounded reads | `rg -n` symbol scans and line slices (`head`, `tail`) | 60% – 80% | Input tokens |
| Surgical diffs | Exact target/replacement edits instead of rewriting files | 80% | Output and input tokens |
| Skill-based model routing | Small models for scouting and compaction; flagship for coding | ~40% | Cost |
| OmniRoute + OpenRouter `:free` | Free-tier routing across 20+ free models | 200k – 500k tokens per day | Free capacity |

### 1. Caveman output compression (50% – 70%)
Standard agent replies include filler ("Sure, I can help with that", recaps, repeated code). The `caveman` skill removes preamble and filler and uses short structured answers. This cuts output generation by **50% to 70%**.

### 2. Mem-search recall (~10x)
Reading whole file trees floods the context. The `mem-search` index uses lightweight inverted indexes, symbol lookups, and `rg -n` before any file is read. That gives about **10x** better recall per query.

### 3. Bounded reads (60% fewer input tokens)
Read symbol ranges, not whole files or logs. This cuts input context overhead by about **60%**.

### 4. Surgical diffs and edits (80% fewer output tokens)
Change only the target lines instead of rewriting a file. This cuts edit output by about **80%** and avoids whole-file regeneration errors.

### 5. Skill-based model routing (~40% lower cost)
Send scouting, syntax checks, and formatting to fast models. Keep flagship models for architecture and hard coding. This lowers paid API spend by about **40%**.

### 6. OmniRoute + OpenRouter `:free` (200k – 500k tokens/day)
OmniRoute runs locally and routes across OpenRouter `:free` models (for example `z-ai/glm-5.3:free`, `recursive/flint-v1.1:free`, `prime-intellect/intellect-4:free`, `cohere/north-mini-code:free`) with automatic failover. Estimated free capacity is **200,000 to 500,000 tokens per day**, based on **200k** conservative and **500k** typical use.

---

## Baseline and cost assumptions

The charts in `assets/token-savings-chart.svg` use these estimates for one typical coding task:

| Metric | Baseline (manual) | omni-agent | Change |
| :--- | ---: | ---: | ---: |
| Input tokens | 15,000 | 5,250 | -65% |
| Output tokens | 8,000 | 2,000 | -75% |
| Total tokens | 23,000 | 7,250 | -68% |

Cost per 100 tasks (list prices, USD):

| Setup | Cost per 100 tasks |
| :--- | ---: |
| Manual GPT-4o | $50 |
| Manual Claude 3.5 | $42 |
| Manual mix | $30 |
| omni-agent (paid models) | $9.60 |
| omni-agent with OmniRoute `:free` | $0 |

`$9.60` is about $0.10 per task. Free capacity is **200k – 500k tokens per day** while `:free` provider capacity lasts. These numbers are estimates: real token use depends on task type, and free-model availability depends on provider limits and time of day.

---

## Combined workflow

With the default pack (82 custom MIT skills + 18 upstream skills = 100 skills) and the lean loop (`Think -> Act -> Execute -> Brake`), a typical task saves about **65% of input**, **75% of output**, and **68% of total tokens**. Free-tier routing can cover most routine work at **$0**.
