<div align="center">

[简体中文](README.md) · **English**

# ⚔️ Antigravity Codex Commander

**Turn your existing Antigravity and ChatGPT subscriptions into an AI development team with clear roles, without buying extra API keys.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)
![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Linux%20%7C%20Windows-111?style=flat-square)
![Subscription](https://img.shields.io/badge/Codex-ChatGPT%20subscription-111?style=flat-square)

[The problem](#what-problem-does-it-solve) · [Install](#how-do-i-install-it) · [Roles](#how-are-roles-divided) · [Who it fits](#who-is-it-for--not-for) · [FAQ](#faq) · [About](#-about)

<img src="assets/hero-promo.png" alt="Antigravity Codex Commander: two subscriptions, one AI development team" width="100%">

</div>

## What problem does it solve?

On a large project, asking one model to do everything can get expensive and expose its weak spots. Some models are better at visual design and architecture; others are steadier at backend work, tests and code review. Instead of buying more API keys, bring your existing Antigravity and ChatGPT subscriptions together and let each do what it does best.

- **One place to ask**: Give Antigravity the task; the main session breaks it down, coordinates and reviews the result.
- **Split visual and code work**: Gemini handles the visual foundation and architecture; the Codex subscription pool takes backend, non-visual logic, tests and docs.
- **Get another model to review**: Checks and reviews follow the risk of the change; substantial code changes and code releases get a read-only red-team review after required tests pass.
- **Keep boundaries in the tools**: `codex-sol` supplies anti-nesting, timeouts and atomic handoffs; `codex-gc` previews cleanup and protects Desktop sessions.

<!-- Add real published article or video links here -->

## How do I install it?

**Before you start**: Install and sign in to Google Antigravity (Gemini 4 Neon High is recommended for the main session). Install OpenAI Codex CLI (`npm i -g @openai/codex` or Codex Desktop) and use `codex login` to sign in to an account with a ChatGPT subscription. This workflow uses your existing subscriptions and needs no extra API key. Python 3 is required by the macOS / Linux installer.

Copy the steps for your platform. Optional step 3 installs companion roles and the global dispatch rule.

### Option A: macOS / Linux (Recommended)

```bash
# 1. Clone into Antigravity's global skills directory
git clone https://github.com/Daytimeflow/antigravity-codex-commander.git \
  ~/.gemini/config/skills/antigravity-codex-commander

# 2. Install ~/.local/bin/codex-sol and ~/.local/bin/codex-gc (Python 3 stdlib, zero dependencies)
bash ~/.gemini/config/skills/antigravity-codex-commander/scripts/install-mac.sh

# 3. (Optional) Install companion AGY subagent profiles and dispatch rules
mkdir -p ~/.gemini/config/agents ~/.gemini/config/rules
cp ~/.gemini/config/skills/antigravity-codex-commander/agents/*.md ~/.gemini/config/agents/
cp ~/.gemini/config/skills/antigravity-codex-commander/rules/*.md ~/.gemini/config/rules/
```

### Option B: Windows (PowerShell 7)

> [!NOTE]
> `codex-sol.ps1` and `codex.cmd` require native `codex.exe`: `codex-sol.ps1` checks Codex Desktop, PATH, or `CODEX_CLI_BIN`, whereas `codex.cmd` checks PATH and Codex Desktop only (it ignores `CODEX_CLI_BIN`). If npm provides only a command shim, point `CODEX_CLI_BIN` to the native binary and verify it directly. Alternatively, run the Python launchers `python3 scripts/codex-sol.py` and `python3 scripts/codex-gc.py` from the cloned repository root.

```powershell
# 1. Clone into Antigravity's global skills directory
git clone https://github.com/Daytimeflow/antigravity-codex-commander.git `
  "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander"

# 2. Install Windows wrappers to ~/.local/bin (ensure %USERPROFILE%\.local\bin is on PATH)
New-Item -ItemType Directory -Path "$env:USERPROFILE\.local\bin" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\scripts\win\*" `
  "$env:USERPROFILE\.local\bin\" -Force

# 3. (Optional) Install companion AGY subagent profiles and dispatch rules
New-Item -ItemType Directory -Path "$env:USERPROFILE\.gemini\config\agents","$env:USERPROFILE\.gemini\config\rules" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\agents\*.md" "$env:USERPROFILE\.gemini\config\agents\" -Force
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\rules\*.md" "$env:USERPROFILE\.gemini\config\rules\" -Force

# 4. Verify using the command that matches your setup
codex --version  # When native codex.exe is on PATH or in Codex Desktop
& $env:CODEX_CLI_BIN --version  # Verify the override directly when using CODEX_CLI_BIN
codex-gc  # Safe dry-run preview
# Python fallback (first enter the cloned repository root)
python3 scripts/codex-sol.py --help
python3 scripts/codex-gc.py --help
```

### First use: trigger it and check the result

In Antigravity, enter `/antigravity-codex-commander`, then describe a task, for example:

```text
Build a feature with an API, admin pages and tests, then check screenshots and review the code.
```

Look for the main session to recognize, break down and dispatch the task; actual calls and output depend on the task and local configuration. Running `codex-gc` in a terminal should show `DRY_RUN` and the effective `Codex Home`: this is a preview and does not delete anything. If the command is missing, check installation and PATH. This preview does not prove a model task completed.

<details>
<summary><strong>Permissions and upgrades from the old name</strong></summary>

In AGY **Settings → General → Global Permissions → Allow**, add `codex-sol`, `codex-gc` and `cospan` as needed. Enter command names directly; the UI saves `command(...)` rules. This repository was renamed from `codex-sol-commander`; the `codex-sol` / `codex-gc` names and flags remain unchanged, so existing allowlists and scripts need no changes.

</details>

<details>
<summary><strong>Optional: Cospan live sidebar and pairing rules</strong></summary>

**Policy Brain (this skill) + Transport Bus (Cospan):** zero-dependency `codex-sol` + `codex-gc` work out of the box. When [Cospan](https://github.com/keli-wen/cospan) is installed, routine tasks default to `cospan` first from the active AGY workspace directory so the sidebar (`cospan_board`) shows live progress; otherwise, fall back to `codex-sol`. Cospan also supports batch `send` / `wait`, interactive `observe` / `continue`, and multi-harness routing (`dsh` / `claude` / `grok`).

| Scenario | Recommended Transport |
|---|---|
| Routine `Terra xhigh`, `Sol medium/high`, `Luna xhigh` | When installed, default to `cospan` CLI first from the active workspace directory for live AGY `Cospan` sidebar progress; otherwise fall back to zero-dependency `codex-sol`. Always pass `--restricted`, plus `--readonly` for reviews/recon |
| `Terra max`, `--worktree`, `--image` (including multi-reference) | Stay on `codex-sol` (Cospan maps `max` to `xhigh` and does not forward those worktree / image flags) |
| Writing outside the active workspace (`--add-dir` or writing outputs to `scratch/`) | Use `codex-sol` (`cospan --restricted` fixes `workspace-write` with no `--add-dir` / `--work-dir`); readable cross-directory recon/reviews still prefer `cospan --readonly --restricted`. Open the target repo as the AGY project to keep routine work on the sidebar; state the fallback reason when Cospan is installed |
| Strict anti-nesting or wall + idle timeouts | Stay on `codex-sol` (also use for high-risk/long runs or globally enabled Codex multi-agent) |
| Default setup without Node.js ≥ 20 | Use `codex-sol` + `codex-gc` — Cospan is completely optional |
| Cleaning expired Codex CLI sessions | Preview with `codex-gc`, then apply with authorization; Cospan manages `~/.cospan/trajectories/` separately |

### Setup & Quick Commands (macOS / Linux, requires Node.js ≥ 20 + authenticated Codex CLI)

```bash
node --version
git clone https://github.com/keli-wen/cospan.git ~/.cospan/repo
node ~/.cospan/repo/bin/cospan.mjs install --host agy

# Merge {"permissions": "restricted"} without overwriting other keys; creates file if missing
node -e 'const fs = require("fs"), p = process.env.HOME + "/.cospan/config.json"; const c = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, "utf8")) : {}; if (!c || typeof c !== "object" || Array.isArray(c)) throw Error("config must be an object"); c.permissions = "restricted"; fs.writeFileSync(p, JSON.stringify(c, null, 2) + "\n");'
node ~/.cospan/repo/bin/cospan.mjs doctor --check

# Optional command symlink (inspect any existing destination first; do not overwrite it)
mkdir -p ~/.local/bin
ln -s ~/.cospan/repo/bin/cospan.mjs ~/.local/bin/cospan
```

Common workflow (if you skipped the symlink, replace `cospan` with `node ~/.cospan/repo/bin/cospan.mjs`, and swap angle-bracket placeholders with real job IDs):

```bash
cospan send --to codex --model terra --effort xhigh --restricted --readonly --prompt-file review.prompt.md  # <review-id>
cospan send --to codex --model sol --effort medium --restricted --prompt-file implementation.prompt.md  # <work-id>
cospan wait <review-id> <work-id>  # WaitAll
cospan observe <review-id>
cospan continue --id <work-id> --restricted --prompt-file rework.prompt.md --wait
cospan send --to codex --model terra --effort xhigh --restricted --prompt-file review-fixes.prompt.md  # fresh writable job
```

**4 non-negotiable rules when pairing with Cospan:**

- **Always pass `--restricted` explicitly:** Cospan defaults to `unrestricted`, and target or other config layers can override global `~/.cospan/config.json` (config example: `{"permissions": "restricted"}`; merge into existing JSON instead of overwriting). Pass `--restricted` on every `send` and `continue`, add `--readonly` for reviews/recon, and include `Do not spawn subagents.` in your prompt.
- **Use CLI + sidebar on AGY, not MCP:** `install --host agy` installs CLI skills and the `cospan_board` live sidebar (reload AGY to view it). Invoke Cospan via CLI from AGY, not through Cospan MCP tools.
- **`continue` inherits readonly/writable mode:** Continue a writable job for writable rework, or a readonly review for read-only follow-up. To fix findings from a readonly review, dispatch a **fresh writable `--restricted` job** (as in the last line above).
- **Check both exit status and handoff fields:** Always verify both the `wait` / `--wait` exit code and structured `STATUS` / `VERDICT` before accepting work (exit `0` alone is not enough). Cospan persists Codex `send` sessions as `codex_exec`; `codex-gc` recognizes eligible expired CLI sessions and protects Desktop. Note that Cospan does not provide `codex-sol`'s hard anti-nesting lock or dual timeouts.

</details>

<details>
<summary><strong>Standalone CLI, flags and cache cleanup</strong></summary>

Even without Antigravity, `codex-sol` and `codex-gc` work standalone from any terminal, CI pipeline, or other coding agent as a hardened cross-platform wrapper around `codex exec`:

`codex-sol` accepts canonical model names or `sol` / `terra` / `luna` aliases; pass `--skip-git-check` / `-SkipGitCheck` for non-Git directories such as `scratch/`.

```bash
# macOS / Linux
codex-sol --prompt-file task.prompt.md --work-dir /path/to/repo --output-file task.handoff.md --effort medium
codex-sol --prompt-file modA.prompt.md --work-dir /path/to/repo --output-file modA.handoff.md --effort medium --worktree
codex-sol --prompt-file review.prompt.md --work-dir /path/to/repo --output-file review.handoff.md --model gpt-6.1-terra --effort xhigh --sandbox read-only

# Preview Desktop-safe cache cleanup (verify reported Codex Home first)
codex-gc --image-days 7 --session-days 7 --include-scratch   # Safe dry-run preview
codex-gc --apply --image-days 7 --session-days 7             # Apply cleanup
```

```powershell
# Windows (PowerShell 7)
codex-sol -PromptFile task.prompt.md -WorkDir C:\path\to\repo -OutputFile task.handoff.md -Effort medium
codex-sol -PromptFile modA.prompt.md -WorkDir C:\path\to\repo -OutputFile modA.handoff.md -Effort medium -Worktree
codex-sol -PromptFile review.prompt.md -WorkDir C:\path\to\repo -OutputFile review.handoff.md -Model gpt-6.1-terra -Effort xhigh -Sandbox read-only
codex-gc -ImageDays 7 -SessionDays 7 -IncludeScratch
codex-gc -Apply -ImageDays 7 -SessionDays 7
```

</details>

<details>
<summary><strong>Architecture, model routing and six safeguards</strong></summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/social-preview.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/architecture-banner.light.png">
  <img src="assets/social-preview.png" alt="Antigravity Codex Commander multi-model orchestration architecture" width="100%">
</picture>

<p align="center"><sub>Vector diagram sources: <a href="assets/architecture-banner.svg">Dark SVG</a> · <a href="assets/architecture-banner.light.svg">Light SVG</a></sub></p>

### Full Mermaid orchestration flowchart

```mermaid
flowchart TD
    U["User Goal / Feature Spec"] --> C["L0 Chief Architect · Gemini 4 Neon High\nMain session never writes app code directly\nArchitecture / Contracts / git diff Gate / Zero Media"]

    C -->|"Frontend Visual Layer / CSS / Design System\nHigh-Risk Architecture & Visual Final Audit"| N["L1 Frontend Visual Lead & Final Audit\nneon-executor · Aesthetics 40.0"]
    C -->|"Screenshot Visual Triage / 10s Recon\nTiny CSS Tweaks (AGY Pool ≤2–3)"| H["L3 Visual Triage & Fast Recon\nhydrogen-executor · 91 tok/s · Aesthetics 36.0"]

    C -->|"codex-sol (ChatGPT Sub Pool · Backend / Logic / Tests / Docs)\nParallelize sufficient independent work / one writer per file"| W{"Codex CLI Worker Fleet\nTriple Anti-Nesting + Default Ephemeral + Dual Timeout + Worktrees"}

    W -->|"Routine PR/diff Review · Text Audits\nTargeted Fixes · README/CHANGELOG"| TX["L4 Routine Reviewer & Utility\nGPT-6.1 Terra (xhigh) · Maintainability 64.0"]
    W -->|"Complex Backend / SQL / ETL\nMissing Tests for Substantial Code Changes or Code Releases"| TM["L4 Backend & Test Builder\nGPT-6.1 Terra (max) · Backend 56.6"]
    W -->|"Backend Dev · Non-Visual Frontend Logic\n(API/State/Mocks/Tests) · Image Gen"| SM["L2 Backend & Non-Visual Worker\nGPT-6.2 Sol (medium) · Backend 63.0"]
    W -->|"Hard Debugging\nSubstantial Code Changes or Code Releases: Review After Tests"| SH["L2 Hard Debugging & Red-Team\nGPT-6.2 Sol (high) · Backend 64.3 · Reasoning 90"]

    TX & TM & SM & SH -->|"Plain-text handoff (-o) + git diff"| C
    H & N -->|"Concise plain-text handoff"| C
```


### 📊 Model Tiering & Data-Driven Routing

Default routing is grounded in public multi-dimensional coding benchmarks ([modeldial.com](https://modeldial.com/leaderboard/coding) Coding Leaderboard v2, Nov 2026) and real-world production runs, enforcing a clean split: **Main session orchestrates only · Visual UI goes to Gemini Neon · Backend, non-visual frontend logic, tests, docs, and red-team reviews fan out across Codex CLI in parallel**.

> **Model-agnostic CLI:** Defaults reflect the current benchmark baseline, while `codex-sol` accepts any `--model` and `--effort` supported by your Codex CLI install. *(The Chinese manual also includes optional Xianxia nicknames for fun—plain engineering roles and model names work everywhere.)*

| Tier & Role | Model & Effort | Speed | Core Strengths | Guardrails / Do Not Use For | Best Suited For |
|---|---|---:|---|---|---|
| **L0 Chief Architect** | **Gemini 4 Neon (High)** *(Main Session)* | 57 tok/s | Maintainability **59.0** · Aesthetics **40.0** · Reasoning **90.0** | **No direct repo edits beyond `scratch/` or ≤10-line hotfixes**; zero media in main context | Architecture, shared contracts, parallel slice orchestration, `git diff` review, final sign-off |
| **L1 Frontend Visual Lead & Final Audit** | **`neon-executor`** *(inherit)* | 57 tok/s | Same **40.0** aesthetics & **59.0** maintainability in isolated context | Never bundle frontend API/state/tests, plain-text docs/CHANGELOGs, or routine backend here | **Visual frontend layer (Design Tokens, CSS, layout, core visual components)**; high-risk architecture & visual final audits |
| **L2 Backend & Non-Visual Worker / Red-Team** | **GPT-6.2 Sol** (`medium` / `high`) | 51 tok/s | Backend **64.3** · Strong execution · Built-in `image_gen` | **Weak aesthetics (25–27)—no UI/CSS ownership**; capped at `high` | `medium`: backend features/refactors, **non-visual frontend logic (API/state/mocks/tests)**, subscription image gen<br>`high`: hard bugs, **read-only red-team after tests for substantial code changes or code releases** |
| **L3 Visual Triage & Fast Recon** | **`hydrogen-executor`** *(flash)* | **91 tok/s** | Nearly 2× faster · **Aesthetics 36.0** · Strong code boundary reading | **Do not hijack backend/service fixes, test scripts, pure-text audits, or docs** (route to `Terra xhigh`) | Screenshot visual triage, ≤10-second probes of ≤2–3 files, 1–2 file UI styling tweaks |
| **L4 PR Reviewer, Utility & Test Builder** | **GPT-6.1 Terra** (`xhigh` / `max`) | **106 / 76 tok/s** | **`xhigh`: 64.0 maintainability (+12 over Sol) at half cost**; `max`: Backend **56.6** | **Weak aesthetics (21.0)—no UI/CSS design; routine pages use locked tokens/components only**; never use `max` for reviews | **`xhigh`**: routine PR/`git diff` reviews, pure-text audits, targeted backend/test fixes, README/CHANGELOG & helper scripts<br>**`max`**: complex backend/SQL/ETL, **missing test completion for substantial code changes or code releases** |
| **Optional Mechanical Batch** | **GPT-6 Luna** (`xhigh`) | **185 tok/s** | Ultra-fast & ultra-cheap | Zero-logic mechanical tasks only (use `xhigh`, not `max`) | Bulk renames, deterministic format conversions |

### ⚡ GPT-First Pure-Text Offload

- **Deep recon:** Send ≥5-file reading, log/history archaeology, and root-cause audits to `Terra xhigh` (or `Sol high` for complex causes), returning a structured handoff of ≤30 lines. Keep `Hydrogen` on screenshots, ≤10-second probes of ≤2–3 files, and quick CSS tweaks.
- **Visual foundation & bulk pages:** `neon-executor` establishes Design Tokens, theme CSS, the core layout shell, and 1–2 flagship reference pages. Remaining CRUD/form/table pages reuse locked tokens/components only (no new CSS or palette) and fan out—along with API clients, TS types, state/adapters, mocks, Vitest/Playwright tests, and build scripts—to `Sol medium` / `Terra max` with one writer per file. `Hydrogen` checks screenshots; Neon polishes only real visual defects.
- **Draft first:** Have `Sol high` draft architecture/red-team specs or `Terra xhigh` draft documentation/changelogs for design docs, PRDs, shared contracts, migration plans, review packages, and README/CHANGELOG files over 30 lines; the Commander reviews and decides.
- **Always-on default:** Once local `codex-sol` or restricted `cospan` is installed, the [always-on dispatch rule](rules/antigravity-subagent-dispatch.md) routes heavy pure-text engineering to your GPT subscription pool even in ordinary sessions.

### 🛡️ Six Production-Hardened Safeguards

1. **3-Stage Code Review Funnel (Saves 60%+ Core Quota)**
   - Stage 1: task-appropriate deterministic checks → Stage 2: `Terra xhigh` screens text/code while `Hydrogen` screens screenshots → Stage 3 (**substantial code changes or code releases only**): `Terra max` completes missing tests and passes them before `Sol high` runs a snapshot-bound read-only red-team review. Skip redundant test writing when coverage is already sufficient; docs-only changes use `Terra xhigh` only. Escalate high-risk architecture/security or multimodal final audits to Neon.
   - Pass applicable checks on the integrated result and record the reviewed snapshot before final review; if later integration or rework modifies code before sign-off, rerun affected checks and perform an incremental re-review.
2. **Triple Anti-Nesting Lock (Zero Edits to `~/.codex/config.toml`)**
   - Automatically passes `--disable multi_agent --disable multi_agent_v2 -c agents.max_depth=0 -c agents.max_threads=1` and overrides `developer_instructions`, stopping `codex exec` from inheriting Codex Desktop subagent settings and triggering runaway recursive workers.
3. **Dual Monotonic Timeout Guard (Wall + Idle Hang Detection)**
   - Lets heavy builds run (`--timeout-sec 1800` default, `0` for unlimited) while killing genuinely wedged processes after `--idle-timeout-sec 600` of zero output (`exit 124`), backed by concurrent async stdin/stdout/stderr pumps that eliminate large-prompt pipe deadlocks on Windows and macOS.
4. **Atomic Handoff Publishing & Loop Breaker**
   - Rejects same-file (`OutputFile == PromptFile/Image`) and symlink output targets upfront, **never pre-deletes existing files before launch**, writes to a unique `.tmp` file, and atomically replaces the target only on `exit 0` (use distinct output paths per worker and attempt; accept only after checking both `exit 0` and handoff `STATUS` / `VERDICT`, since `BLOCKED` can exit `0`). Prompt templates enforce a 2-strike same-root-cause circuit breaker (`STATUS: BLOCKED`) and replace workers stuck for two rounds.
5. **Default `--ephemeral` + Desktop-Safe Garbage Collector (`codex-gc`)**
   - `codex-sol` runs `--ephemeral` by default so one-off tasks don't bloat `~/.codex/sessions` with multi-MB base64 logs (opt in with `--persist` for `resume`; `--worktree` auto-persists).
   - Both Python and Windows `codex-gc` honor `CODEX_HOME` (default `~/.codex`) and report the effective `Codex Home`. They default to `DRY_RUN` (`--apply` / `-Apply` actually deletes), validate every ancestor directory before scanning and deletion, and reject symlinks as well as Windows reparse points/junctions.
   - Session and image cleanup deletes only **proven CLI-owned** cache past the retention period, protecting Codex Desktop sessions, archives and images, project workspaces, `auth.json`, `config.toml`, and SQLite databases. Separately, opt-in `--include-scratch` / `-IncludeScratch` removes expired `.md`, `.txt`, `.json`, `.log`, and `.tmp` files under `scratch/sol-tasks` by path, extension, and the `--scratch-days` / `-ScratchDays` age threshold without requiring CLI ownership proof.
6. **Lean Core + On-Demand Domain Plug-ins**
   - Core [SKILL.md](SKILL.md) stays 100% general software engineering; vertical addenda (e.g., video production, quant research, scraping) plug in on demand via `references/domain-*.md`.

</details>

<details>
<summary><strong>Repository structure, scope and contributions</strong></summary>

Start here: [SKILL.md](SKILL.md) · [Prompt templates](references/prompt-templates.md) · [Installer](scripts/install-mac.sh) · [Windows scripts](scripts/win/) · [Dispatch rule](rules/antigravity-subagent-dispatch.md) · [MIT License](LICENSE).

### Repository Structure

```text
antigravity-codex-commander/
├── README.md                                  # Chinese documentation (primary)
├── README.en.md                               # English documentation
├── LICENSE                                    # MIT License
├── SKILL.md                                   # Antigravity commander skill manual
├── assets/
│   ├── hero-promo-zh.png
│   ├── hero-promo.png
│   ├── architecture-banner.svg
│   ├── architecture-banner.light.svg
│   ├── social-preview.png
│   └── architecture-banner.light.png
├── references/
│   └── prompt-templates.md                    # 5 standard work-order templates (dev / review / image / rework / audit)
├── agents/                                    # Companion AGY subagent profiles
│   ├── hydrogen-executor.md                   # Fast recon & visual triage (Gemini 4 Hydrogen High)
│   └── neon-executor.md                       # Frontend lead & final audit (Gemini 4 Neon High)
├── rules/
│   └── antigravity-subagent-dispatch.md       # AGY subagent concurrency rules
└── scripts/
    ├── codex-sol.py                           # Cross-platform Python 3 Codex worker launcher (zero deps)
    ├── codex-gc.py                            # Cross-platform Desktop-safe cache garbage collector
    ├── install-mac.sh                         # macOS / Linux one-click installer
    └── win/                                   # Windows PowerShell 7 native wrappers & GC
        ├── codex.cmd
        ├── codex-sol.cmd
        ├── codex-sol.ps1
        ├── codex-gc.cmd
        └── codex-gc.ps1
```

### 🤝 Scope & Contributions

- Designed for **Google Antigravity (AGY)** orchestrating **OpenAI Codex CLI** workers and native AGY subagents, coexisting cleanly with Codex Desktop.
- Execution boundaries remain strictly enforced by Codex CLI sandboxes (`workspace-write` / `read-only`) and explicit file-ownership contracts.
- PRs and Issues are welcome for new vertical domain addenda (`references/domain-*.md`), model routing updates, or cross-CLI adapters.

</details>

## How are roles divided?

| Role / optional nickname | Model or executor | What it does |
| --- | --- | --- |
| L0 Chief architect · Taiwei Master | Gemini 4 Neon High | Architecture, coordination, diff review and sign-off |
| L1 Visual lead / final reviewer · Taiwei Avatar | `neon-executor` | Design system, frontend visuals and high-risk final review |
| L2 Backend / red team · Lieyang Swordmaster | GPT-6.2 Sol `medium` / `high` | Backend and non-visual logic; hard debugging and read-only red team |
| L3 Visual triage · Qingfeng Envoy | `hydrogen-executor` | Screenshot triage, quick recon and small styling tweaks |
| L4 Review / tests · Houtu Architect | GPT-6.1 Terra `xhigh` / `max` | Routine reviews, docs and targeted fixes; complex backend and missing tests |
| Optional mechanical batch · Weiyue Assistant | GPT-6 Luna `xhigh` | Mechanical tasks without logic, such as bulk renames |

See the architecture section above for limits, the default benchmark baseline and dispatch rules. Available models and effort levels depend on your Codex CLI installation.

## Who is it for / not for?

**A good fit**: Developers with Antigravity and ChatGPT subscriptions who want to split visual frontend, backend, testing, review and quota usage.

**Not a good fit**: People without a usable Codex CLI or ChatGPT subscription who do not intend to set them up, or anyone who only wants to ask a couple of questions in a single chat. `codex-sol` / `codex-gc` can also run without Antigravity; see the standalone toolbox above.

## FAQ

- **Will workers recursively spawn workers?** `codex-sol` injects multi-agent disabling flags and depth limits. Cospan lacks the same hard lock, so explicitly prohibit subagents in the prompt.
- **What if a task hangs?** `codex-sol` defaults to a 1,800-second wall timeout and a 600-second idle timeout; idle timeout returns `exit 124`. Adjust them for the task. Cospan does not provide these dual timeouts.
- **Is Cospan required?** No. It offers a live sidebar; use `codex-sol` for `Terra max`, worktrees, images, writes outside the workspace, or hard anti-nesting and dual timeouts. Pass `--restricted` on every Cospan dispatch and `--readonly` for read-only work.
- **Will cleanup delete Desktop sessions?** Session and image cleanup targets only expired items proven to belong to CLI. It defaults to `DRY_RUN`; check `Codex Home` before authorizing deletion. Optional scratch cleanup uses path, extension and age instead.
- **Where can I report a problem?** Open an [Issue](https://github.com/Daytimeflow/antigravity-codex-commander/issues) with your environment, command and error.

## 🌟 About

I'm Daytimeflow. I share the tools I put together while working with AI development. If this one helps you get more out of the subscriptions you already have, a ⭐ is always welcome.

[More open-source tools → Daytimeflow](https://github.com/Daytimeflow)

<!-- Add real published social or article links here -->
