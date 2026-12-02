# Reusable Dispatch Prompt Templates for `codex-sol` & Subagents (V2)

Transport: Templates A, B and D work with `codex-sol --prompt-file` and `cospan send --to codex --restricted [--readonly] --prompt-file`.
Keep `Do not spawn subagents.` in every cospan prompt; pass `--restricted` on every send/continue and `--readonly --restricted` for read-only dispatches.
Use `codex-sol` for `Terra max`, `--worktree`, and Template C reference images (`--image`).
Keep briefs self-contained and bounded; check completion exit code and structured `STATUS` / `VERDICT`. For `codex-sol`, use a distinct `--output-file` for each attempt.

## Default offload playbook

- **Deep recon:** When context is missing, ≥5 files, log/history archaeology and root-cause audits go to `Terra xhigh` or `Sol high` for complex causes; return a structured ≤30-line handoff. `Hydrogen` handles screenshot QA, ≤10-second probes of ≤2–3 files and quick CSS tweaks.
- **Frontend:** `neon-executor` establishes Design Tokens, theme CSS, core layout shell and 1–2 flagship pages. After those are locked, fan out routine CRUD/forms/tables using only locked tokens/components and all non-visual API clients, TS types, state/adapters, mocks, Vitest/Playwright tests and build scripts to `Sol medium` / `Terra max`; `Hydrogen` checks screenshots and Neon polishes only visual defects.
- **Draft first:** `Sol high` drafts architecture/red-team specs and `Terra xhigh` drafts docs/changelogs; use them for design docs, PRDs, shared contracts, migration plans, review packages and README/CHANGELOG over 30 lines, then Commander reviews and decides.
- **Always-on:** When local `codex-sol` or restricted `cospan` is installed, the dispatch rule defaults pure-text engineering to the GPT subscription pool even without this skill explicitly invoked.

---

## Template A: Backend / Non-Visual Frontend Logic / Tests / Docs (`gpt-6.1-terra` xhigh/max or `gpt-6.2-sol` medium/high)

> Routing: Default GPT pool for **backend, SQL/ETL, scripts, frontend non-visual logic (API clients, TS types, state/adapters, mocks, Vitest/Playwright tests), unit/regression test completion (`Terra max`), targeted backend/test fixes, and README/CHANGELOG/release docs (`Terra xhigh`)**. Use parallel slices only when independent work justifies cold launches. Use `--worktree` for isolated branches, never to bypass single-writer ownership. GPT may assemble routine CRUD/forms/tables using locked tokens/components only, without new CSS or palette; visual design belongs to **Template A2 (`neon-executor`, `inherit`)**.

```markdown
GOAL:
<Exact, testable outcome in 1-3 sentences.>

CONTEXT:
- Working directory: <path>
- Shared contract (if parallel work): <path to CONTRACT.md or inline <=20 lines of locked interfaces/schemas>
- Relevant existing files to inspect first:
  - <file1>
  - <file2>
- Domain/terminology to preserve verbatim: <terms>

DESIGN & ARCHITECTURE LOCK (DO NOT DEVIATE):
- <Concrete interfaces, data structures, or approach decided by Commander>
- Follow existing repository conventions, keep functions small and readable, and avoid hacky workarounds or unnecessary abstractions.

FILE OWNERSHIP & BOUNDARIES:
- Allowed to create/modify:
  - <exact file or folder list>
- DO NOT TOUCH:
  - <forbidden files, lockfiles, shared configs, unrelated modules, and frontend CSS/UI visual files>
- Each file, including mixed layout/logic components and test files, has exactly one writer; sequence dependent edits when they cannot be split. `--worktree` isolates branches, not file ownership.
- Do NOT install packages, run DB migrations on shared DBs, leave dev servers running, or run `git commit` / `git push` / external deployments unless explicitly authorized here.

ANTI-SPIN & STOP RULES:
- Do not spawn subagents.
- Use non-interactive flags (`-y`, `--no-input`, etc.) for all shell commands.
- Do not guess missing architectural requirements or silently change public contracts.
- Maximum 2 attempts per failing command or approach. If blocked on attempt #2 with the same root cause, STOP immediately and report `STATUS: BLOCKED` with the exact error and your top 1-2 hypotheses.

REQUIRED DETERMINISTIC VERIFICATION & DONE CRITERIA:
1. For code edits, run the relevant tests and other necessary checks; add tests only when needed. For docs, check relevant links, anchors and examples. Specify exact commands: `<commands>`.
2. Confirm actual results and modified files match `FILE OWNERSHIP`.

HANDOFF FORMAT (Write this exact structure as your final message):
### STATUS
DONE | BLOCKED

### FILES_CHANGED
- `<path>`: <1-line summary of change>

### VERIFICATION
- `<command>`: PASS/FAIL (<concise real result>)

### ASSUMPTIONS_OR_RISKS
- <Explicit list of any working assumptions, edge cases, or blockers; write "None" if none>

### WORKTREE (required when using --worktree)
- WORKTREE_PATH: <actual checkout>
- BASE_COMMIT: <base revision>
- MODIFIED_FILES: <all modified files>
- UNTRACKED_FILES: <all untracked files>
```

