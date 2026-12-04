---
name: antigravity-codex-commander
description: Multi-model orchestrator skill for Google Antigravity (AGY) and local OpenAI Codex CLI (using ChatGPT subscription, no API key). Orchestrates Gemini 4 Neon High (Chief Architect / 太微掌教), neon-executor (Frontend UI & Final Audit / 太微化身), hydrogen-executor (Fast Recon & Visual Check / 清风灵使), and Codex CLI workers via `codex-sol` or optional restricted `cospan` (GPT-6.2 Sol medium/high 烈阳剑尊, GPT-6.1 Terra xhigh/max 厚土阵师, optional GPT-6 Luna xhigh 微月杂役). Use for software development, frontend/backend routing, refactoring, debugging, cross-model PR code review, SQL/ETL pipelines, parallel Git worktrees, multimodal QA, or subscription-backed image generation with strict token economy, 3-stage review funnel, triple anti-nesting lock, zero media in main context, and Desktop-safe cache GC (`codex-gc`).
---

# Antigravity Codex Commander · 通用多模型工程指挥手册（太微掌教体系 V2）

Use this skill whenever the Antigravity main session (**Gemini 4 Neon High / 太微掌教**) acts as **Chief Architect & Commander**, orchestrating local OpenAI Codex CLI workers (restricted `cospan` first for eligible routine work when installed; `codex-sol` otherwise and for specialist tasks, ChatGPT subscription, no API key needed) alongside Antigravity subagents across any software engineering, data, research, or creative project.

> **Domain Plug-ins (On-Demand Only)**: Load domain-specific instructions only for tasks in that domain. For video production, start with the project's current handoff and read any video-specific instructions identified in its `AGENTS.md` or `references/domain-*.md`.
>
> **Naming**: Users may refer to roles by Xianxia titles or plain model names (`Sol`, `Terra`, `Hydrogen`, `Neon`, `Luna`). Always label updates as `"仙号 (模型/档位)"` so nobody has to memorize names.

---

## 1. 五核心 + 一备用编制（按数据精准路由）

Capability profiles are grounded in `modeldial.com` Coding Leaderboard v2 (2026-11-23). Always route to the cheapest tier that gets the job right on the first try. Eligible routine work defaults to restricted `cospan` when installed; see Section 5 for the `codex-sol` fallback and specialist lane:

