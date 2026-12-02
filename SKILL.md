---
name: antigravity-codex-commander
description: Multi-model orchestrator skill for Google Antigravity (AGY) and local OpenAI Codex CLI (using ChatGPT subscription, no API key). Orchestrates Gemini 4 Neon High (Chief Architect / 太微掌教), neon-executor (Frontend UI & Final Audit / 太微化身), hydrogen-executor (Fast Recon & Visual Check / 清风灵使), and Codex CLI workers via `codex-sol` (GPT-6.2 Sol medium/high 烈阳剑尊, GPT-6.1 Terra xhigh/max 厚土阵师, optional GPT-6 Luna xhigh 微月杂役). Use for software development, frontend/backend routing, refactoring, debugging, cross-model PR code review, SQL/ETL pipelines, parallel Git worktrees, multimodal QA, or subscription-backed image generation with strict token economy, 3-stage review funnel, triple anti-nesting lock, zero media in main context, and Desktop-safe cache GC (`codex-gc`).
---

# Antigravity Codex Commander · 通用多模型工程指挥手册（太微掌教体系 V2）

Use this skill whenever the Antigravity main session (**Gemini 4 Neon High / 太微掌教**) acts as **Chief Architect & Commander**, orchestrating local OpenAI Codex CLI workers (`codex-sol`, ChatGPT subscription, no API key needed) alongside Antigravity subagents across any software engineering, data, research, or creative project.

> **Domain Plug-ins (On-Demand Only)**: Load domain-specific instructions only for tasks in that domain. For video production, start with the project's current handoff and read any video-specific instructions identified in its `AGENTS.md` or `references/domain-*.md`.
>
> **Naming**: Users may refer to roles by Xianxia titles or plain model names (`Sol`, `Terra`, `Hydrogen`, `Neon`, `Luna`). Always label updates as `"仙号 (模型/档位)"` so nobody has to memorize names.

---

## 1. 五核心 + 一备用编制（按数据精准路由）

Capability profiles are grounded in `modeldial.com` Coding Leaderboard v2 (2026-11-23). Always route to the cheapest tier that gets the job right on the first try:

