# Reusable Dispatch Prompt Templates for `codex-sol` & Subagents (V2)

Use these templates when creating `<task>.prompt.md` files for `codex-sol` or subagent briefs. Keep every brief self-contained, bounded, and explicit about deterministic verification and stop rules.

---

## Template A: Backend / Non-Visual Frontend Logic / Tests / Docs (`gpt-6.1-terra` xhigh/max or `gpt-6.2-sol` medium/high)

> Routing: Default GPT pool for **backend, SQL/ETL, scripts, frontend non-visual logic (API clients, TS types, state/adapters, mocks, Vitest/Playwright tests), unit/regression test completion (`Terra max`), targeted backend/test fixes, and README/CHANGELOG/release docs (`Terra xhigh`)**. Prefer dispatching 2–4 non-overlapping slices (or `--worktree`) in parallel. Do **NOT** assign frontend UI/CSS/visual layout design to GPT — use **Template A2 (`neon-executor`, `inherit`)** for visual/CSS work in parallel instead.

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
- Do NOT install packages, run DB migrations on shared DBs, leave dev servers running, or run `git commit` / `git push` / external deployments unless explicitly authorized here.

ANTI-SPIN & STOP RULES:
- Do not spawn subagents.
- Use non-interactive flags (`-y`, `--no-input`, etc.) for all shell commands.
- Do not guess missing architectural requirements or silently change public contracts.
- Maximum 2 attempts per failing command or approach. If blocked on attempt #2 with the same root cause, STOP immediately and report `STATUS: BLOCKED` with the exact error and your top 1-2 hypotheses.

REQUIRED DETERMINISTIC VERIFICATION & DONE CRITERIA:
1. <Exact unit/integration test(s) to add or update>
2. Run `<exact typecheck / lint / test / build command(s)>` and confirm exit code 0 with real output.
3. Confirm modified files match `FILE OWNERSHIP`.

HANDOFF FORMAT (Write this exact structure as your final message):
### STATUS
DONE | BLOCKED

### FILES_CHANGED
- `<path>`: <1-line summary of change>

### VERIFICATION
- `<command>`: PASS/FAIL (<concise real result>)

### ASSUMPTIONS_OR_RISKS
- <Explicit list of any working assumptions, edge cases, or blockers; write "None" if none>
```

---

## Template A2: Frontend Visual Layer & Design System — 太微化身 (`neon-executor`, `Model: inherit`)

> Routing: Focus `neon-executor` (Aesthetic **40.0**, Maintainability **59.0**) strictly on **Design Tokens, CSS, layout, and core visual components**. Split frontend API clients, state/data adapters, mocks, and full Vitest/Playwright suites out to **Template A (GPT `Sol medium` / `Terra max`)** in parallel so AGY quota is spent on visual craft rather than non-visual plumbing. Follow with deterministic gates (`typecheck / test / build`), `厚土阵师·副手 (Terra xhigh)` read-only review, and `清风灵使 (Hydrogen)` screenshot QA.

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
- DO NOT TOUCH: <backend, lockfiles, unrelated modules>
- Do NOT spawn subagents, install packages, leave servers running, or run `git commit` / `git push`.

REQUIRED DETERMINISTIC VERIFICATION:
1. Add/update Vitest tests covering key interactions, accessibility, and edge states.
2. Run `<exact typecheck / test / build & static compatibility commands>` and confirm exit code 0.
3. Return a concise text-only handoff (<= 30 lines): `STATUS / FILES_CHANGED / VERIFICATION / ASSUMPTIONS_OR_RISKS`.
```

---

## Template B: Strict Read-Only Code Review / Heterogeneous Red-Team Audit (`gpt-6.1-terra` xhigh default; `gpt-6.2-sol` high for pre-release red-team)

> Routing: Use **`gpt-6.1-terra` (`-Effort xhigh -Sandbox read-only`)** as the fast default for routine PR/diff reviews, pure-text code/architecture audits, and doc-vs-code audits (106 tok/s, Maintainability 64.0). For **major feature completion or pre-release wrap-up**, run **`gpt-6.2-sol` (`-Effort high -Sandbox read-only`)** as a default heterogeneous red-team gate in parallel with `Terra max` test completion.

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

## Template D: Targeted Rework (`codex-sol -SessionId <uuid>`)

> Only valid when the original session was launched with `-Persist` (or `-Worktree`). Do **not** pass `-Sandbox`, `-AddDir`, or `-Worktree` on resume; if sandbox/directory scope must change, spawn a fresh worker session instead.

```markdown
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

> **Two-Tier Funnel Gate**: Dispatch `neon-executor` **ONLY** after deterministic checks (`lint/test/build/hard-scan`) and `清风灵使 (hydrogen-executor)` first-pass screening have already cleared routine issues—OR for high-stakes architecture/security/multimodal final verdicts where loading heavy media/context into the main Commander session would bloat it.

```markdown
ROLE & OBJECTIVE:
You are acting as 太微化身 (Deputy Final Gatekeeper) for 太微掌教 (Commander). Deterministic checks and first-pass screening are complete. Perform a high-bar, independent final verdict on <target architecture / security diff / hero visual / video segment / heavy doc> so the Commander can decide without loading raw media or bulky artifacts into main context.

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