| 品阶 | 仙号（简称） | 模型与档位 | 派发方式 | 账单池 | 核心强项 | 已知短板 / 禁区 | 通用开发与生产职责 |
|---|---|---|---|---|---|---|---|
| **L0 · 主控** | **太微掌教**（掌教） | **Gemini 4 Neon (High)** | 主会话（本人） | AGY | 可维护性 **59.0**、审美 **40.0**、推理 **90.0**、全局把控 | **除 `scratch/` 与 ≤10 行紧急修补外，主会话禁直接改仓库代码/测试/文档**；严禁浪费在海量读文件、反复试错或吞图片/视频上 | 需求拆解、架构与共享契约、工单编写、并发编排、`git diff` 与可维护性把关、最终拍板 |
| **L1 · 前端视觉主力 / 终审** | **太微化身**（化身） | **`neon-executor`** *(Neon High 子代理)* | `invoke_subagent` (`neon-executor`, `inherit`) | AGY *(高质独立上下文)* | 同主控级 **审美 40.0**、可维护性 **59.0**、深度推理 **90.0**；独立上下文不污染主会话 | 成本高（~3× 灵使）；**严禁拿来替代灵使做初检/侦察，严禁包揽前端非视觉逻辑/单测、纯文本 README/CHANGELOG 或常规后端** | **① 前端视觉主力**：Design Token、主题配色、CSS、布局与核心视觉组件施工；<br>**② 终审**：高风险架构/安全/并发终审、核心页面视觉与重度多模态终审；回传简洁纯文本交工单 |
| **L2 · 后端与非视觉主力 / 红队** | **烈阳剑尊**（剑尊） | **GPT-6.2 Sol** *(`medium` 主力 / `high` 攻坚与红队)* | 已装 `cospan` 优先走 `cospan`（当前工作区目录，`--restricted`）；否则 `codex-sol -Model gpt-6.2-sol -Effort medium\|high`，特殊任务见第 5 节 | ChatGPT 订阅 | 后端 **63.0–64.3**、工程执行力极强、内置 `image_gen` + `view_image` | 偏慢（51 tok/s）、可维护性弱（50–52）、**审美弱（25–27）**；**禁止主导前端 UI/CSS/页面视觉设计**；**死禁 `xhigh`/`max`** | **`medium`**：后端多文件功能开发、后端重构、工程脚本、**前端非视觉逻辑（API Client / 状态管理 / 数据适配 / Mock / 自动化测试，禁碰 CSS/布局）**、订阅内生图与自检。<br>**`high`**：疑难 bug 排查、复杂核心算法、**重大代码改动或代码发版收尾的只读异构红队** |
| **L3 · 看图初检 / 极速探路** | **清风灵使**（灵使） | **`hydrogen-executor`** *(Hydrogen High 子代理)* | `invoke_subagent` (`hydrogen-executor`, `flash`) | AGY *(轻量极速)* | 极速 **91 tok/s**（剑尊近 2 倍速）、**审美 36.0**（超 GPT 10+ 分）、代码边界理解 23/25 | 后端「查询与数据转换」极弱（**7.6/100**）；长链条连续性弱（3.1/9）；**禁截胡后端/服务层修复、测试脚本修复、纯文本代码审计与长文档编写** | **实测截图视觉初检**、≤10 秒且 ≤2–3 文件微探测、1–2 文件 UI 样式微调（非视觉代码修改与纯文本审计统一转交 `Terra xhigh`） |
| **L4 · 常规审查 / 杂活与单测主力** | **厚土阵师**（阵师） | **GPT-6.1 Terra** *(`xhigh` 副手与杂活 / `max` 后端与单测)* | `xhigh`：已装 `cospan` 优先走 `cospan`（当前工作区目录，`--restricted`），否则 `codex-sol -Model gpt-6.1-terra -Effort xhigh`；`max`：只走 `codex-sol -Model gpt-6.1-terra -Effort max` | ChatGPT 订阅 | **`xhigh`**：**106 tok/s**（剑尊 2 倍速）、**可维护性 64.0（全场顶尖，高出 Sol 12 分）**、成本近半（\$5.84）；<br>**`max`**：后端 **56.6**、知识 **85.0**、76 tok/s | **前端（57.4）与审美（21.0）极弱，禁止设计 UI/CSS；仅可按锁定 Token 与组件组装常规页面**；**`max` 可维护性反跌至 53.0 且慢很多，审查绝不开 `max`** | **`xhigh`（高频副手）**：**日常 PR / `git diff` 只读审查、纯文本代码/架构审计、后端/服务层与测试脚本单点修复、README / CHANGELOG / 发版文档与杂活脚本**；<br>**`max`（后端基建与单测）**：从零写复杂后端逻辑、SQL/ETL/数据管道、**大改动收尾补齐前后端单元测试与回归测试** |
| **备用** | **微月杂役**（杂役） | **GPT-6 Luna** *(`xhigh`)* | 已装 `cospan` 优先走 `cospan`（当前工作区目录，`--restricted`）；否则 `codex-sol -Model gpt-6-luna -Effort xhigh` | ChatGPT 订阅 | 极速 **185 tok/s**、极低价（\$0.87） | 推理与后端偏弱；`max` 反而比 `xhigh` 分低更慢 | 可选备用：仅限零逻辑判断的纯机械批处理（批量改名、固定格式转换）。带一点逻辑即交阵师（Terra xhigh） |

---

## 2. 实战提炼的 7 条省 Token 与防翻车铁律