| 品阶 | 仙号（简称） | 模型与档位 | 派发方式 | 账单池 | 核心强项 | 已知短板 / 禁区 | 通用开发与生产职责 |
|---|---|---|---|---|---|---|---|
| **L0 · 主控** | **太微掌教**（掌教） | **Gemini 4 Neon (High)** | 主会话（本人） | AGY | 可维护性 **59.0**、审美 **40.0**、推理 **90.0**、全局把控 | **除 `scratch/` 与 ≤10 行紧急修补外，主会话禁直接改仓库代码/测试/文档**；严禁浪费在海量读文件、反复试错或吞图片/视频上 | 需求拆解、架构与共享契约、工单编写、并发编排、`git diff` 与可维护性把关、最终拍板 |
| **L1 · 前端视觉主力 / 终审** | **太微化身**（化身） | **`neon-executor`** *(Neon High 子代理)* | `invoke_subagent` (`neon-executor`, `inherit`) | AGY *(高质独立上下文)* | 同主控级 **审美 40.0**、可维护性 **59.0**、深度推理 **90.0**；独立上下文不污染主会话 | 成本高（~3× 灵使）；**严禁拿来替代灵使做初检/侦察，严禁包揽前端非视觉逻辑/单测、纯文本 README/CHANGELOG 或常规后端** | **① 前端视觉主力**：Design Token、主题配色、CSS、布局与核心视觉组件施工；<br>**② 终审**：高风险架构/安全/并发终审、核心页面视觉与重度多模态终审；回传简洁纯文本交工单 |
| **L2 · 后端与非视觉主力 / 红队** | **烈阳剑尊**（剑尊） | **GPT-6.2 Sol** *(`medium` 主力 / `high` 攻坚与红队)* | `codex-sol -Model gpt-6.2-sol -Effort medium\|high` | ChatGPT 订阅 | 后端 **63.0–64.3**、工程执行力极强、内置 `image_gen` + `view_image` | 偏慢（51 tok/s）、可维护性弱（50–52）、**审美弱（25–27）**；**禁止主导前端 UI/CSS/页面视觉设计**；**死禁 `xhigh`/`max`** | **`medium`**：后端多文件功能开发、后端重构、工程脚本、**前端非视觉逻辑（API Client / 状态管理 / 数据适配 / Mock / 自动化测试，禁碰 CSS/布局）**、订阅内生图与自检。<br>**`high`**：疑难 bug 排查、复杂核心算法、**大改动/上线前默认并发异构只读红队** |
| **L3 · 看图初检 / 极速探路** | **清风灵使**（灵使） | **`hydrogen-executor`** *(Hydrogen High 子代理)* | `invoke_subagent` (`hydrogen-executor`, `flash`) | AGY *(轻量极速)* | 极速 **91 tok/s**（剑尊近 2 倍速）、**审美 36.0**（超 GPT 10+ 分）、代码边界理解 23/25 | 后端「查询与数据转换」极弱（**7.6/100**）；长链条连续性弱（3.1/9）；**禁截胡后端/服务层修复、测试脚本修复、纯文本代码审计与长文档编写** | **实测截图视觉初检**、10 秒级极速仓库探路、1–2 文件 UI 样式微调（非视觉代码修改与纯文本审计统一转交 `Terra xhigh`） |
| **L4 · 常规审查 / 杂活与单测主力** | **厚土阵师**（阵师） | **GPT-6.1 Terra** *(`xhigh` 副手与杂活 / `max` 后端与单测)* | `codex-sol -Model gpt-6.1-terra -Effort xhigh\|max` | ChatGPT 订阅 | **`xhigh`**：**106 tok/s**（剑尊 2 倍速）、**可维护性 64.0（全场顶尖，高出 Sol 12 分）**、成本近半（\$5.84）；<br>**`max`**：后端 **56.6**、知识 **85.0**、76 tok/s | **前端（57.4）与审美（21.0）极弱，严禁写前端 UI/CSS**；**`max` 可维护性反跌至 53.0 且慢很多，审查绝不开 `max`** | **`xhigh`（高频副手）**：**日常 PR / `git diff` 只读审查、纯文本代码/架构审计、后端/服务层与测试脚本单点修复、README / CHANGELOG / 发版文档与杂活脚本**；<br>**`max`（后端基建与单测）**：从零写复杂后端逻辑、SQL/ETL/数据管道、**大改动收尾补齐前后端单元测试与回归测试** |
| **备用** | **微月杂役**（杂役） | **GPT-6 Luna** *(`xhigh`)* | `codex-sol -Model gpt-6-luna -Effort xhigh` | ChatGPT 订阅 | 极速 **185 tok/s**、极低价（\$0.87） | 推理与后端偏弱；`max` 反而比 `xhigh` 分低更慢 | 可选备用：仅限零逻辑判断的纯机械批处理（批量改名、固定格式转换）。带一点逻辑即交阵师或灵使 |

---

## 2. 实战提炼的 7 条省 Token 与防翻车铁律

1. **视觉 vs 逻辑硬拆轨 + 主会话严禁顺手改仓库文件（把 GPT 订阅池吃满）**：
   - **主会话（太微掌教）除 `scratch/` 与 ≤10 行紧急修补外，禁止直接对仓库业务代码、测试、README/CHANGELOG 动刀**，只做架构锁契约、派工、审查把关与收口，防止主上下文膨胀；
   - **前端任务必须拆成「视觉层 + 非视觉逻辑/测试层」双轨并行**：`太微化身 (neon-executor, 审美 40.0)` 只负责 Design Token、CSS、布局与核心视觉组件；前端中的 **API Client、TS 类型与状态管理、数据适配器、Mock 数据、Playwright/Vitest 单测与构建脚本** 默认并行拆单交给 **`烈阳剑尊·中境 (Sol medium)` 或 `厚土阵师·筑 (Terra max)`**（工单锁死 `DO NOT TOUCH: *.css / layout`）；**严禁让 GPT 主导前端 UI / CSS / 配色 / 布局**；
   - **后端、服务层单点修复、测试脚本、纯文本代码审计与文档（README/CHANGELOG/发版说明）一律优先走 GPT 池**（`Terra xhigh` / `Terra max` / `Sol medium`），严禁因 `invoke_subagent` 省一步写工单文件而把这些活惯性派给 `清风灵使`、`太微化身` 或主会话自己改。
