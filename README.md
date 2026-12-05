<div align="center">

**简体中文** · [English](README.en.md)

# ⚔️ Antigravity Codex Commander

**用已有的 Antigravity 和 ChatGPT 订阅，拼出一支分工明确的 AI 开发小队，不再额外花钱买 API Key。**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)
![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Linux%20%7C%20Windows-111?style=flat-square)
![Subscription](https://img.shields.io/badge/Codex-ChatGPT%20subscription-111?style=flat-square)

[解决什么问题](#它解决什么问题) · [怎么装](#怎么装最省事的办法) · [分工一览](#角色怎么分工) · [适合/不适合](#适合谁--不适合谁) · [常见问题](#常见问题) · [关于](#-关于)

<img src="assets/hero-promo-zh.png" alt="Antigravity Codex Commander 两份订阅组成 AI 开发团队" width="100%">

</div>

## 它解决什么问题？

写大项目时，单靠一个模型干所有活，既容易贵，也容易偏科：有的擅长审美和架构，有的啃后端、写测试、挑代码里的问题更稳。与其再买一堆 API Key，不如把手头已有的 Antigravity 和 ChatGPT 订阅合编起来，让它们各干擅长的事。

- **一个入口说需求**：在 Antigravity 提任务，主会话负责拆解、协调和审阅结果。
- **视觉和代码分工**：Gemini 负责视觉基础与架构，Codex 订阅池处理后端、非视觉逻辑、测试和文档。
- **换个模型挑刺**：按改动风险安排检查与审查；重大代码改动或发版在必要测试通过后进行只读红队审查。
- **工具把边界守住**：`codex-sol` 提供防套娃、超时和原子交工；`codex-gc` 先预览清理，保护 Desktop 会话。

<!-- 发布小红书/公众号或视频讲解后在此补充真实链接 -->

## 怎么装？（最省事的办法）

**准备好**：已安装并登录 Google Antigravity（主会话推荐 Gemini 4 Neon High）；已安装 OpenAI Codex CLI（`npm i -g @openai/codex` 或 Codex Desktop）并通过 `codex login` 登录有 ChatGPT 订阅的账号。此工作流使用已有订阅，不需要另买 API Key；Python 3 是 macOS / Linux 安装脚本的前提。

按系统复制下面的步骤；可选的第 3 步会同步配套角色和全局派发规则。

### 方式 A：macOS / Linux（推荐）

```bash
# 1. 克隆到 Antigravity 全局技能目录（或通过 cc-Switch 直接导入本仓库）
git clone https://github.com/Daytimeflow/antigravity-codex-commander.git \
  ~/.gemini/config/skills/antigravity-codex-commander

# 2. 一键安装 ~/.local/bin/codex-sol 与 ~/.local/bin/codex-gc（纯 Python 3 标准库，零依赖）
bash ~/.gemini/config/skills/antigravity-codex-commander/scripts/install-mac.sh

# 3. （可选）同步配套的 AGY 子智能体与全局派发规则
mkdir -p ~/.gemini/config/agents ~/.gemini/config/rules
cp ~/.gemini/config/skills/antigravity-codex-commander/agents/*.md ~/.gemini/config/agents/
cp ~/.gemini/config/skills/antigravity-codex-commander/rules/*.md ~/.gemini/config/rules/
```

### 方式 B：Windows (PowerShell 7)

> [!NOTE]
> `codex-sol.ps1` 和 `codex.cmd` 需要原生 `codex.exe`：前者支持 Codex Desktop、PATH 或 `CODEX_CLI_BIN`，后者只查 PATH 与 Codex Desktop（不读取 `CODEX_CLI_BIN`）。如果 npm 仅安装了命令 shim，可将 `CODEX_CLI_BIN` 指向原生二进制并直接验证；也可进入克隆的仓库根目录，改用 Python 启动器 `python3 scripts/codex-sol.py` 和 `python3 scripts/codex-gc.py`。

```powershell
# 1. 克隆到 Antigravity 全局技能目录
git clone https://github.com/Daytimeflow/antigravity-codex-commander.git `
  "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander"

# 2. 安装 Windows 启动器与回收器到 ~/.local/bin（请确保 %USERPROFILE%\.local\bin 在 PATH 中）
New-Item -ItemType Directory -Path "$env:USERPROFILE\.local\bin" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\scripts\win\*" `
  "$env:USERPROFILE\.local\bin\" -Force

# 3. （可选）同步配套 AGY 子智能体与全局派发规则
New-Item -ItemType Directory -Path "$env:USERPROFILE\.gemini\config\agents","$env:USERPROFILE\.gemini\config\rules" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\agents\*.md" "$env:USERPROFILE\.gemini\config\agents\" -Force
Copy-Item "$env:USERPROFILE\.gemini\config\skills\antigravity-codex-commander\rules\*.md" "$env:USERPROFILE\.gemini\config\rules\" -Force

# 4. 验证安装：按实际环境选择对应命令
codex --version  # PATH 或 Codex Desktop 中有原生 codex.exe 时
& $env:CODEX_CLI_BIN --version  # 使用 CODEX_CLI_BIN 时直接验证
codex-gc  # 默认安全预览
# Python 备用方式（先进入克隆的仓库根目录）
python3 scripts/codex-sol.py --help
python3 scripts/codex-gc.py --help
```

### 首次使用：怎么触发，怎么看是否跑通？

在 Antigravity 中输入 `/antigravity-codex-commander`，再描述任务，例如：

```text
实现一个带 API、管理页面和测试的功能，完成后检查截图并审查代码。
```

观察主会话是否识别并按任务拆解、派发；具体调用与输出取决于任务和本地配置。终端运行 `codex-gc` 应显示 `DRY_RUN` 和实际 `Codex Home`，这是清理预览，不会执行删除。若命令找不到，检查安装及 PATH；这不是模型任务已完成的证明。

<details>
<summary><strong>权限设置与旧版升级</strong></summary>

在 AGY **Settings → General → Global Permissions → Allow** 中可按需添加 `codex-sol`、`codex-gc`、`cospan`，直接填命令名，UI 会保存为 `command(...)` 规则。本仓库由 `codex-sol-commander` 更名而来，`codex-sol` / `codex-gc` 名称与参数不变，已有 Allowlist 和脚本无需改动。

</details>

<details>
<summary><strong>可选：Cospan 实时侧栏与配对规则</strong></summary>

**策略大脑（本 Skill） + 传输总线（Cospan）**：零依赖的 `codex-sol` + `codex-gc` 开箱即用；安装 [Cospan](https://github.com/keli-wen/cospan) 后，常规任务默认优先从当前 AGY 工作区目录运行 `cospan`，让实时任务显示在侧栏（`cospan_board`）；未安装时回退到 `codex-sol`。Cospan 还支持批量 `send` / `wait`、按任务 `observe` / `continue`，以及更多 CLI（`dsh` / `claude` / `grok`）。

| 场景 | 走哪条通道？ |
|---|---|
| 常规 `Terra xhigh`、`Sol medium/high`、`Luna xhigh` | 已安装时默认优先从当前工作区目录运行 `cospan` CLI，让 AGY `Cospan` 侧栏实时显示；未安装时回退到零依赖 `codex-sol`。每次显式传 `--restricted`，只读任务另加 `--readonly` |
| `Terra max`、`--worktree`、`--image`（包括多参考图） | 留给 `codex-sol`（Cospan 会将 `max` 降为 `xhigh`，且不传递上述 worktree / image 参数） |
| 需要写入当前工作区外目录（如 `--add-dir` / 向 `scratch/` 落盘） | 留给 `codex-sol`（`cospan --restricted` 固定为 `workspace-write` 且无 `--add-dir` / `--work-dir`）；跨目录只读侦察和审查在可读时仍优先用 `cospan --readonly --restricted`。直接将目标仓库作为 AGY 项目打开可让常规任务留在侧栏；已装 Cospan 却回退时注明原因 |
| 严格防套娃、墙钟 + 静默双超时 | 留给 `codex-sol`（高风险、长任务或全局开启 Codex multi-agent 时必选） |
| 无 Node.js ≥ 20 的默认环境 | 直接用 `codex-sol` + `codex-gc`，无需安装 Cospan |
| 清理过期 Codex CLI 会话 | 用 `codex-gc` 先预览、授权后回收；Cospan 的 `~/.cospan/trajectories/` 另行管理 |

### 安装与最小上手（macOS / Linux，需 Node.js ≥ 20 与已认证的 Codex CLI）

```bash
node --version
git clone https://github.com/keli-wen/cospan.git ~/.cospan/repo
node ~/.cospan/repo/bin/cospan.mjs install --host agy

# 合并写入 {"permissions": "restricted"}，不覆盖已有配置键；无文件时自动创建
node -e 'const fs = require("fs"), p = process.env.HOME + "/.cospan/config.json"; const c = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, "utf8")) : {}; if (!c || typeof c !== "object" || Array.isArray(c)) throw Error("config must be an object"); c.permissions = "restricted"; fs.writeFileSync(p, JSON.stringify(c, null, 2) + "\n");'
node ~/.cospan/repo/bin/cospan.mjs doctor --check

# 可选：创建命令链接（目标已存在时请先检查，切勿盲目覆盖）
mkdir -p ~/.local/bin
ln -s ~/.cospan/repo/bin/cospan.mjs ~/.local/bin/cospan
```

常用调度示例（未建命令链接时将 `cospan` 替换为 `node ~/.cospan/repo/bin/cospan.mjs`，并将尖括号占位符替换为实际任务 ID）：

```bash
cospan send --to codex --model terra --effort xhigh --restricted --readonly --prompt-file review.prompt.md  # <review-id>
cospan send --to codex --model sol --effort medium --restricted --prompt-file implementation.prompt.md  # <work-id>
cospan wait <review-id> <work-id>  # 批量等待
cospan observe <review-id>
cospan continue --id <work-id> --restricted --prompt-file rework.prompt.md --wait
cospan send --to codex --model terra --effort xhigh --restricted --prompt-file review-fixes.prompt.md  # 审查后新建可写修复任务
```

**配对 Cospan 的 4 条硬规则：**

- **每次都显式传 `--restricted`**：Cospan 默认是 `unrestricted`，且目标或其他配置层可能覆盖全局 `~/.cospan/config.json`（配置示例为 `{"permissions": "restricted"}`，已有文件请合并勿覆盖）。每次 `send` / `continue` 必须显式传 `--restricted`，只读审查/侦察另加 `--readonly`，并在提示词中写入 `Do not spawn subagents.`。
- **AGY 走 CLI + 侧栏，不走 MCP**：`install --host agy` 安装的是 CLI skills 与实时侧栏 `cospan_board`；重载 AGY 即可看到侧栏。在 AGY 中通过 CLI 调用 Cospan，而非 Cospan MCP 工具。
- **`continue` 继承原任务的只读/可写模式**：可写任务可续办可写返工，只读审查只能续办只读追问；要把只读审查发现的问题改掉，必须新建一条可写的 `--restricted` 任务（如上例最后一行）。
- **验收与生命周期边界**：验收必须同时核对 `wait` / `--wait` 退出码与结构化 `STATUS` / `VERDICT`（仅退出 `0` 不代表成功）。Cospan 的 Codex `send` 会持久化 `codex_exec` 会话，`codex-gc` 可识别符合保留条件的 CLI 会话并保护 Desktop；注意 Cospan 不具备 `codex-sol` 的硬防套娃与双层超时。

</details>

<details>
<summary><strong>独立 CLI、参数与缓存回收</strong></summary>

就算不用 Antigravity，也可以把本仓库的 **`codex-sol`** 和 **`codex-gc`** 当作独立的跨平台 Codex CLI 生产封装来用——自带防套娃、防大 Prompt 卡死、并发 worktree 与安全清理缓存：

`codex-sol` 支持完整模型名及 `sol` / `terra` / `luna` 别名；目标是非 Git 目录（如 `scratch/`）时传 `--skip-git-check` / `-SkipGitCheck`。

```bash
# macOS / Linux（运行 scripts/install-mac.sh 后，或直接 python3 scripts/codex-sol.py）

# 1. 派发后端开发任务（默认 --ephemeral 即焚 + 三重防套娃 + 30m/10m 双层超时）
codex-sol --prompt-file task.prompt.md --work-dir /path/to/repo --output-file task.handoff.md --effort medium

# 2. 启用独立 Git Worktree 并发施工（互不污染工作区）
codex-sol --prompt-file modA.prompt.md --work-dir /path/to/repo --output-file modA.handoff.md --effort medium --worktree

# 3. 快速只读 PR / git diff 审查（Terra xhigh：106 tok/s，可维护性评分最高）
codex-sol --prompt-file review.prompt.md --work-dir /path/to/repo --output-file review.handoff.md --model gpt-6.1-terra --effort xhigh --sandbox read-only

# 4. 预览 CLI 会话与生图缓存清理（先核对报告中的实际根目录）
codex-gc --image-days 7 --session-days 7 --include-scratch   # 默认安全预览（不删任何文件）
codex-gc --apply --image-days 7 --session-days 7             # 确认后执行回收
```

```powershell
# Windows (PowerShell 7)
codex-sol -PromptFile task.prompt.md -WorkDir C:\path\to\repo -OutputFile task.handoff.md -Effort medium
codex-sol -PromptFile modA.prompt.md -WorkDir C:\path\to\repo -OutputFile modA.handoff.md -Effort medium -Worktree
codex-sol -PromptFile review.prompt.md -WorkDir C:\path\to\repo -OutputFile review.handoff.md -Model gpt-6.1-terra -Effort xhigh -Sandbox read-only
codex-gc -ImageDays 7 -SessionDays 7 -IncludeScratch         # 安全预览
codex-gc -Apply -ImageDays 7 -SessionDays 7                  # 确认回收
```

</details>

<details>
<summary><strong>深入架构、模型路由与六大护栏</strong></summary>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/social-preview.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/architecture-banner.light.png">
  <img src="assets/social-preview.png" alt="Antigravity Codex Commander 多模型调度架构" width="100%">
</picture>

<p align="center"><sub>矢量架构图源文件：<a href="assets/architecture-banner.svg">深色 SVG</a> · <a href="assets/architecture-banner.light.svg">浅色 SVG</a></sub></p>

### 完整 Mermaid 调度流程图

```mermaid
flowchart TD
    U["用户需求 / 业务目标"] --> C["L0 主控架构师 (太微掌教) · Gemini 4 Neon High\n纯总控不操刀：拆架构 / 定契约 / 审 diff / 零媒体入栈"]

    C -->|"前端视觉 / CSS / 设计系统主力\n高风险架构 & 核心视觉终审"| N["L1 前端视觉主力 / 终审 (太微化身)\nneon-executor · 审美 40.0"]
    C -->|"看图视觉初检 / 极速探路 / 样式微调\n(AGY 内门池 ≤2~3)"| H["L3 看图初检 / 极速探路 (清风灵使)\nhydrogen-executor · 91 tok/s · 审美 36.0"]

    C -->|"codex-sol (ChatGPT 订阅池 · 后端/逻辑/测试/文档主力)\n工作量足够时并发；worktree 仍须单一写者"| W{"Codex CLI 外门军团\n三重防套娃 + 默认即焚 + 双层超时 + Worktree"}

    W -->|"日常 PR/diff 审查 · 纯文本审计\n单点修复 · README/CHANGELOG"| TX["L4 常规审查 / 杂活副手 (厚土阵师·副手)\nGPT-6.1 Terra (xhigh) · 可维护性 64.0"]
    W -->|"复杂后端 / SQL / ETL\n核心代码重大改动或代码发版时补齐所缺单测与回归测试"| TM["L4 后端基建 / 单测主力 (厚土阵师·筑)\nGPT-6.1 Terra (max) · 后端 56.6"]
    W -->|"后端开发 · 前端非视觉逻辑(API/状态/单测)\n工程脚本 · 订阅生图"| SM["L2 后端与非视觉主力 (烈阳剑尊·中境)\nGPT-6.2 Sol (medium) · 后端 63.0 · 内置 image_gen"]
    W -->|"疑难 Bug 攻坚\n核心代码重大改动或代码发版：测试后只读红队"| SH["L2 攻坚 / 红队 (烈阳剑尊·高境)\nGPT-6.2 Sol (high) · 后端 64.3 · 推理 90"]

    TX & TM & SM & SH -->|"仅回传纯文本交工单 (-o)\n+ git diff 验收"| C
    H & N -->|"仅回传简洁纯文本交工单"| C
```


### 📊 五核心 + 一备用：数据驱动路由

路由默认映射基于公开多维编码评测（[modeldial.com](https://modeldial.com/leaderboard/coding) Coding Leaderboard v2，2026-11 基准）与千步实战调优，坚持一条硬拆轨原则：**主会话不操刀 · 前端视觉归 Gemini Neon · 后端 / 前端非视觉逻辑 / 单测 / 纯文本杂活与红队全量交 Codex CLI 并行吃满**。

> **模型解耦**：下表是当前默认基准映射；`codex-sol` 原生支持 `--model` / `--effort`，未来 Codex CLI 上新任意模型都能无缝切换。括号内为可选中文「仙侠风味代号」，团队沟通可直接用工程角色或模型名。

| 层级与工程角色 | 模型与档位（可选代号） | 速度 | 核心强项 | 避坑红线 | 最佳战场 |
|---|---|---:|---|---|---|
| **L0 主控架构师** | **Gemini 4 Neon (High)** 主会话<br>*（太微掌教）* | 57 tok/s | 可维护性 **59.0** · 审美 **40.0** · 推理 **90.0** | **除 `scratch/` 与 ≤10 行急修外禁直改仓库文件**，零图片/零视频入栈 | 架构拆解、共享契约、并发拆单编排、审 `git diff`、拍板验收 |
| **L1 前端视觉主力 / 终审** | **`neon-executor`** *(inherit)*<br>*（太微化身）* | 57 tok/s | 同主控级 **审美 40.0** · 可维护性 **59.0** · 独立上下文 | 严禁包揽前端 API/状态/单测、纯文本文档/CHANGELOG 或常规后端 | **前端视觉层（Design Token / CSS / 布局 / 核心视觉组件）**；高风险架构与核心视觉终审 |
| **L2 后端与非视觉主力 / 红队** | **GPT-6.2 Sol** (`medium` / `high`)<br>*（烈阳剑尊）* | 51 tok/s | 后端 **64.3** · 工程执行力极强 · 内置 `image_gen` | **审美弱（25–27），禁主导前端 UI/CSS**；锁死不超 `high` | `medium`：后端开发重构、**前端非视觉逻辑（API/状态/Mock/单测）**、订阅生图<br>`high`：疑难排查、**核心代码重大改动或代码发版：测试后只读红队** |
| **L3 看图初检 / 极速探路** | **`hydrogen-executor`** *(flash)*<br>*（清风灵使）* | **91 tok/s** | 极速近两倍速 · **审美 36.0** · 代码边界理解强 | **禁截胡后端/服务层修复、测试脚本、纯文本代码审计与文档编写** | 实测截图视觉初检、≤10 秒且 ≤2–3 文件微探测、1–2 文件 UI 样式微调 |
| **L4 审查副手 / 杂活与单测** | **GPT-6.1 Terra** (`xhigh` / `max`)<br>*（厚土阵师）* | **106 / 76 tok/s** | **`xhigh` 可维护性 64.0（高出 Sol 12 分）且半价**；`max` 后端 **56.6** | **审美极弱（21.0），不设计 UI/CSS；常规页面仅用锁定 Token/组件**；审查绝不开 `max` | **`xhigh`**：日常 PR/diff 审查、纯文本审计、后端/测试单点修复、README/CHANGELOG 与杂活脚本<br>**`max`**：复杂后端/SQL/ETL、**核心代码重大改动或代码发版时补齐所缺前后端单测与回归测试** |
| **备用机械批处理** | **GPT-6 Luna** (`xhigh`)<br>*（微月杂役）* | **185 tok/s** | 极速极低成本 | 仅限零逻辑机械活（用 `xhigh` 非 `max`） | 批量重命名、纯模板格式转换 |

### ⚡ 纯文本优先分流（GPT-First Offload）

- **深度侦察**：≥5 文件阅读、日志/历史考古与根因审计交 `Terra xhigh`，复杂根因交 `Sol high`，回传 ≤30 行结构化交接；`Hydrogen` 专注截图初检、≤10 秒且 ≤2–3 文件微探测及 CSS 微调。
- **视觉基础与批量页面**：`neon-executor` 负责 Design Tokens、主题 CSS、核心布局与 1–2 个旗舰参考页面；其余 CRUD/表单/表格页仅复用锁定 Token/组件（不新造 CSS/配色），连同 API、TS 类型、状态/适配器、Mock、Vitest/Playwright 测试及构建脚本按文件单一写者并行交 `Sol medium` / `Terra max`；`Hydrogen` 截图初检，仅发现视觉缺陷时定向交 Neon 润色。
- **草稿先行**：设计文档、PRD、共享契约、迁移计划、审查包及超过 30 行的 README/CHANGELOG，先由 `Sol high`（架构/红队规格）或 `Terra xhigh`（文档/变更日志）起草，主控审阅定稿。
- **常驻默认**：本机安装 `codex-sol` 或受限 `cospan` 后，[常驻派发规则](rules/antigravity-subagent-dispatch.md)会在普通会话中也默认把重纯文本工程分流至 GPT 订阅池。

### 🛡️ 六大生产级护栏

1. **三级代码审查漏斗（省 60%+ 核心额度）**
   - ① 按任务运行确定性检查 → ② `Terra xhigh` 初筛文本/代码，`Hydrogen` 初筛截图 → ③ **仅重大代码改动或代码发版**：`Terra max` 先补齐所缺测试并通过，再由 `Sol high` 执行跨模型只读红队审查（覆盖已足则跳过重复写测试）；纯文档变更仅走 `Terra xhigh` 审查；高风险架构/安全或多模态终审再升级交 Neon。
   - 最终审查前须通过集成结果的适用检查并记录审查快照；签署验收前若后续集成或返工改动了代码，必须重跑受影响检查并做增量复审。
2. **三重硬防套娃锁（零侵入 `~/.codex/config.toml`）**
   - 每次调用自动注入 `--disable multi_agent --disable multi_agent_v2 -c agents.max_depth=0 -c agents.max_threads=1` 并覆写 `developer_instructions`，彻底杜绝 `codex exec` 继承 Codex Desktop 全局子代理配置而触发递归雪崩。
3. **双层长跑防误杀超时（允许重活长跑，只杀真僵尸）**
   - 单调时钟双计时器：**总墙钟默认 `1800s`（30 分钟，传 `0` 不限）** + **静默挂死检测默认 `600s`（10 分钟零输出才强杀进程树并返回 `exit 124`）**，全并发异步读写 `stdin/stdout/stderr`，根治 Windows / macOS 大 Prompt 管道死锁。
4. **原子交工发布 & 防钻牛角尖熔断**
   - 启动前先校验同路径（拦截 `OutputFile` 指向 `PromptFile` 或参考图）与符号链接，且**绝不预删已有文件**；运行期写入每轮唯一 `.tmp`，仅 `exit 0` 后原子替换到 `-OutputFile`，失败自动清理 `.tmp`（每个力工及每次尝试使用独立输出路径，验收须同时核对 `exit 0` 与交工单 `STATUS` / `VERDICT`，`BLOCKED` 不算完成）。工单模板内置「同根因报错最多 2 次熔断」与「两轮卡死换新兵」。
5. **源头默认即焚 + Desktop 100% 免疫缓存回收器（`codex-gc`）**
   - `codex-sol` **默认 `--ephemeral`**，不制造几十 MB 含 Base64 图片的会话垃圾（仅需 `resume` 时显式传 `--persist`；`--worktree` 自动持久化）。
   - Python 与 Windows 版 **`codex-gc`** 均读取 `CODEX_HOME`（默认 `~/.codex`），并在报告中打印实际 `Codex Home`。默认 `DRY_RUN`（显式传 `--apply` / `-Apply` 才真正删除）；扫描及删除前逐级校验祖先目录，拒绝符号链接与 Windows 重解析点/联接点。
   - 会话和生图缓存仅回收**已证明 CLI 归属**且超过保留期的目标，严格保护 Codex Desktop 会话、归档与生图、项目工作区、`auth.json`、`config.toml` 和 SQLite 数据库。另行启用 `--include-scratch` / `-IncludeScratch` 时，`scratch/sol-tasks` 下 `.md`、`.txt`、`.json`、`.log`、`.tmp` 文件按路径、扩展名和 `--scratch-days` / `-ScratchDays` 年龄阈值判定过期并删除，不要求 CLI 归属证明。
6. **精简核心 + 垂直领域插件即插即用**
   - 核心 [SKILL.md](SKILL.md) 保持 100% 通用软件工程视角；特定垂类规范（如视频制作、量化、爬虫）按需放到 `references/domain-*.md` 挂载，互不污染日常开发上下文。

</details>

<details>
<summary><strong>仓库结构、适用边界与贡献</strong></summary>

入口：[SKILL.md](SKILL.md) · [工单模板](references/prompt-templates.md) · [安装脚本](scripts/install-mac.sh) · [Windows 脚本](scripts/win/) · [派发规则](rules/antigravity-subagent-dispatch.md) · [MIT License](LICENSE)。

### 仓库结构

```text
antigravity-codex-commander/
├── README.md                                  # 中文主文档
├── README.en.md                               # English documentation
├── LICENSE                                    # MIT 开源协议
├── SKILL.md                                   # Antigravity 指挥官主 Skill（通用多模型编排规范）
├── assets/
│   ├── hero-promo-zh.png
│   ├── hero-promo.png
│   ├── architecture-banner.svg
│   ├── architecture-banner.light.svg
│   ├── social-preview.png
│   └── architecture-banner.light.png
├── references/
│   └── prompt-templates.md                    # 5 套标准工单模板（开发 / 审查 / 生图 / 返工 / 终审）
├── agents/                                    # 配套 AGY 子智能体模板
│   ├── hydrogen-executor.md                   # 快刀 / 视觉初检（Gemini 4 Hydrogen High）
│   └── neon-executor.md                       # 前端主力 / 终审（Gemini 4 Neon High）
├── rules/
│   └── antigravity-subagent-dispatch.md       # AGY 内门并发与派发规则模板
└── scripts/
    ├── codex-sol.py                           # 跨平台 Python 3 派工启动器（零依赖）
    ├── codex-gc.py                            # 跨平台 Desktop 免疫缓存回收器
    ├── install-mac.sh                         # macOS / Linux 一键安装脚本
    └── win/                                   # Windows PowerShell 7 原生启动器与回收器
        ├── codex.cmd
        ├── codex-sol.cmd
        ├── codex-sol.ps1
        ├── codex-gc.cmd
        └── codex-gc.ps1
```

### 🤝 适用边界与贡献

- 本 Skill 专为 **Google Antigravity (AGY) 主控** 调度 **OpenAI Codex CLI** 与 AGY 子智能体而设计，与 Codex Desktop 原生线程工作流互不冲突；
- 所有代码执行权限仍严格受 Codex CLI 自身沙箱（`workspace-write` / `read-only`）与工单边界约束；
- 欢迎提 Issue / PR 分享垂直领域插件模板（`references/domain-*.md`）、其他 CLI 适配或新模型实测路由调优。

</details>

## 角色怎么分工？

| 角色 / 可选仙号 | 模型或执行器 | 做什么 |
| --- | --- | --- |
| L0 主控架构师 · 太微掌教 | Gemini 4 Neon High | 拆架构、协调任务、审 diff 与验收 |
| L1 视觉主力 / 终审 · 太微化身 | `neon-executor` | 设计系统、前端视觉及高风险终审 |
| L2 后端 / 红队 · 烈阳剑尊 | GPT-6.2 Sol `medium` / `high` | 后端与非视觉逻辑；疑难排查和只读红队 |
| L3 视觉初检 · 清风灵使 | `hydrogen-executor` | 截图初检、快速探路和少量样式微调 |
| L4 审查 / 单测 · 厚土阵师 | GPT-6.1 Terra `xhigh` / `max` | 常规审查、文档与单点修复；复杂后端和补测试 |
| 备用机械批处理 · 微月杂役 | GPT-6 Luna `xhigh` | 批量重命名等无逻辑机械任务 |

具体限制、默认评测基准和派发规则见上方架构折叠块；模型和档位以本机 Codex CLI 支持为准。

## 适合谁 / 不适合谁

**适合**：已有 Antigravity 和 ChatGPT 订阅，希望把前端视觉、后端、测试、审查和额度分工的开发者。

**不适合**：没有可用 Codex CLI 或 ChatGPT 订阅、也不打算配置它们的人；只想在单个对话里随手问两句的人。单独使用 `codex-sol` / `codex-gc` 可以不装 Antigravity，见上方工具箱。

## 常见问题

- **会不会递归套娃？** `codex-sol` 注入禁用多代理和深度限制；Cospan 不提供同样的硬锁，需在提示词中明确禁止子代理。
- **任务卡住怎么办？** `codex-sol` 默认墙钟 1800 秒、静默 600 秒；静默超时返回 `exit 124`，可按任务调整。Cospan 不具备这套双超时。
- **Cospan 必须装吗？** 不必。它可提供实时侧栏；`Terra max`、worktree、图片、跨工作区写入或需要硬锁及双超时时使用 `codex-sol`。每次 Cospan 派发显式加 `--restricted`，只读任务加 `--readonly`。
- **清理会删 Desktop 会话吗？** 会话和图片清理只针对已证明 CLI 归属且过期的目标；默认 `DRY_RUN`，核对 `Codex Home` 后才可授权执行。可选 scratch 清理按路径、扩展名和年龄判断，边界不同。
- **有问题怎么反馈？** 欢迎到 [Issues](https://github.com/Daytimeflow/antigravity-codex-commander/issues) 描述环境、命令和报错。

## 🌟 关于

我是 Daytimeflow，把自己折腾 AI 开发时用到的工具整理出来分享。如果它也帮你把手头的订阅用得更顺手，欢迎点个 ⭐。

[更多我的开源工具 → Daytimeflow](https://github.com/Daytimeflow)

<!-- 发布小红书/公众号讲解后在此补充真实社媒链接 -->