1. **视觉 vs 逻辑硬拆轨 + 主会话严禁顺手改仓库文件（把 GPT 订阅池吃满）**：
   - **主会话（太微掌教）除 `scratch/` 与 ≤10 行紧急修补外，禁止直接对仓库业务代码、测试、README/CHANGELOG 动刀**，只做架构锁契约、派工、审查把关与收口，防止主上下文膨胀；
   - **前端视觉基础与批量施工分工**：`太微化身 (neon-executor)` 建立 Design Tokens、主题 CSS、核心布局及 1–2 个旗舰参考页面；其余常规 CRUD/表单/表格页严格复用锁定 Token 与组件，不新造 CSS/配色，与 API Client、TS 类型、状态/适配器、Mock、Vitest/Playwright 与构建脚本按文件单写者并行交 `Sol medium` / `Terra max`。混合文件无法拆开时串行；交付后 `Hydrogen` 截图初检，仅发现视觉缺陷时定向交 `neon-executor` 润色；
   - **后端、服务层单点修复、测试脚本、纯文本代码审计与文档（README/CHANGELOG/发版说明）一律优先走 GPT 池**（`Terra xhigh` / `Terra max` / `Sol medium`）；发版及多文件文档、版本清单更新交 `Terra xhigh`，不由主会话直接修改。严禁因 `invoke_subagent` 省一步写工单文件而把这些活惯性派给 `清风灵使`、`太微化身` 或主会话自己改。
2. **两级漏斗硬锁 + 三级代码审查漏斗 + 大改动收尾双路 GPT 必选**：
   - 无论用户怎么强调“务必超级严格审查”，**绝不允许跳过确定性检查和便宜梯队直接全量派 `太微化身 (neon-executor)` 做初检/抽帧/常规审查**！
   - 标准漏斗：**① 按任务运行确定性检查 → ② `Terra xhigh` 初筛文本/代码，`Hydrogen` 初筛截图/视觉 → ③ 仅重大代码改动或代码发版收尾走双 GPT：`Terra max` 补齐所缺测试并通过后，`Sol high` 只读红队；覆盖已足则不重复写测试。纯文档变更仅 `Terra xhigh` 审查。最高风险架构/安全或核心页面/重度多模态终审才升级 `neon-executor`**。
3. **双账单池最大化协同（常规 GPT 纯文本工程已装 `cospan` 时优先走受限 `cospan`，否则走 `codex-sol`）**：
   - **AGY 侧只花在刀刃上**：架构决策由 `太微掌教` 拍板；`太微化身 (neon-executor)` 仅负责前端视觉施工，以及高风险架构/安全或核心视觉/重度多模态终审，不负责独立设计文档或常规文本审查（交 `Terra xhigh` / `Sol high`）；截图视觉初检、≤10 秒且 ≤2–3 文件微探测与 1–2 文件 UI 样式微调交 `Hydrogen`；
   - **深度侦察、滚雪球熔断与草稿先行**：≥5 文件阅读、日志/历史考古和根因审计交 `Terra xhigh`（复杂根因用 `Sol high`），回传 ≤30 行结构化交接；非视觉排查或改代码若主会话连续 `read_file` / `run_command` 超过 2–3 轮仍未收口，或准备改 >2 个文件/写脚本，立刻切 GPT 池接手，禁止主会话一路硬干。设计文档、PRD、共享契约、迁移方案、评审包与 >30 行 README/CHANGELOG 先交 `Sol high`（架构/红队规格）或 `Terra xhigh`（文档/变更日志）起草，掌教审阅决策。安装 `codex-sol` 或受限 `cospan` 时，常驻规则在普通会话亦默认执行此纯文本分流。
   - **Codex 订阅侧吃下全部重工程与纯文本体力活**：后端开发、SQL/ETL、前端非视觉逻辑与单测交 `烈阳剑尊 (Sol medium)` / `厚土阵师·筑 (Terra max)`；日常只读 Code Review、纯文本审计、后端/测试单点修复、README/CHANGELOG 与杂活脚本交 `厚土阵师·副手 (Terra xhigh)`；疑难排查、重大代码改动或代码发版的异构红队与订阅生图交 `烈阳剑尊 (Sol medium/high)`。