2. **两级漏斗硬锁 + 三级代码审查漏斗 + 大改动收尾双路 GPT 必选**：
   - 无论用户怎么强调“务必超级严格审查”，**绝不允许跳过确定性检查和便宜梯队直接全量派 `太微化身 (neon-executor)` 做初检/抽帧/常规审查**！
   - 标准质量与审查漏斗：**① 机器确定性门禁（`lint / typecheck / build / unit test`）→ ② 常规 AI 初筛（日常 `git diff` / PR 审查与纯文本代码审计默认派 `厚土阵师·副手 (Terra xhigh, 106 tok/s, 可维护性 64.0)`；截图/视觉初检派 `清风灵使 (Hydrogen, 91 tok/s, 审美 36.0)`）→ ③ 大改动/发版前收尾默认同轮并发 2 路 GPT：`厚土阵师·筑 (Terra max)` 补齐边界单测与回归测试 + `烈阳剑尊·高境 (Sol high, 只读)` 做并发/安全/边界异构红队；仅最高风险架构安全决策或核心页面/重度多模态终审，才升级派 `太微化身 (neon-executor)`**。
3. **双账单池最大化协同（能走 GPT 的纯文本工程活一律走 `codex-sol`）**：
   - **AGY 侧只花在刀刃上**：架构决策、核心前端 UI 视觉施工与终审交 `太微化身 (neon-executor)`；看图视觉初检、10 秒级极速探路与 1–2 文件 UI 样式微调交 `清风灵使 (Hydrogen)`；
   - **Codex 订阅侧吃下全部重工程与纯文本体力活**：后端开发、SQL/ETL、前端非视觉逻辑与单测交 `烈阳剑尊 (Sol medium)` / `厚土阵师·筑 (Terra max)`；日常只读 Code Review、纯文本审计、后端/测试单点修复、README/CHANGELOG 与杂活脚本交 `厚土阵师·副手 (Terra xhigh)`；疑难排查、上线前异构红队与订阅生图交 `烈阳剑尊 (Sol medium/high)`。
4. **本尊零媒体原则**：
   - 图片、截图、视频帧、巨型日志**绝不读进掌教主会话上下文**（除非用户明确点名主会话直接看）。全部留在一次性子代理/外门上下文消化，只向掌教回报 ≤30 行的结构化纯文本交工单 + 文件路径。
5. **严禁手动把 `-TimeoutSec` 压到 600 秒以下**：
   - 实测证明短超时会拦腰斩断正在认真干活的 Sol 白烧额度。除秒级探测外，**一律信任 `codex-sol` 默认双层超时（`1800s` 总墙钟 + `600s` 静默挂死检测）**；超大重构可传 `-TimeoutSec 0`（仅留静默挂死保护）。
6. **高主观 / 不可逆动作「5 行预对齐」**：
   - 凡涉及**强主观偏好或高成本不可逆决策**（UI 视觉定调、数据库 Schema 变更、公共 API 破坏性改动、付费外部 API 批量调用、音频/配乐定调），动工前掌教先用 **≤5 行大白话** 向用户对齐关键假设，花 10 秒确认省掉后面 3 轮大返工。
7. **主控“阶段换场”触发器**：
   - 当主会话累计达到 **~500 步 / 转录 >1 MB**，或跨越大开发阶段（如 `架构设计 → 模块实现 → 集成联调 → 发布准备`）时，掌教主动输出一份 ≤30 行的《阶段交接单》，提醒用户开新会话轻装进入下一阶段（或运行 `/compact`），避免超长会话每轮重复为旧历史付巨额输入 token。

---

## 3. 通用软件工程协作闭环