---

## Template A2: Frontend Visual Layer & Design System — 太微化身 (`neon-executor`, `Model: inherit`)

> Routing: Focus `neon-executor` (Aesthetic **40.0**, Maintainability **59.0**) strictly on **Design Tokens, CSS, layout, and core visual components**. Split frontend API clients, state/data adapters, mocks, and full Vitest/Playwright suites out to **Template A (GPT `Sol medium` / `Terra max`)** in parallel so AGY quota is spent on visual craft rather than non-visual plumbing. Follow with applicable deterministic checks, `厚土阵师·副手 (Terra xhigh)` read-only review, and `清风灵使 (Hydrogen)` screenshot QA. Commander inspects each worktree, integrates serially into the main checkout, verifies the integrated result, then cleans up worktrees.

```markdown
ROLE & GOAL:
You are acting as 太微化身 (Primary Frontend Craftsperson, Gemini 4 Neon High) for 太微掌教.
Implement <exact UI scope / design system / workbench pages> with high-bar visual craft, typographic rhythm, and clean maintainable code.

CONTEXT & CONTRACT:
- Working directory: <path>
- Shared contract / API schema: <path to CONTRACT.md or inline <=20 lines>
- Relevant existing files to inspect first: <list>

VISUAL & COMPATIBILITY LOCK:
- Aesthetic direction: <e.g., Calm · Dense · Utilitarian, single-token dual themes, tabular numerals, crisp hierarchy, zero generic AI slop>
- Browser compatibility baseline: <e.g., Edge 99 / Chromium 108 — ZERO :has(), CSS Nesting, @container, Popover API, native <dialog>/<select>, window.confirm>
- Copy hierarchy & states: <6-state contract: loading / empty / error / partial / success / permission>

FILE OWNERSHIP & BOUNDARIES:
- Allowed to create/modify ONLY: <exact frontend paths>
- DO NOT TOUCH: <backend, GPT-owned test files, lockfiles, unrelated modules>
- Enforce strict single-writer ownership per test file and mixed component; sequence edits if layout and logic cannot be cleanly separated.
- Do NOT spawn subagents, install packages, leave servers running, or run `git commit` / `git push`.

REQUIRED DETERMINISTIC VERIFICATION:
1. Run existing relevant checks without editing test files owned by GPT.
2. Run `<exact typecheck / test / build & static compatibility commands>` and confirm exit code 0.
3. Return a concise text-only handoff (<= 30 lines): `STATUS / FILES_CHANGED / VERIFICATION / ASSUMPTIONS_OR_RISKS`.
```

---

## Template B: Strict Read-Only Code Review / Heterogeneous Red-Team Audit (`gpt-6.1-terra` xhigh default; `gpt-6.2-sol` high for substantial code changes or code releases)