4. **本尊零媒体原则**：
   - 图片、截图、视频帧、巨型日志**绝不读进掌教主会话上下文**（除非用户明确点名主会话直接看）。全部留在一次性子代理/外门上下文消化，只向掌教回报 ≤30 行的结构化纯文本交工单 + 文件路径。
5. **严禁手动把 `-TimeoutSec` 压到 600 秒以下**：
   - 实测证明短超时会拦腰斩断正在认真干活的 Sol 白烧额度。需要双层超时的任务使用 `codex-sol`，除秒级探测外，**采用其默认双层超时（`1800s` 总墙钟 + `600s` 静默挂死检测）**；超大重构可传 `-TimeoutSec 0`（仅留静默挂死保护）。
6. **高主观 / 不可逆动作「5 行预对齐」**：
   - 凡涉及**强主观偏好或高成本不可逆决策**（UI 视觉定调、数据库 Schema 变更、公共 API 破坏性改动、付费外部 API 批量调用、音频/配乐定调），动工前掌教先用 **≤5 行大白话** 向用户对齐关键假设，花 10 秒确认省掉后面 3 轮大返工。
7. **主控“阶段换场”与缓存保护**：
   - 当主会话**完成一个独立阶段**（如 `架构设计 → 模块实现 → 集成联调 → 发布准备`）、**累计派发并回收 ≥4–5 轮外包/子代理任务**，或上下文接近 **~150K–200K（~200–300 步 / 转录 >600 KB）**时，掌教在汇报末尾主动附 1 句提醒用户运行 `/compact` 或开新会话（必要时附 ≤30 行《阶段交接单》），避免带着 300K+ 上下文等回调或在长时间空闲后冷唤醒触发全量重算；
   - **避免热改全局配置炸前缀**：开发插件或修改 `~/.gemini/config/` 下的 Plugin / Skill / Rule 时，尽量先在项目内测通再一次性安装同步，避免在同时开着多个高上下文业务会话期间反复注册/修改全局配置导致全会话 Prompt Cache 雪崩。

---

## 3. 通用软件工程协作闭环

### 标准并发开发流水线（Git 仓库）
1. **按需侦察与契约**：仅上下文不足时侦察；≥5 文件、日志/历史及根因审计交 `Terra xhigh` / `Sol high`，≤10 秒、≤2–3 文件微探测可交 `Hydrogen`。已知的小文档或单文件修改不强制侦察；有并发依赖时由掌教锁定 ≤30 行共享契约。
2. **共享资源单点串行**：依赖安装（`npm/pip/cargo install`）、lockfile 修改、数据库迁移、共享测试端口、整包构建**严禁多路并发争抢**——由掌教先统一就绪环境，工单明令禁止并发力工私自改共享环境或常驻起服务。
3. **按工作量拆单与隔离施工**：
   - **拆单优先**：仅当后端、非视觉前端、文档或测试有足够独立工作量值得多次冷启动时，才将 2–4 个不重叠文件集合并行交 `codex-sol`；不要为两个微小修改拆出两个力工；
   - **同仓强耦合写代码**：外门 **≤ 4 路**（`Sol high` 建议 ≤ 2–3 路），文件零重叠可直接并发；隔离并行分支用 **`--worktree` / `-Worktree`**，但重叠路径仍须单一写者并串行，不能靠 worktree 隐藏写冲突；
   - **零耦合独立批量**（独立脚本/文档/单测/批量生图/只读审查）：外门常规 **6 路**，大批量可拉到 **8–10 路**（遇 429 由掌教队列有界退避、减少并发并限制重试；启动器不内置此调度）；
   - **内门 AGY 池**（灵使 / 化身 / 浏览器）：遵守全局规则 `antigravity-subagent-dispatch.md`（平时 2，独立 3 份批量临时 3），并与外门错峰流水线接力（外门先交工、内门先初检，不干等）。
