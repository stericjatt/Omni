# omni-agent Visual Guide

> **Visual documentation for workflows, token savings, and skill architecture**

---

## 🎬 Installation Flow

```mermaid
flowchart TD
    A[git clone repo] --> B[cd omni-agent]
    B --> C{./install.sh --dry-run?}
    C -->|Yes| D[Preview all changes]
    C -->|No| E[./install.sh --pack top80]
    E --> F[Detect OS & Shell]
    F --> G[Detect installed CLIs]
    G --> H[Install OmniRoute binary]
    H --> I[Start OmniRoute :20128]
    I --> J[Fetch & sync models]
    J --> K[Write verified models]
    K --> L[Deploy skill packs to 4 CLIs]
    L --> M[Configure Playwright MCP]
    M --> N[Run doctor.sh validation]
    N --> O[✅ Ready to code]
```

---

## 🔄 Runtime Model Routing Flow

```mermaid
sequenceDiagram
    participant User
    participant CLI as CLI (OpenCode/AGY/Claude/Codex)
    participant OR as OmniRoute :20128
    participant Providers as Model Providers

    User->>CLI: Send request
    CLI->>OR: POST /v1/chat/completions
    OR->>Providers: Route to best available
    Providers-->>OR: Response
    OR-->>CLI: Unified response
    CLI-->>User: Formatted output

    Note over OR: Auto-failover across<br/>20+ free models + local
```

---

## 🎯 Skill Pack Decision Tree

```mermaid
flowchart TD
    Start([What's your primary work?]) --> CodeHeavy{Code-heavy?}
    CodeHeavy -->|Yes| FullStack{Full-stack / Data?}
    FullStack -->|Yes| Builder[🏗️ builder pack<br/>18 skills]
    FullStack -->|No| Top80a[🏆 top80 pack<br/>80 skills]
    CodeHeavy -->|No| Content{Content / Marketing?}
    Content -->|Yes| Creator[🎨 creator pack<br/>13 skills]
    Content -->|No| Quick{Quick setup?}
    Quick -->|Yes| Minimal[⚡ minimal pack<br/>9 skills]
    Quick -->|No| Top80b[🏆 top80 pack<br/>80 skills]

    classDef pack fill:#e3f2fd,stroke:#1565c0,stroke-width:2px
    class Builder,Creator,Minimal,Top80a,Top80b pack
```

---

## 📊 Token Savings Visualization

### Before omni-agent (Baseline)

```
┌─────────────────────────────────────────────────────────────┐
│                    TASK: Refactor a React component          │
├─────────────────────────────────────────────────────────────┤
│  INPUT TOKENS  ████████████████████████████████████  ~15,000 │
│  OUTPUT TOKENS ████████████████████████████████  ~8,000      │
│  TOTAL COST    ████████████████████████████████████  ~23,000 │
└─────────────────────────────────────────────────────────────┘
```

### After omni-agent (With Token-Lean Loop)

```
┌─────────────────────────────────────────────────────────────┐
│                    TASK: Refactor a React component          │
├─────────────────────────────────────────────────────────────┤
│  INPUT TOKENS  ███████  ~5,250  (65% reduction)             │
│  OUTPUT TOKENS ████  ~2,000    (75% reduction)              │
│  TOTAL COST    ██████  ~7,250   (68% reduction)             │
│                                                              │
│  + FREE TIER: 200k–500k tokens/day via OpenRouter :free     │
└─────────────────────────────────────────────────────────────┘
```

### Savings Breakdown by Vector

```mermaid
xychart-beta
    title "Token Reduction by Optimization Vector"
    x-axis ["Caveman Output", "Mem-Search Recall", "Bounded Reads", "Surgical Diffs", "Model Routing", "OmniRoute Free"]
    y-axis "Reduction %" 0 --> 100
    bar [60, 90, 70, 80, 40, 100]
    line [60, 90, 70, 80, 40, 100]
```

---

## 🌳 Skill Tree Visualization