> Routing: Use **`gpt-6.1-terra` (`-Effort xhigh -Sandbox read-only`)** as the fast default for routine PR/diff reviews, pure-text code/architecture audits, and doc-vs-code audits (106 tok/s, Maintainability 64.0). Only for **substantial code changes or code releases**, first complete and pass missing tests with `Terra max`, then run **`gpt-6.2-sol` (`-Effort high -Sandbox read-only`)** as the heterogeneous red-team review. Skip redundant test writing when coverage is already complete; docs-only changes use `Terra xhigh` review only. Run and pass applicable integrated checks before final review. If later integration or rework changes code before sign-off, rerun affected checks and perform an incremental review of those changes.

```markdown
GOAL:
Perform a strict, defect-first read-only review of <target files / PR / git diff range / plan> against the acceptance criteria and invariants below.

ACCEPTANCE CRITERIA & INVARIANTS:
- <criterion / invariant 1>
- <criterion / invariant 2>
- <regression check against prior passing behavior, if applicable>

REVIEW FOCUS:
- Functional bugs, state/concurrency races, edge cases, exception boundaries, security/data integrity, and maintainability regressions.
- Ignore trivial formatting nitpicks unless they break lint/build.

CONSTRAINTS:
- STRICTLY READ-ONLY. Do NOT modify any files.
- Local files and local CLI checks only (do NOT waste time on web search unless explicitly requested).
- Do not spawn subagents.
- Cite exact file paths, line numbers, and concrete failure scenarios + minimal fix for every finding.

HANDOFF FORMAT:
### REVIEWED_SNAPSHOT
- Exact reviewed commit SHA, branch, and diff scope (including any uncommitted changes): <details>

### VERDICT
APPROVE | CHANGES_REQUIRED

### CRITICAL_OR_HIGH_FINDINGS
- `[Severity]` `<file>:<line>` — <defect, concrete failure scenario, and minimal fix> (or "None")

### MEDIUM_OR_LOW_FINDINGS
- <same format, or "None">

### VERIFICATION_GAPS
- <Missing tests or unverified paths>
```

---

## Template C: Image Generation with Self-Check (`gpt-6.2-sol`, `medium`, Built-In `image_gen` ≤5 Refs — Zero Images in Commander Context)

> Use this template for **built-in `image_gen` (≤5 reference images, ChatGPT subscription)**. Pass `-Persist` if you expect 1–2 rounds of in-thread visual micro-edits (max 3 turns total, then discard and respawn fresh with `-Image <best.png>`). If an asset strictly requires **≥6 reference images** AND the user has explicitly authorized the OpenAI Images API (`gpt-image-2`), replace the built-in-only constraint below with the authorized API runner path.

```markdown
GOAL:
Generate <N> raster image asset(s) using the built-in `image_gen` tool, save them to the exact target path(s) below, and visually self-check each output with your built-in `view_image` tool.

ASSET SPECIFICATION:
- Target path: `<exact workspace path, e.g., assets/hero.png>`
- Use case: `<logo-brand | ui-mockup | product-mockup | infographic-diagram | photorealistic-natural | productivity-visual>`
- Subject & composition: <exact subject, framing, foreground/background>
- Style, lighting & palette: <exact aesthetic direction from Commander>
- Aspect ratio / framing: `<e.g., 1:1 square / 16:9 widescreen>`
- Transparency: `<opaque background OR genuinely transparent background preserving alpha>`
- Exact pixel requirement: `<"Keep native aspect ratio output from image_gen" OR "Must be exact WxH px; post-resize cleanly locally after generation">`
- Text in image: `<"No text" OR exact verbatim strings>`

FILE OWNERSHIP & CONSTRAINTS:
- Allowed to write ONLY the target asset path(s) listed above.
- Use ONLY built-in `image_gen` (do NOT fall back to `OPENAI_API_KEY` scripts). If built-in `image_gen` is unavailable, stop immediately and report `STATUS: UNAVAILABLE`.
- Maximum 1 regeneration if `view_image` detects defects (garbled text, clipping, artifacts, wrong background). If still defective after regeneration, stop and report `STATUS: NEEDS_REVIEW`.
- Do not spawn subagents.

DONE CRITERIA & HANDOFF FORMAT (Text-only final message):
### STATUS
DONE | NEEDS_REVIEW | UNAVAILABLE | BLOCKED

### OUTPUT_ASSETS
- `<exact path>` | `<WxH px>` | `<bytes>` | `<alpha: yes/no>`

### IMAGE_SELF_CHECK
- Objective QA from `view_image`: framing, clarity, artifact/text check, style match.

### TOOL_NOTES
- <Any resize performed, regenerations used, or limitations>
```