### 标准并发开发流水线（Git 仓库）
1. **侦察与契约先行**：派 1–2 路 `清风灵使` 快速摸清相关模块，掌教产出 ≤30 行的共享契约（数据结构、接口签名、文件路径、样式 Token），所有并发工单共同引用，杜绝多路接口字段名打架。
2. **共享资源单点串行**：依赖安装（`npm/pip/cargo install`）、lockfile 修改、数据库迁移、共享测试端口、整包构建**严禁多路并发争抢**——由掌教先统一就绪环境，工单明令禁止并发力工私自改共享环境或常驻起服务。
3. **并发拆单与隔离施工（默认多路并发，避免单路串行）**：
   - **拆单优先**：凡后端模块、前端非视觉逻辑（API/状态/Mock/单测）、文档或测试包可拆成 **2–4 个独立文件集合** 时，**默认同轮并发派出多路 `codex-sol`**（与前端 `太微化身` 视觉施工并行推进），禁止习惯性单路串行；
   - **同仓强耦合写代码**：外门 **≤ 4 路**（`Sol high` 建议 ≤ 2–3 路），文件零重叠可直接并发，存在跨文件/分支潜在重叠时显式加 **`--worktree` / `-Worktree`** 隔离；
   - **零耦合独立批量**（独立脚本/文档/单测/批量生图/只读审查）：外门常规 **6 路**，大批量可拉到 **8–10 路**（遇 429 自动退避降速）；
   - **内门 AGY 池**（灵使 / 化身 / 浏览器）：遵守全局规则 `antigravity-subagent-dispatch.md`（平时 2，独立 3 份批量临时 3），并与外门错峰流水线接力（外门先交工、内门先初检，不干等）。
4. **机器门禁 → 双路 GPT 收口 → diff 把关 → 收口清理**：
   - 力工交工前必须跑通工单指定的确定性验证命令（`lint / typecheck / test / build`）；**测试未过不进 AI Code Review**；
   - **重大功能收尾 / 发版前默认同轮并发 2 路 GPT**：`厚土阵师·筑 (Terra max)` 补齐边界单测与回归测试 + `烈阳剑尊·高境 (Sol high, 只读)` 做并发/安全/边界异构红队；日常小改动走 `厚土阵师·副手 (Terra xhigh, 只读)` 即可；
   - 掌教只读 `-OutputFile` 交工单 + `git diff --stat` / 关键 hunk 把关可维护性；
   - 用 `-Worktree` 并发改完合入主干并验证后，**当场清理临时 worktree**；
   - **授权边界**：本地改代码与跑测试属于默认施工授权；`git commit`、`git push`、部署、删库、调用真实线上/付费外部接口必须有用户显式授权。

---

## 4. 复用 vs 抛弃黄金寿命表 & 防套娃锁

核心判据：**旧上下文的有效记忆，是否大于脏噪音 + 锚定偏见 + 重复计费？**
- **必复用（`resume` / `send_message`）**：① 同任务 1–3 处定向返工；② 同模块紧邻补单测/收尾；③ 同图 2–3 轮局部精修；④ 同视频/同大文档紧邻追问。
- **必抛弃（换干净新兵）**：① 同一问题连卡 2 轮（破除 Sol 钻牛角尖）；② 切任务或换文件所有权；③ 生图满 3 轮 / 换新批次媒体 / 经历长报错刷屏；④ 首轮理解即跑偏。

| 角色 | 推荐复用边界 | 强制抛弃红线 |
|---|---|---|
| **太微掌教**（本尊） | 阶段内持续（零媒体入栈） | ~500 步 / >1 MB / 跨大阶段 → 交接开新会话或 `/compact` |
| **太微化身**（`neon-executor`） | 前端同模块精修/返工或同专题追问 1–2 轮 | 换页面/换专题/换新媒体 **必抛** |
| **烈阳剑尊**（`Sol` 代码） | 同子任务定向返工 1–2 轮（需首轮带 `-Persist`） | 连卡 2 轮 / 换子任务 / 日志过脏 **必抛** |
| **烈阳剑尊**（`Sol` 生图） | 同 1 张图微调最多 2–3 轮（带 `-Persist`） | 满 3 轮或画新图 **必抛**（需精修则带最佳图 `-Image` 开新会话） |
| **清风灵使**（`hydrogen-executor`） | 同专题侦察/同批视觉初检 2–3 轮 | 换专题 / 累计吃过 >4–5 张图 **必抛** |
| **厚土阵师**（`Terra xhigh/max`） | 副手常规审查/杂活（`xhigh`）或后端脚本返工（`max`）1–2 轮 | 完事或连卡 2 轮 **必抛** |
| **微月杂役**（`Luna xhigh`） | 不复用 | 用完即焚（默认 `--ephemeral`） |