```mermaid
mindmap
  root((omni-agent<br/>80 Skills))
    Custom_MIT_22[Custom MIT Skills (22)]
      Decision::Adversarial_Swarm_Council
      Decision::Asymmetric_Bet_Designer
      Focus::Attention_Energy_Architect
      Decision::Cognitive_Bias_Redteam
      Decision::Decision_Journal_Postmortem
      Synthesis::Deep_Mesh_Synthesis
      Reasoning::Deliberate_Reference_First
      Focus::Digital_Attention_Detoxer
      Communication::Diplomatic_Conflict_Translator
      Learning::Feynman_Gap_Examiner
      Reasoning::First_Principles_Deconstructor
      Creative::Generate_Fresh_Ideas
      Perspective::Get_More_Perspectives
      Verification::Misinformation_Triage_Engine
      Contribution::Open_Public_Good_Builder
      Communication::Plain_Language_Democratizer
      Reasoning::Precision_Cadence_Reasoner
      Strategy::Quiet_Leverage_Builder
      Prompting::Self_Prompt_Refiner
      Strategy::Strategic_No_Editor
      Debugging::Systematic_Debug_Verify
      Design::Taste_Calibration_Curator
    Upstream_58[Upstream Skills (58)]
      Design_UX[Design & UX (6)]
        frontend-design
        impeccable
        ux-psychology
        laws-of-ux
        ui-ux-pro-max
        web-design-guidelines
      Data_Dashboards[Data & Dashboards (3)]
        data-dashboard-design
        data-visualization
        data-app-ui-review
      Creative[Creative (3)]
        algorithmic-art
        theme-factory
        frontend-slides
      Engineering[Engineering (2)]
        karpathy-guidelines
        react-best-practices
      Decision_Making[Decision Making (5)]
        grill-me
        planning-with-files
        mem-search
        first-principles-deconstructor
        cognitive-bias-redteam
      Communication[Communication (4)]
        caveman
        i-have-adhd
        humanizer
        plain-language-democratizer
      Productivity[Productivity (8)]
        find-skills
        prompt-master
        pdf
        skill-creator
        understand-anything
        herk-edit-kit
        marketingskills
        obsidian-skills
```

---

## 🖥️ Terminal Showcase (Placeholder Descriptions)

### Fresh Install Output

```
┌─ omni-agent installer ────────────────────────────────────┐
│  🔍 Detecting platform...     Linux (Ubuntu 24.04)        │
│  🔍 Detecting shell...        zsh 5.9                     │
│  🔍 Detecting CLIs...         ✅ opencode  ✅ agy          │
│  🔍 Detecting CLIs...         ✅ claude    ✅ codex        │
│  📦 Pack: top80 (80 skills)                                 │
│  📦 Targets: opencode, agy, claude, codex                   │
│                                                           │
│  ⬇ Installing OmniRoute...          [██████████] 100%     │
│  🚀 Starting OmniRoute on :20128...  [██████████] 100%     │
│  🔄 Syncing models from OmniRoute...  [██████████] 100%     │
│     ✅ auto/llama  ✅ auto/glm  ✅ auto/gemini              │
│     ✅ z-ai/glm-5.3:free  ✅ recursive/flint-v1.1:free     │
│     ✅ 7 OpenRouter free models configured                  │
│  🎯 Deploying 80 skills to 4 CLIs...   [██████████] 100%   │
│  🎭 Installing Playwright MCP...       [██████████] 100%   │
│  ✅ Running doctor.sh validation...    [██████████] 100%   │
│                                                           │
│  🎉 Ready! Run: opencode | agy | claude | codex            │
└───────────────────────────────────────────────────────────┘
```

### Doctor.sh Validation Output

```
┌─ omni-agent doctor ───────────────────────────────────────┐
│  ✅ OmniRoute: Running on http://127.0.0.1:20128         │
│  ✅ Models: 10 verified (3 auto/* + 7 OpenRouter free)   │
│  ✅ OpenCode: Config valid, 80 skills, 2 providers       │
│  ✅ AGY: Config valid, 80 skills, gateway + native models│
│  ✅ Claude Code: ANTHROPIC_BASE_URL set, MCP registered  │
│  ✅ Codex CLI: AGENTS.md installed                       │
│  ✅ Playwright MCP: Registered in all 4 CLIs             │
│  ✅ Skills: All 80 SKILL.md files valid                  │
│  ✅ Backups: 4 timestamped .bak.* files created          │
│                                                           │
│  🎉 All systems operational!                              │
└───────────────────────────────────────────────────────────┘
```

### Skill Invocation Example

```
> opencode
❯ @mem-search find "authentication middleware"
  🔍 Searching semantic index... 3 matches in 0.2s
  📁 src/middleware/auth.ts:12-45
  📁 src/middleware/rate-limit.ts:8-22
  📁 tests/auth.test.ts:101-150

❯ @caveman "refactor auth to use JWT"
  ✓ Refactored src/middleware/auth.ts (surgical diff, 3 lines)
  ✓ Updated tests/auth.test.ts (5 assertions added)
  ✓ All tests pass
  Tokens: 1,240 in / 890 out (vs ~8,500 baseline)

❯ @grill-me "Should I add Redis caching here?"
  🤔 Challenge assumptions:
  1. Is latency actually a problem? (measure first)
  2. Cache invalidation complexity > benefit at this scale?
  3. What's the failure mode if Redis is down?
  → Recommendation: Profile before caching. Use in-memory LRU if needed.
```

---

## 📱 Cross-Platform Install Matrix

```mermaid
flowchart LR
    subgraph Linux["🐧 Linux"]
        L1[bash/zsh]
        L2[apt/dnf/pacman]
        L3[npm]
        L4[✅ Native]
    end

    subgraph macOS["🍎 macOS"]
        M1[bash/zsh]
        M2[brew]
        M3[npm]
        M4[✅ Native]
    end

    subgraph Windows["🪟 Windows"]
        W1[PowerShell]
        W2[Git Bash]
        W3[winget/choco]
        W4[npm]
        W5[✅ Via platform.sh]
    end

    Linux -->|Same install.sh| macOS
    macOS -->|Same install.sh| Windows
```