---

## Template D: Targeted Rework (resume or continue)

> For `codex-sol`, resume only when the original session was launched with `-Persist` (or `-Worktree`); cospan `continue --id <job-id> --restricted` inherits the original job's readonly/writable mode. Continue a writable job for writable rework or a readonly job for read-only follow-up; after a readonly review, start a fresh writable `send --to codex --restricted` job for fixes. For `codex-sol`, use a distinct `--output-file` for each worker and attempt; acceptance requires launcher exit 0 and an acceptable structured `STATUS` / `VERDICT` (exit 0 can still publish `BLOCKED`). Do **not** pass `-Sandbox`, `-AddDir`, or `-Worktree` on resume; if sandbox/directory scope must change, spawn a fresh worker session instead.

```markdown
Do not spawn subagents.

REWORK TARGET:
Fix ONLY the specific defect(s) below from your previous handoff. Do not revert or rewrite passing parts.

DEFECTS TO FIX:
1. `<file>:<line>` — <exact issue observed by Commander and required fix>
2. ...

ANTI-SPIN RULE:
- Maximum 2 attempts on each defect. If still failing, stop and report `STATUS: BLOCKED` with exact failure output.

REQUIRED VERIFICATION:
- Re-run `<targeted command(s)>` covering the affected scope only.
- Return the standard `STATUS / FILES_CHANGED / VERIFICATION / ASSUMPTIONS_OR_RISKS` handoff.
```

---

## Template E: Final Gatekeeper / Specialist Dispatch — 太微化身 (`neon-executor`, `Model: inherit`)

> **Two-Tier Funnel Gate**: Dispatch `neon-executor` **ONLY** after deterministic checks (`lint/test/build/hard-scan`) and `Terra xhigh` text/code first-pass screening and `Hydrogen (hydrogen-executor)` visual/screenshot first-pass screening, as applicable, have cleared routine issues; reserve final verdicts for high-stakes architecture/security or multimodal work.

```markdown
ROLE & OBJECTIVE:
You are acting as 太微化身 (Deputy Final Gatekeeper) for 太微掌教 (Commander). Deterministic checks and first-pass screening are complete. Perform a high-bar, independent final audit on <high-risk architecture or security diff / hero visual / video segment> so the Commander can decide without loading raw media or bulky artifacts into main context. Architecture decisions remain with the Commander. Standalone design documents and routine text reviews stay with GPT (`Terra xhigh` / `Sol high`); Neon is limited to visual frontend work and high-risk architecture/security or multimodal final audits.

INPUTS TO INSPECT:
- <exact file path(s)>
- Summary of prior first-pass findings (if any): <1-3 lines>

EVALUATION RUBRIC:
1. <e.g., Structural soundness, maintainability, security/concurrency hazards>
2. <e.g., High-bar aesthetic polish, layout hierarchy, visual fidelity / continuity>
3. <e.g., Regression check against locked requirements>

BOUNDARIES:
- Read/inspect only (unless a specific output artifact path is explicitly authorized below).
- Do NOT spawn subagents.
- Return a concise, text-only decision brief (<= 30 lines).

REQUIRED TEXT-ONLY RETURN FORMAT:
### VERDICT
PASS | REWORK_REQUIRED | BLOCKED

### CRITICAL_ISSUES (Must Fix)
- `<file:line or timestamp/region>` — <exact defect & concrete fix instruction ready to forward to worker> (or "None")

### POLISH_SUGGESTIONS (Optional)
- <concise bullets or "None">

### RECOMMENDED_NEXT_ACTION
- <1-2 lines: exact next dispatch tier (烈阳剑尊/清风灵使/厚土阵师) and scope, or "Ready to lock/deliver">
```
