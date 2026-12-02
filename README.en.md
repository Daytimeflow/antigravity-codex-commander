<div align="center">

[简体中文](README.md) | **English**

# ⚔️ Antigravity Codex Commander

**Multi-Model Engineering Orchestration Skill for Google Antigravity (AGY) + Cross-Platform OpenAI Codex CLI Toolkit**

*Let Gemini lead architecture & frontend UI while local OpenAI Codex CLI workers—powered by your existing ChatGPT subscription, zero API keys—handle backend engineering, unit tests, and cross-model code review.*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux-brightgreen.svg)](#-quickstart)
[![Subscriptions](https://img.shields.io/badge/Auth-Dual%20Subscription%20%7C%20No%20API%20Key-blue.svg)](#-quickstart)
[![Zero Dependencies](https://img.shields.io/badge/Runtime-Python%203%20Stdlib%20%2F%20PowerShell-purple.svg)](#-repository-structure)
[![Cospan Ready](https://img.shields.io/badge/Cospan-Ready-2563eb.svg)](#optional-integration-dual-transport-with-cospan)
[![中文文档](https://img.shields.io/badge/Docs-简体中文-informational.svg)](README.md)

</div>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/social-preview.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/architecture-banner.light.png">
  <img src="assets/social-preview.png" alt="Antigravity Codex Commander multi-model orchestration architecture" width="100%">
</picture>

---

## 🎯 Who Is This For?

- **Developers with both Google Antigravity (AGY) and ChatGPT Plus/Pro subscriptions**: Pool both subscriptions together for parallel multi-model engineering with **zero API keys**.
- **Teams wanting a strict Frontend vs. Backend model split**: Use Gemini's design taste and architectural clarity for UI/CSS/Design Systems, while routing heavy backend code, SQL/ETL, tests, and adversarial code review to OpenAI Codex CLI.
- **Heavy agent users tired of context bloat & token burn**: Keep the main session lean with zero images/videos in commander context, a 3-stage review funnel, and structured ≤30-line plain-text handoffs.
- **Existing [Cospan](https://github.com/keli-wen/cospan) users**: Add a battle-tested multi-model routing policy brain, `--restricted` sandbox guardrails, and Desktop-safe `codex-gc` cleanup.
- **Anyone running `codex exec` in scripts or subagents (even without Antigravity)**: Get a battle-tested cross-platform CLI wrapper (`codex-sol`) with triple anti-nesting locks, dual wall+idle timeouts, parallel `git worktree` support, and a Desktop-safe cache garbage collector (`codex-gc`).

---

## 💡 Why Build This?

Running a single flagship model end-to-end hits four predictable bottlenecks:
1. **Context explosion**: Reading dozens of files, looping on stack traces, and loading screenshots/video frames rapidly degrades speed and burns tokens in your main session.
2. **Wasted flagship quota**: You already pay for both Antigravity/Gemini and ChatGPT Plus/Pro, yet one expensive main session ends up doing all the grunt work.
3. **Single-model blind spots**: Some models excel at backend execution but struggle with UI aesthetics or spiral on bugs; others are ultra-fast with top maintainability scores but weak on complex frontend polish.
4. **Raw `codex exec` pitfalls**: Inheriting Codex Desktop's global multi-agent config triggers **recursive subagent nesting**; naive pipes deadlock on Windows; short timeouts kill healthy long runs; and session logs + base64 image caches silently eat tens of gigabytes—risking accidental deletion of real Codex Desktop threads.

**`antigravity-codex-commander`** *(formerly `codex-sol-commander`)* packages lessons from real 1,000+ step multimodal and engineering projects into a zero-dependency toolkit for **macOS, Linux, and Windows**.

---

## 🏗️ Orchestration Architecture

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

---

## 📊 Model Tiering & Data-Driven Routing

Routing defaults are grounded in public multi-dimensional coding benchmarks ([modeldial.com](https://modeldial.com/leaderboard/coding) Coding Leaderboard v2, Nov 2026) and real-world production runs, enforcing a strict **Visual UI → Gemini Neon / Backend, Non-Visual Frontend Logic, Tests, Docs & Red-Team → Codex CLI in parallel** split.

> **Model-agnostic CLI**: Default model IDs reflect the current benchmark baseline, while `codex-sol` accepts any `--model` and `--effort` supported by your Codex CLI installation. *(In the Chinese skill manual, tiers also carry optional Xianxia nicknames for fun—plain engineering roles and model names work everywhere.)*

| Tier & Role | Model & Effort | Speed | Core Strengths | Guardrails / Do Not Use For | Best Suited For |
|---|---|---:|---|---|---|
| **L0 Chief Architect** | **Gemini 4 Neon (High)** *(Main Session)* | 57 tok/s | Maintainability **59.0** · Aesthetics **40.0** · Reasoning **90.0** | **No direct repo edits beyond `scratch/` or ≤10-line hotfixes**; zero media in main context | Architecture, shared contracts, parallel slice orchestration, `git diff` review, final sign-off |
| **L1 Frontend Visual Lead & Final Audit** | **`neon-executor`** *(inherit)* | 57 tok/s | Same **40.0** aesthetics & **59.0** maintainability in isolated context | Never bundle frontend API/state/tests, plain-text docs/CHANGELOGs, or routine backend here | **Visual frontend layer (Design Tokens, CSS, layout, core visual components)**; high-risk architecture & visual final audits |
| **L2 Backend & Non-Visual Worker / Red-Team** | **GPT-6.2 Sol** (`medium` / `high`) | 51 tok/s | Backend **64.3** · Strong execution · Built-in `image_gen` | **Weak aesthetics (25–27)—no UI/CSS ownership**; capped at `high` | `medium`: backend features/refactors, **non-visual frontend logic (API/state/mocks/tests)**, subscription image gen<br>`high`: hard bugs, **read-only red-team after tests for substantial code changes or code releases** |
| **L3 Visual Triage & Fast Recon** | **`hydrogen-executor`** *(flash)* | **91 tok/s** | Nearly 2× faster · **Aesthetics 36.0** · Strong code boundary reading | **Do not hijack backend/service fixes, test scripts, pure-text audits, or docs** (route to `Terra xhigh`) | Screenshot visual triage, ≤10-second probes of ≤2–3 files, 1–2 file UI styling tweaks |
| **L4 PR Reviewer, Utility & Test Builder** | **GPT-6.1 Terra** (`xhigh` / `max`) | **106 / 76 tok/s** | **`xhigh`: 64.0 maintainability (+12 over Sol) at half cost**; `max`: Backend **56.6** | **Weak aesthetics (21.0)—no UI/CSS design; routine pages use locked tokens/components only**; never use `max` for reviews | **`xhigh`**: routine PR/`git diff` reviews, pure-text audits, targeted backend/test fixes, README/CHANGELOG & helper scripts<br>**`max`**: complex backend/SQL/ETL, **missing test completion for substantial code changes or code releases** |
| **Optional Mechanical Batch** | **GPT-6 Luna** (`xhigh`) | **185 tok/s** | Ultra-fast & ultra-cheap | Zero-logic mechanical tasks only (use `xhigh`, not `max`) | Bulk renames, deterministic format conversions |

---

## GPT-First Pure-Text Offload

- **Deep recon:** When context is missing, send ≥5-file reading, log/history archaeology and root-cause audits to `Terra xhigh`, or `Sol high` for complex causes; return a structured handoff of ≤30 lines. `Hydrogen` handles screenshots, ≤10-second probes of ≤2–3 files, and quick CSS tweaks.
- **Visual foundation and bulk pages:** `neon-executor` establishes Design Tokens, theme CSS, the core layout shell and 1–2 flagship reference pages. Fan out remaining CRUD/form/table pages using only locked tokens/components, with no new CSS/palette, and all API clients, TS types, state/adapters, mocks, Vitest/Playwright tests and build scripts to `Sol medium` / `Terra max`, with one writer per file. `Hydrogen` checks screenshots; Neon polishes only visual defects.
- **Draft first:** Have `Sol high` draft architecture/red-team specs or `Terra xhigh` draft documentation/changelogs for design docs, PRDs, shared contracts, migration plans, review packages and README/CHANGELOG over 30 lines; Commander reviews and decides.
- **Always-on default:** When local `codex-sol` or restricted `cospan` is installed, the [always-on rule](rules/antigravity-subagent-dispatch.md) routes heavy pure-text engineering to the GPT subscription pool even in ordinary sessions.

---

## 🛡️ Six Production-Hardened Safeguards

1. **3-Stage Code Review Funnel (Saves 60%+ Core Quota)**
   - 1. Run task-appropriate deterministic checks → 2. `Terra xhigh` screens text/code and `Hydrogen` screens screenshots → 3. **Only substantial code changes or code releases**: `Terra max` completes missing tests and passes them before `Sol high` performs a read-only red-team review. Skip redundant test writing when coverage is complete; docs-only changes use `Terra xhigh` review only. Escalate high-risk architecture/security or multimodal final audits to Neon. Before final review, pass applicable checks on the integrated result and record the reviewed snapshot; if later integration or rework changes code before sign-off, rerun affected checks and perform an incremental review.
2. **Triple Anti-Nesting Lock (Zero Edits to `~/.codex/config.toml`)**
   - Automatically passes `--disable multi_agent --disable multi_agent_v2 -c agents.max_depth=0 -c agents.max_threads=1` and overrides `developer_instructions`, preventing `codex exec` from inheriting Codex Desktop subagent settings and spawning runaway recursive workers.
3. **Dual Monotonic Timeout Guard (Wall + Idle Hang Detection)**
   - Lets heavy tasks finish (`--timeout-sec 1800` default, `0` for unlimited) while killing truly wedged processes after `--idle-timeout-sec 600` of zero output (`exit 124`), using concurrent async stdin/stdout/stderr pumps to eliminate large-prompt pipe deadlocks on Windows and macOS.
4. **Atomic Handoff Publishing & Loop Breaker**
   - Rejects same-file (`OutputFile == PromptFile/Image`) and symlink output targets upfront, **never pre-deletes existing files before launch**, writes to a unique `.tmp` file, and atomically replaces the target only on `exit 0` (use distinct output paths per worker and attempt; accept only after checking both `exit 0` and the handoff `STATUS` / `VERDICT`, since `BLOCKED` can exit 0). Prompt templates enforce a 2-strike same-root-cause circuit breaker (`STATUS: BLOCKED`).
5. **Default `--ephemeral` + Desktop-Safe Garbage Collector (`codex-gc`)**
   - `codex-sol` runs `--ephemeral` by default so one-off runs don't bloat `~/.codex/sessions` with multi-MB base64 logs (opt in with `--persist` for resumes; `--worktree` auto-persists).
   - Both Python and Windows `codex-gc` honor `CODEX_HOME` (default `~/.codex`) and print the effective `Codex Home` in the report. They default to `DRY_RUN` (`--apply` / `-Apply` deletes), check ancestors before scanning and deletion, and reject symlinks and Windows reparse points/junctions. Session and image cleanup targets proven CLI-owned cache beyond the retention period, protecting Codex Desktop sessions, archives and images, project workspaces, `auth.json`, `config.toml`, and SQLite databases. Separately, opt-in `--include-scratch` / `-IncludeScratch` deletes expired `.md`, `.txt`, `.json`, `.log`, and `.tmp` files under `scratch/sol-tasks` based on path, extension, and the `--scratch-days` / `-ScratchDays` age threshold, without requiring CLI ownership.
6. **Lean Core + On-Demand Domain Plug-ins**
   - Core [SKILL.md](SKILL.md) stays 100% general software engineering; vertical addenda (e.g., video production, quant research, scraping) plug in on demand via `references/domain-*.md`.

---

## 🚀 Quickstart

### Prerequisites
1. **Google Antigravity (AGY)** installed and signed in (**Gemini 4 Neon High** recommended for the main session).
2. **OpenAI Codex CLI** installed (`npm i -g @openai/codex` or **Codex Desktop** app) and authenticated via `codex login` (ChatGPT subscription—no API key required).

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

`codex-sol.ps1` and `codex.cmd` require native `codex.exe`: the former checks Codex Desktop, PATH and `CODEX_CLI_BIN`; the latter checks PATH and Codex Desktop only. If npm provides only a command shim, set `CODEX_CLI_BIN` to the native binary and verify it directly; `codex.cmd` ignores this variable. Alternatively, from the repository root use the Python launchers `python3 scripts/codex-sol.py` and `python3 scripts/codex-gc.py`.

```powershell
# 1. Clone into Antigravity's global skills directory
git clone https://github.com/Daytimeflow/antigravity-codex-commander.git `
  "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander"

# 2. Install Windows wrappers to ~/.local/bin (ensure %USERPROFILE%\.local\bin is in PATH)
New-Item -ItemType Directory -Path "$env:USERPROFILE\.local\bin" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\scripts\win\*" `
  "$env:USERPROFILE\.local\bin\" -Force

# 3. (Optional) Install companion AGY subagent profiles and dispatch rules
New-Item -ItemType Directory -Path "$env:USERPROFILE\.gemini\config\agents","$env:USERPROFILE\.gemini\config\rules" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\agents\*.md" "$env:USERPROFILE\.gemini\config\agents\" -Force
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\rules\*.md" "$env:USERPROFILE\.gemini\config\rules\" -Force

# 4. Verify: choose the applicable Codex command
codex --version  # When native codex.exe is on PATH or in Codex Desktop
& $env:CODEX_CLI_BIN --version  # Verify the override directly when using it
codex-gc  # Dry-run preview
# Python fallback (first enter the cloned repository root)
python3 scripts/codex-sol.py --help
python3 scripts/codex-gc.py --help
```

> **AGY Command Allowlist Tip**: Add `codex-sol` to **Settings → Command Allowlist** (or click *Always allow* once) to dispatch parallel Codex workers with zero approval popups—without enabling full Turbo mode.
>
> **Upgrading from `codex-sol-commander`**: CLI binaries remain `codex-sol` and `codex-gc` with identical flags, so existing allowlists and scripts keep working seamlessly.

---

## Optional Integration: Dual-Transport with Cospan

**Policy Brain + Transport Bus**: this skill owns model routing and engineering guardrails; optional [Cospan](https://github.com/keli-wen/cospan) adds low-friction `send` / `wait` batching, `observe` / `continue`, the AGY live sidebar (`cospan_board`), and multi-harness extensibility (`dsh` / `claude` / `grok`). The built-in default remains `codex-sol` + `codex-gc` with no extra dependencies.

| Scenario | Route |
|---|---|
| Routine `Terra xhigh`, `Sol medium/high`, `Luna xhigh` | Optional `cospan` CLI; always pass `--restricted`, plus `--readonly` for review |
| `Terra max`, `--worktree`, multi-reference `--image` | `codex-sol`; Cospan maps `max` to `xhigh` and does not pass those worktree / image flags |
| Strict anti-nesting or wall + idle timeouts | `codex-sol`; also use it for high-risk or long runs and globally enabled Codex multi-agent |
| Default setup without Node.js ≥ 20 | `codex-sol` + `codex-gc`; Cospan is optional |
| Expired Codex CLI sessions | Preview with `codex-gc`, then apply with authorization; Cospan manages `~/.cospan/trajectories/` separately |

macOS / Linux setup (requires Node.js ≥ 20 and an authenticated Codex CLI):

```bash
node --version
git clone https://github.com/keli-wen/cospan.git ~/.cospan/repo
node ~/.cospan/repo/bin/cospan.mjs install --host agy
# Merge the setting without replacing other keys; create the file if absent.
node -e 'const fs = require("fs"), p = process.env.HOME + "/.cospan/config.json"; const c = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, "utf8")) : {}; if (!c || typeof c !== "object" || Array.isArray(c)) throw Error("config must be an object"); c.permissions = "restricted"; fs.writeFileSync(p, JSON.stringify(c, null, 2) + "\n");'
node ~/.cospan/repo/bin/cospan.mjs doctor --check
# Optional command link (inspect any existing destination first; do not overwrite it)
mkdir -p ~/.local/bin
ln -s ~/.cospan/repo/bin/cospan.mjs ~/.local/bin/cospan
```

The config example is `{"permissions": "restricted"}`; merge the key into existing JSON rather than overwriting it. Cospan defaults to `unrestricted`, and target-specific or other config layers may override the global value: always pass `--restricted` on dispatch and continuation, and include `Do not spawn subagents.` in the prompt. AGY installs CLI skills and the sidebar; reload AGY to see the sidebar, and invoke Cospan through the CLI rather than MCP tools on AGY. If you did not create the command link, replace `cospan` below with `node ~/.cospan/repo/bin/cospan.mjs`. Replace the angle-bracket placeholders with actual job IDs. For example:

```bash
cospan send --to codex --model terra --effort xhigh --restricted --readonly --prompt-file review.prompt.md  # <review-id>
cospan send --to codex --model sol --effort medium --restricted --prompt-file implementation.prompt.md  # <work-id>
cospan wait <review-id> <work-id>  # WaitAll
cospan observe <review-id>
cospan continue --id <work-id> --restricted --prompt-file rework.prompt.md --wait
cospan send --to codex --model terra --effort xhigh --restricted --prompt-file review-fixes.prompt.md  # fresh writable job
```

`continue` inherits the original job's readonly/writable mode: continue a writable job for writable rework, or a readonly review for read-only follow-up. To fix findings from a readonly review, start a fresh writable `--restricted` job, as in the final command above.

Check the `wait` / `--wait` exit code and structured `STATUS` / `VERDICT` before accepting a handoff; exit 0 alone is insufficient. Cospan persists Codex `send` sessions as `codex_exec`; `codex-gc` recognizes eligible expired CLI sessions and protects Desktop. Cospan does not provide `codex-sol`'s hard anti-nesting or dual timeouts.

---

## 🛠️ Standalone CLI Usage (Without Antigravity)

You can also use `codex-sol` and `codex-gc` directly from any terminal, CI script, or other coding agent as a safer cross-platform wrapper around `codex exec`:

```bash
# macOS / Linux
codex-sol --prompt-file task.prompt.md --work-dir /path/to/repo --output-file task.handoff.md --effort medium
codex-sol --prompt-file modA.prompt.md --work-dir /path/to/repo --output-file modA.handoff.md --effort medium --worktree
codex-sol --prompt-file review.prompt.md --work-dir /path/to/repo --output-file review.handoff.md --model gpt-6.1-terra --effort xhigh --sandbox read-only

# Preview Desktop-safe cache cleanup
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

---

## 📁 Repository Structure

```text
antigravity-codex-commander/
├── README.md                                  # Chinese documentation (primary)
├── README.en.md                               # English documentation
├── LICENSE                                    # MIT License
├── SKILL.md                                   # Antigravity commander skill manual
├── assets/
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

---

## 🤝 Scope & Contributions

- Designed for **Google Antigravity (AGY)** orchestrating **OpenAI Codex CLI** workers and native AGY subagents, coexisting cleanly with Codex Desktop.
- Execution boundaries remain strictly enforced by Codex CLI sandboxes (`workspace-write` / `read-only`) and explicit file-ownership contracts.
- PRs and Issues are welcome for new vertical domain addenda (`references/domain-*.md`), model routing updates, or cross-CLI adapters!

---

## 📄 License

Released under the [MIT License](LICENSE).