4. **机器门禁 → 双路 GPT 收口 → diff 把关 → 收口清理**：
   - 力工按任务跑通工单指定检查：代码改动运行相关测试/构建，文档检查链接、锚点和示例；集成完成后须对集成结果运行适用检查并通过，才进入最终 AI 审查。审查交接记录实际审查的 commit SHA、分支和 diff 范围；签署验收前若后续集成或返工修改代码，须重跑受影响检查并对后续改动进行增量审查；
   - **仅重大代码改动或代码发版收尾走双 GPT**：`Terra max` 补齐缺失测试并通过后，`Sol high` 只读红队；覆盖完整则不重复写测试。纯文档变更与日常小改动走 `Terra xhigh` 只读审查；
   - worktree 力工须在交接中报告 `WORKTREE_PATH`、`BASE_COMMIT`、修改文件及未跟踪文件；掌教逐个检查 worktree 内容，串行集成至主检出，运行集成验证，再清理临时 worktree；普通力工也需检查 `-OutputFile` 与 diff；
   - **授权边界**：本地改代码与跑测试属于默认施工授权；`git commit`、`git push`、部署、删库、调用真实线上/付费外部接口必须有用户显式授权。

---

## 4. 复用 vs 抛弃黄金寿命表 & 防套娃锁

核心判据：**旧上下文的有效记忆，是否大于脏噪音 + 锚定偏见 + 重复计费？**
- **必复用（`resume` / `send_message`）**：① 同任务 1–3 处定向返工；② 同模块紧邻补单测/收尾；③ 同图 2–3 轮局部精修；④ 同视频/同大文档紧邻追问。
- **必抛弃（换干净新兵）**：① 同一问题连卡 2 轮（破除 Sol 钻牛角尖）；② 切任务或换文件所有权；③ 生图满 3 轮 / 换新批次媒体 / 经历长报错刷屏；④ 首轮理解即跑偏。

| 角色 | 推荐复用边界 | 强制抛弃红线 |
|---|---|---|
| **太微掌教**（本尊） | 阶段内持续（零媒体入栈） | 完成独立阶段 / 累计回收 ≥4–5 轮外包或子代理 / ~150K–200K → 提醒 `/compact` 或新开会话 |
| **太微化身**（`neon-executor`） | 前端同模块精修/返工或同专题追问 1–2 轮 | 换页面/换专题/换新媒体 **必抛** |
| **烈阳剑尊**（`Sol` 代码） | 同子任务定向返工 1–2 轮（`codex-sol` 需首轮带 `-Persist`） | 连卡 2 轮 / 换子任务 / 日志过脏 **必抛** |
| **烈阳剑尊**（`Sol` 生图） | 同 1 张图微调最多 2–3 轮（`codex-sol` 带 `-Persist`） | 满 3 轮或画新图 **必抛**（需精修则带最佳图 `-Image` 开新会话） |
| **清风灵使**（`hydrogen-executor`） | 同专题侦察/同批视觉初检 2–3 轮 | 换专题 / 累计吃过 >4–5 张图 **必抛** |
| **厚土阵师**（`Terra xhigh/max`） | 副手常规审查/杂活（`xhigh`）或后端脚本返工（`max`）1–2 轮 | 完事或连卡 2 轮 **必抛** |
| **微月杂役**（`Luna xhigh`） | 不复用 | 用后结束（`codex-sol` 默认 `--ephemeral`） |

表中的 `-Persist` / `--ephemeral` 仅指 `codex-sol`；cospan 的 Codex `send` 自动持久化会话。超过保留期后，`codex-gc` 可回收符合条件的底层 `codex_exec` rollout，即使 cospan 的任务记录仍可见。

**三重防套娃锁（默认生效，不动 `~/.codex/config.toml`）**：`codex-sol` 自动附加 `-c agents.max_depth=0 -c agents.max_threads=1 --disable multi_agent --disable multi_agent_v2` 并覆写 `developer_instructions` 禁止开子代理。除非用户明确授权单兵带队，否则严禁传 `-AllowSubagents`。

---

## 5. `codex-sol` 派工与 `codex-gc` 安全回收速查（Windows & macOS 双平台通用）