---

## 🔗 Asset Placeholders

| Asset | Path | Description | Dimensions |
|-------|------|-------------|------------|
| Demo GIF | `assets/demo.gif` | Install → configure → code flow | 800×600 |
| Architecture | `assets/architecture.png` | Full system architecture diagram | 1200×800 |
| Token Savings | `assets/token-savings-chart.png` | Before/after token comparison | 1000×600 |
| Skill Cards | `assets/skill-pack-cards.png` | Visual skill pack comparison | 1200×800 |
| Terminal | `assets/terminal-showcase.png` | Annotated terminal screenshots | 1000×700 |
| OG Image | `assets/og-image.png` | Social preview (GitHub/Twitter) | 1200×630 |
| Twitter Card | `assets/twitter-card.png` | Twitter summary card | 1200×630 |
| Repo Banner | `assets/repo-banner.png` | GitHub repository banner | 1280×640 |

---

## 🎨 OG Image Concept (1200×630)

```
┌────────────────────────────────────────────────────────────┐
│                                                            │
│   ██████  ██    ██ ██████  ██    ██ ███████ ██████        │
│   ██   ██ ██    ██ ██   ██ ██    ██ ██      ██   ██       │
│   ██████  ██    ██ ██████  ██    ██ █████   ██████        │
│   ██      ██    ██ ██   ██ ██    ██ ██      ██   ██       │
│   ██       ██████  ██████   ██████  ███████ ██   ██       │
│                                                            │
│   ─────────────────────────────────────────────────────   │
│                                                            │
│   200k–500k free tokens/day  │  65%/75% token reduction  │
│   80 skills (22 custom)      │  4 CLIs • 3 platforms      │
│                                                            │
│   ─────────────────────────────────────────────────────   │
│                                                            │
│   [ One command. Zero touch. ]                            │
│                                                            │
│   github.com/stericjatt/Omni/omni-agent                   │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

---

## 📊 Token Savings Chart Concept

```
                    TOKEN USAGE COMPARISON
    ═══════════════════════════════════════════════════════════════

    BASELINE (no optimization)          OMNI-AGENT (full stack)
    ═══════════════════════════════      ═══════════════════════════

    Input:  ████████████████████ 15,000  Input:  █████ 5,250  (-65%)
    Output: ████████████████ 8,000       Output: ████ 2,000  (-75%)
    ─────────────────────────────       ──────────────────────
    Total:  █████████████████████████ 23k  Total:  ███████ 7,250 (-68%)

    Cost: ~$0.50/task                   Cost: ~$0.16/task
    Free: 0/day                         Free: 200k–500k/day

    ═══════════════════════════════════════════════════════════════

    Savings Vectors Contribution:
    ┌─────────────────────────────────┬──────────┬───────────┐
    │ Vector                          │ Input %  │ Output %  │
    ├─────────────────────────────────┼──────────┼───────────┤
    │ Caveman Compression             │    —     │    60%    │
    │ Mem-Search Recall               │   90%    │    —      │
    │ Bounded Reads                   │   70%    │    —      │
    │ Surgical Diffs                  │    —     │    80%    │
    │ Model Routing                   │    —     │    40%    │
    │ OmniRoute Free Tier             │  100%*   │  100%*    │
    └─────────────────────────────────┴──────────┴───────────┘
    * On free tier models
```

---

## 🃏 Skill Pack Cards Concept

```
┌─────────────────────────────────────────────────────────────┐
│                    CHOOSE YOUR PACK                         │
├─────────┬─────────┬─────────┬─────────┬─────────┬─────────┤
│  MINIMAL  │  BUILDER  │ CREATOR  │ TOP80 ★  │   ALL    │
│     ⚡    │    🏗️    │    🎨    │   🏆    │   📦    │
├─────────┼─────────┼─────────┼─────────┼─────────┼─────────┤
│   9 skills │  18 skills │  13 skills │  80 skills │  31 skills│
│   ~30s    │   ~60s    │   ~45s    │  ~2-3min  │  ~2min   │
├─────────┴─────────┴─────────┴─────────┴─────────┴─────────┤
│  Design + UX +           Full-stack +             Design +      22 custom   │
│  Core Psychology         Data + Planning           Marketing     MIT + 58    │
│                          Skills                    + Slides       upstream   │
├─────────────────────────────────────────────────────────────┤
│  New to AI agents      Building apps           Content       MAXIMUM     │
│  Fast iteration        Data dashboards         creators      CAPABILITY  │
│  Core workflows        API development         Marketers     Research    │
└─────────────────────────────────────────────────────────────┘
```

---

*Visual guide generated for omni-agent. All diagrams use Mermaid.js — render in GitHub, VS Code, or any Mermaid viewer.*