**三重防套娃锁（默认生效，不动 `~/.codex/config.toml`）**：`codex-sol` 自动附加 `-c agents.max_depth=0 -c agents.max_threads=1 --disable multi_agent --disable multi_agent_v2` 并覆写 `developer_instructions` 禁止开子代理。除非用户明确授权单兵带队，否则严禁传 `-AllowSubagents`。

---

## 5. `codex-sol` 派工与 `codex-gc` 安全回收速查（Windows & macOS 双平台通用）

工单统一写入 `<Artifact Directory Path>/scratch/sol-tasks/<task>.prompt.md`（模板见 [references/prompt-templates.md](references/prompt-templates.md)），异步调用 `codex-sol`（`WaitMsBeforeAsync: 5000`）。

- **Windows**：直接调用 `codex-sol` / `codex-gc`（位于 `%USERPROFILE%\.local\bin\`）；若新机尚未安装，可直接使用本 Skill 内置的 `python3 scripts/codex-sol.py` 或将 `scripts/win/*` 复制到 `%USERPROFILE%\.local\bin\`。
- **macOS / Linux**：导入 Skill 后可直接调用 `python3 <skill_dir>/scripts/codex-sol.py` 和 `python3 <skill_dir>/scripts/codex-gc.py`（无需额外依赖）；推荐运行一次 `bash <skill_dir>/scripts/install-mac.sh` 安装到 `~/.local/bin/codex-sol` 和 `~/.local/bin/codex-gc` 以便全局前缀放行。Python 版同时兼容 `--prompt-file` 与 `-PromptFile` 参数风格。

### 关键机制与约束
- **默认即焚 `--ephemeral`**：不写 `~/.codex/sessions` 几十 MB 垃圾日志；仅预计需 1–2 轮同会话返工时才显式传 **`-Persist` / `--persist`**；
- **`-Worktree` / `--worktree`**：Codex CLI 禁止 `--worktree` 与 `--ephemeral` 或 `resume` 混用；传 `-Worktree` 时自动持久化，且与 `-SessionId` / `-Ephemeral` 互斥；
- **`-SessionId` / `--session-id`（`resume`）**：不可覆盖 `-Sandbox` 或 `-AddDir`（需要改沙箱请起新会话，`codex-sol` 会直接拦截报错）；
- **多路径传参**：支持用分号拼接多个 `-Image` 或 `-AddDir`（如 `-Image "a.png;b.png"`），macOS/Python 版也支持重复传 `--image a.png --image b.png`；
- **原子交工发布与路径防呆**：`codex-sol` 启动前拦截同路径（`OutputFile` 与 `PromptFile`/`Image` 冲突）与符号链接目标，**绝不预删已有文件**；运行期写唯一 `.tmp`，仅 `exit 0` 后原子落盘，失败自动删 `.tmp` 并保留原文件（返工轮次建议换新交工单文件名，如 `task.r2.handoff.md`，并以退出码判断成败）；
- **Desktop 100% 免疫回收（`codex-gc`）**：默认 `DRY_RUN`，传 `-Apply` / `--apply` 才真删；逐级校验祖先路径拒绝符号链接/联接点，**只清理明确归属 `codex_exec` / `codex-sol` 且超过保留期的会话日志与生图目录**，对 Codex Desktop 会话/归档/生图、未证明历史目录、项目工作区、`auth.json`、`config.toml`、`sqlite` 库及 24 小时内新文件 100% 免疫。

```powershell
# ===== Windows (PowerShell) =====
# 烈阳剑尊·中境（主力开发 / 重构，默认即焚 + 30m/10m 双层超时）
codex-sol -PromptFile "<artifact_dir>\scratch\sol-tasks\feat.prompt.md" -WorkDir "<repo>" -OutputFile "<artifact_dir>\scratch\sol-tasks\feat.handoff.md" -Effort medium

# 烈阳剑尊·中境（同仓并发隔离 worktree，自动持久化）
codex-sol -PromptFile "<artifact_dir>\scratch\sol-tasks\modA.prompt.md" -WorkDir "<repo>" -OutputFile "<artifact_dir>\scratch\sol-tasks\modA.handoff.md" -Effort medium -Worktree

# 厚土阵师·副手（日常 PR/diff 常规只读审查 / 杂活小改，106 tok/s + 可维护性 64.0）
codex-sol -PromptFile "<artifact_dir>\scratch\sol-tasks\pr-review.prompt.md" -WorkDir "<repo>" -OutputFile "<artifact_dir>\scratch\sol-tasks\pr-review.handoff.md" -Model gpt-6.1-terra -Effort xhigh -Sandbox read-only

# 烈阳剑尊·高境（疑难排查 / 高危逻辑与上线前跨模型异构红队）
codex-sol -PromptFile "<artifact_dir>\scratch\sol-tasks\redteam.prompt.md" -WorkDir "<repo>" -OutputFile "<artifact_dir>\scratch\sol-tasks\redteam.handoff.md" -Effort high -Sandbox read-only

# 厚土阵师·筑（复杂后端脚本 / SQL / ETL / 单测施工，切 max）
codex-sol -PromptFile "<artifact_dir>\scratch\sol-tasks\etl.prompt.md" -WorkDir "<repo>" -OutputFile "<artifact_dir>\scratch\sol-tasks\etl.handoff.md" -Model gpt-6.1-terra -Effort max

# 安全回收预览与授权执行
codex-gc -ImageDays 7 -SessionDays 7 -IncludeScratch
codex-gc -Apply -ImageDays 7 -SessionDays 7
```

```bash
# ===== macOS / Linux (安装 install-mac.sh 后，或用 python3 <skill_dir>/scripts/codex-sol.py) =====
codex-sol --prompt-file "<artifact_dir>/scratch/sol-tasks/feat.prompt.md" --work-dir "<repo>" --output-file "<artifact_dir>/scratch/sol-tasks/feat.handoff.md" --effort medium
codex-sol --prompt-file "<artifact_dir>/scratch/sol-tasks/pr-review.prompt.md" --work-dir "<repo>" --output-file "<artifact_dir>/scratch/sol-tasks/pr-review.handoff.md" --model gpt-6.1-terra --effort xhigh --sandbox read-only
codex-sol --prompt-file "<artifact_dir>/scratch/sol-tasks/redteam.prompt.md" --work-dir "<repo>" --output-file "<artifact_dir>/scratch/sol-tasks/redteam.handoff.md" --effort high --sandbox read-only
codex-sol --prompt-file "<artifact_dir>/scratch/sol-tasks/etl.prompt.md" --work-dir "<repo>" --output-file "<artifact_dir>/scratch/sol-tasks/etl.handoff.md" --model gpt-6.1-terra --effort max
codex-gc --image-days 7 --session-days 7 --include-scratch
codex-gc --apply --image-days 7 --session-days 7
```

---

## 6. OpenAI GPT-6.2 Sol 提示词与生图硬规范

1. **锁死架构与假设红线**：6.2 Sol 默认倾向自行做假设推进；工单必须锁死 `GOAL`、`CONTEXT`、`DESIGN & ARCHITECTURE LOCK`、`FILE OWNERSHIP`、`DO NOT TOUCH`，并声明缺前置契约立刻停手报 `STATUS: BLOCKED`。
2. **禁止写旧式“保持简洁 / be concise”**：改为明确要求固定交工结构（`STATUS` / `FILES_CHANGED` / `VERIFICATION` / `ASSUMPTIONS_OR_RISKS`）。
3. **显式写死必写测试、必跑命令与非交互参数**，以及**原地打转熔断器**（同一报错最多尝试 2 次，第 2 次同根因失败立刻停手报 `STATUS: BLOCKED`）。
4. **内置生图（零媒体进掌教）**：剑尊内置 `image_gen` 单次最多 5 张参照图、不带精确像素参数（指定比例/构图，如需精确像素显式授权本地等比缩放；≥6 参照图需用户显式授权 API 模式），生成后由剑尊 `view_image` 自检搬运并只回纯文本交工单 → 常规复核交 `清风灵使` → 核心大片终审再交 `太微化身`。