本机已装 `cospan` 时，常规任务默认优先走受限 `cospan`；未安装时使用零额外依赖的 `codex-sol` + `codex-gc`，特殊任务仍必须走 `codex-sol`（见下）。工单统一写入 `<Artifact Directory Path>/scratch/sol-tasks/<task>.prompt.md`（模板见 [references/prompt-templates.md](references/prompt-templates.md)）；使用 `codex-sol` 时异步调用（`WaitMsBeforeAsync: 5000`）。

- **Windows**：直接调用 `codex-sol` / `codex-gc`（位于 `%USERPROFILE%\.local\bin\`）；若新机尚未安装，可直接使用本 Skill 内置的 `python3 scripts/codex-sol.py` 或将 `scripts/win/*` 复制到 `%USERPROFILE%\.local\bin\`。
- **macOS / Linux**：导入 Skill 后可直接调用 `python3 <skill_dir>/scripts/codex-sol.py` 和 `python3 <skill_dir>/scripts/codex-gc.py`（无需额外依赖）；推荐运行一次 `bash <skill_dir>/scripts/install-mac.sh` 安装到 `~/.local/bin/codex-sol` 和 `~/.local/bin/codex-gc` 以便全局前缀放行。Python 版同时兼容 `--prompt-file` 与 `-PromptFile` 参数风格。

### 可选高速通道：cospan 双通道协作

安装 [cospan](https://github.com/keli-wen/cospan)（Node.js ≥ 20）后，常规 `Terra xhigh`、`Sol medium/high`、`Luna xhigh` 默认优先走 AGY **CLI**，必须从当前 Antigravity 工作区目录运行，不要 `cd` 到 `/tmp` 或 `scratch/`，才能让任务实时显示在 `Cospan` 侧栏（`cospan_board`）；直接将目标仓库作为 AGY 项目打开可最大化侧栏覆盖。每次 `send` / `continue` 必须显式传 `--restricted`；`~/.cospan/config.json` 的 `{"permissions": "restricted"}` 仅作纵深防护，不能替代命令参数，因为工作区或目标配置可能覆盖全局值。标准命令：新派 `cospan send --to codex --model <terra|sol|luna> --effort <medium|high|xhigh> --restricted [--readonly] [--wait] --prompt-file <task.prompt.md>`；续办 `cospan continue <id> --restricted [--wait] --prompt-file <task.prompt.md>`。未建命令链接时用 `node ~/.cospan/repo/bin/cospan.mjs` 代替 `cospan`。可并行任务优先同轮异步 `send`（不加 `--wait`）后用 `cospan wait <id1> <id2> --timeout 10m` 合并回收（默认超时 100s，超时返回退出码 2 时继续 `wait` 至落定），减少主会话空等回调与缓存失效；也可按需用 `observe`。

- **必须走 `codex-sol`**：`Terra max`（cospan 将 `max` 降为 `xhigh`）、`--worktree`、`--image`（包括多参考图生成）、**写入当前工作区之外目录**（如 `--add-dir` 或直接向 `<Artifact Directory Path>/scratch/` 落盘产物；`cospan --restricted` 的 Codex 沙箱固定为 `workspace-write` 且无 `--add-dir` / `--work-dir`；跨目录只读侦察和审查在可读时仍优先走 `cospan --readonly --restricted`）、需要严格三重防套娃锁或墙钟 + 静默双超时，以及不安装 Node.js ≥ 20 的零额外依赖环境。高风险或长任务、全局启用 Codex multi-agent 的环境也用 `codex-sol`；cospan 不注入上述锁或双超时。
- **派发和续办约束**：每份 cospan 提示词都写 `Do not spawn subagents.`；每次 `send` 和 `continue` 都显式传 `--restricted`。所有只读侦察、审计和审查的 `send` 必须同时传 `--readonly --restricted`；仅 `--restricted` 是 workspace-write。`continue` 继承原任务的只读或可写模式：只读任务仅续办只读追问，修复须新建可写的 `--restricted` 任务；可写任务可续办返工。验收须同时检查 `wait` / `--wait` 的退出码和结构化 `STATUS` / `VERDICT`，退出 0 且 `BLOCKED` 仍不算完成。本机已装 `cospan` 但因上述边界改走 `codex-sol` 时，派发汇报须顺带注明原因（例如「走 `codex-sol`：需写入工作区外 `scratch/`，不进 Cospan 看板」）。
- **持久会话回收**：cospan 的 Codex `send` 会产生 `codex_exec` / `exec` 会话，定期用 `codex-gc` 先预览、再按授权回收超过保留期的已识别 CLI 会话；它保护 Codex Desktop，`~/.cospan/trajectories/` 由 cospan 另行管理，`codex-gc` 不删除该目录。

### 关键机制与约束
- **模型与目录**：`codex-sol` 支持完整模型名及 `sol` / `terra` / `luna` 别名；目标为非 Git 目录（如 `scratch/` 或未初始化目录）时传 `-SkipGitCheck` / `--skip-git-check`。
- **默认即焚 `--ephemeral`**：不写 `~/.codex/sessions` 几十 MB 垃圾日志；仅预计需 1–2 轮同会话返工时才显式传 **`-Persist` / `--persist`**；
- **包装器参数约束**：`codex-sol` 的 `--worktree` 自动持久化，包装器拒绝它与 `--session-id` 或 `--ephemeral` 同用；包装器也拒绝 `--persist` 与 `--ephemeral` 同用。这些限制属于包装器，不能推断为原生 CLI 的限制；
- **`-SessionId` / `--session-id`（`resume`）**：不可覆盖 `-Sandbox` 或 `-AddDir`（需要改沙箱请起新会话，`codex-sol` 会直接拦截报错）；
- **多路径传参**：支持用分号拼接多个 `-Image` 或 `-AddDir`（如 `-Image "a.png;b.png"`），macOS/Python 版也支持重复传 `--image a.png --image b.png`；
- **原子交工发布与路径防呆**：`codex-sol` 启动前拦截同路径（`OutputFile` 与 `PromptFile`/`Image` 冲突）与符号链接目标，**绝不预删已有文件**；运行期写唯一 `.tmp`，仅 `exit 0` 后原子落盘，失败自动删 `.tmp` 并保留原文件（每个力工及每次尝试必须使用不同 `--output-file`；验收同时检查启动器 `exit 0` 和交工单的 `STATUS` / `VERDICT`，`STATUS: BLOCKED` 即使退出码为 0 也不算完成）；
- **Desktop 100% 免疫缓存回收（`codex-gc`）**：Python 与 Windows 版均读取 `CODEX_HOME`（默认 `~/.codex`），报告中打印实际 `Codex Home`；默认 `DRY_RUN`，传 `-Apply` / `--apply` 才删除。扫描及删除前检查各级祖先，拒绝符号链接和 Windows 重解析点/联接点；会话和生图缓存仅回收已证明 CLI 归属且超过保留期的目标，保护 Desktop 会话、归档与生图、项目工作区、`auth.json`、`config.toml` 和 SQLite 数据库。另行显式启用 `--include-scratch` / `-IncludeScratch` 时，`scratch/sol-tasks` 下的 `.md`、`.txt`、`.json`、`.log`、`.tmp` 文件按路径、扩展名和 `--scratch-days` / `-ScratchDays` 年龄阈值判定过期并删除，不要求 CLI 归属证明。

```powershell
# ===== Windows (PowerShell) =====
# -Model 支持 sol / terra / luna；非 Git 目录加 -SkipGitCheck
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
# --model 支持 sol / terra / luna；非 Git 目录加 --skip-git-check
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
3. **显式写明按任务需要的测试、检查命令与非交互参数**，以及**原地打转熔断器**（同一报错最多尝试 2 次，第 2 次同根因失败立刻停手报 `STATUS: BLOCKED`）。
4. **内置生图（零媒体进掌教）**：剑尊内置 `image_gen` 单次最多 5 张参照图、不带精确像素参数（指定比例/构图，如需精确像素显式授权本地等比缩放；≥6 参照图需用户显式授权 API 模式），生成后由剑尊 `view_image` 自检搬运并只回纯文本交工单 → 常规复核交 `清风灵使` → 核心大片终审再交 `太微化身`。
