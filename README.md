<div align="center">

**简体中文** | [English](README.en.md)

# ⚔️ Antigravity Codex Commander

**Google Antigravity (AGY) × OpenAI Codex CLI 多模型工程指挥系统 & 跨平台调度工具箱**

*用 Gemini 管架构与前端 UI，用本地 Codex CLI（复用 ChatGPT 订阅，零 API Key）跑后端、单测与跨模型审查——省额度、防套娃、不误删 Codex Desktop。*

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux-brightgreen.svg)](#-快速上手-quickstart)
[![Subscriptions](https://img.shields.io/badge/Auth-Dual%20Subscription%20%7C%20No%20API%20Key-blue.svg)](#-快速上手-quickstart)
[![Zero Dependencies](https://img.shields.io/badge/Runtime-Python%203%20Stdlib%20%2F%20PowerShell-purple.svg)](#-仓库结构)
[![Cospan Ready](https://img.shields.io/badge/Cospan-Ready-2563eb.svg)](#可选集成结合-cospan-双通道调度)
[![English Docs](https://img.shields.io/badge/Docs-English%20README-informational.svg)](README.en.md)

> *Open-source **Google Antigravity (AGY) Skill** + **cross-platform OpenAI Codex CLI orchestrator & safe GC toolkit**. Route architecture & frontend UI to Gemini while dispatching backend coding, PR code reviews, parallel `git worktree` tasks, and image generation to local Codex CLI workers using your existing ChatGPT subscription (no API keys). Read the [English README](README.en.md).*

</div>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/social-preview.png">
  <source media="(prefers-color-scheme: light)" srcset="assets/architecture-banner.light.png">
  <img src="assets/social-preview.png" alt="Antigravity Codex Commander 多模型调度架构" width="100%">
</picture>

---

## 🎯 适合谁使用？（3 秒看懂核心价值）

如果你符合以下任意一条，这个项目就是为你准备的：

- **同时拥有 Antigravity / Gemini 与 ChatGPT Plus/Pro 订阅**：想把两套订阅额度协同用满，**无需额外购买 API Key**；
- **想要「Gemini 做架构与前端审美 + Codex 写后端与代码审查」的分工流水线**：告别单一模型写前端丑或写后端慢/易钻牛角尖；
- **被主会话上下文爆炸和 Token 消耗折磨**：需要「主控零图片/零视频入栈 + 三级审查漏斗 + 独立子上下文消化大日志与多模态」；
- **已使用 [Cospan](https://github.com/keli-wen/cospan)**：需要实战打磨的多模型路由策略大脑、`--restricted` 沙箱护栏和保护 Desktop 的 `codex-gc` 清理；
- **裸调 `codex exec` 踩过一堆坑（即使不用 AGY 也能单用 CLI 工具箱）**：受够了继承 Codex Desktop 配置导致**递归套娃**、Windows 管道卡死、长任务误杀，或 `~/.codex` 会话与生图缓存涨到几十 GB 却不敢乱删。

---

## 💡 为什么要做这个项目？

用单一顶级模型从头写到尾，通常会撞上四个痛点：
1. **上下文迅速爆炸**：翻几十个文件、反复跑报错、看截图/视频帧，很快把主会话拖慢拖贵；
2. **额度浪费在体力活上**：明明手里同时有 Antigravity / Gemini 额度和 ChatGPT Plus/Pro 订阅，却让最贵的指挥官干苦力；
3. **单一模型有明显能力偏科**：有的模型后端执行极强但前端审美偏弱、爱钻牛角尖；有的模型速度快、可维护性极高但不适合做高审美 UI；
4. **裸调 Codex CLI 工程隐患多**：容易继承桌面端全局配置引发**子代理递归套娃**、Windows stdin 管道死锁、长任务被短超时拦腰斩断、会话日志和生图缓存悄悄吃光几十 GB 硬盘甚至误删 Codex Desktop 数据。

**`antigravity-codex-commander`**（原名 `codex-sol-commander`，别名「太微掌教」编排体系）经过真实千步级重度多模态与工程项目实战打磨，将 **“主控零媒体 + 双账单池分流 + 前后端硬分轨 + 三级审查漏斗 + 三重硬防套娃 + Desktop 100% 免疫回收”** 全部工程化封箱，支持 **macOS / Linux / Windows** 零依赖开箱即用。

---

## 🏗️ 指挥架构一览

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

---

## 📊 五核心 + 一备用编制与数据驱动路由

路由策略基于公开多维编码评测（[modeldial.com](https://modeldial.com/leaderboard/coding) Coding Leaderboard v2，2026-11 基准）与千步实战调优，采用 **“主会话不操刀 · 前端视觉归 Gemini Neon · 后端/前端非视觉逻辑/单测/纯文本杂活与红队全量交 Codex CLI 并行吃满”** 的硬拆轨原则。

> **模型解耦说明**：表中为当前默认推荐映射；`codex-sol` 原生支持 `--model` / `--effort` 参数，未来 Codex CLI 推出任意新模型均可无缝切换。表中括号内为可选的中文「仙侠风味代号」，团队协作时可直接用工程角色或模型名沟通。

| 层级与工程角色 | 模型与档位（可选代号） | 速度 | 核心强项 | 避坑红线 | 最佳战场 |
|---|---|---:|---|---|---|
| **L0 主控架构师** | **Gemini 4 Neon (High)** 主会话<br>*（太微掌教）* | 57 tok/s | 可维护性 **59.0** · 审美 **40.0** · 推理 **90.0** | **除 `scratch/` 与 ≤10 行急修外禁直改仓库文件**，零图片/零视频入栈 | 架构拆解、共享契约、并发拆单编排、审 `git diff`、拍板验收 |
| **L1 前端视觉主力 / 终审** | **`neon-executor`** *(inherit)*<br>*（太微化身）* | 57 tok/s | 同主控级 **审美 40.0** · 可维护性 **59.0** · 独立上下文 | 严禁包揽前端 API/状态/单测、纯文本文档/CHANGELOG 或常规后端 | **前端视觉层（Design Token / CSS / 布局 / 核心视觉组件）**；高风险架构与核心视觉终审 |
| **L2 后端与非视觉主力 / 红队** | **GPT-6.2 Sol** (`medium` / `high`)<br>*（烈阳剑尊）* | 51 tok/s | 后端 **64.3** · 工程执行力极强 · 内置 `image_gen` | **审美弱（25–27），禁主导前端 UI/CSS**；锁死不超 `high` | `medium`：后端开发重构、**前端非视觉逻辑（API/状态/Mock/单测）**、订阅生图<br>`high`：疑难排查、**核心代码重大改动或代码发版：测试后只读红队** |
| **L3 看图初检 / 极速探路** | **`hydrogen-executor`** *(flash)*<br>*（清风灵使）* | **91 tok/s** | 极速近两倍速 · **审美 36.0** · 代码边界理解强 | **禁截胡后端/服务层修复、测试脚本、纯文本代码审计与文档编写** | 实测截图视觉初检、≤10 秒且 ≤2–3 文件微探测、1–2 文件 UI 样式微调 |
| **L4 审查副手 / 杂活与单测** | **GPT-6.1 Terra** (`xhigh` / `max`)<br>*（厚土阵师）* | **106 / 76 tok/s** | **`xhigh` 可维护性 64.0（高出 Sol 12 分）且半价**；`max` 后端 **56.6** | **审美极弱（21.0），不设计 UI/CSS；常规页面仅用锁定 Token/组件**；审查绝不开 `max` | **`xhigh`**：日常 PR/diff 审查、纯文本审计、后端/测试单点修复、README/CHANGELOG 与杂活脚本<br>**`max`**：复杂后端/SQL/ETL、**核心代码重大改动或代码发版时补齐所缺前后端单测与回归测试** |
| **备用机械批处理** | **GPT-6 Luna** (`xhigh`)<br>*（微月杂役）* | **185 tok/s** | 极速极低成本 | 仅限零逻辑机械活（用 `xhigh` 非 `max`） | 批量重命名、纯模板格式转换 |

---

## 纯文本优先分流

- **深度侦察**：需要时，≥5 文件阅读、日志/历史考古与根因审计交 `Terra xhigh`，复杂根因交 `Sol high`，回传 ≤30 行结构化交接；`Hydrogen` 负责截图初检、≤10 秒且 ≤2–3 文件微探测及 CSS 微调。
- **视觉基础与批量页面**：`neon-executor` 建立 Design Tokens、主题 CSS、核心布局及 1–2 个旗舰参考页面；其余 CRUD/表单/表格页仅复用锁定 Token/组件，不新造 CSS/配色，与 API、TS 类型、状态/适配器、Mock、Vitest/Playwright 测试及构建脚本按文件单写者并行交 `Sol medium` / `Terra max`。`Hydrogen` 截图初检，出现视觉缺陷才定向交 Neon 润色。
- **草稿先行**：设计文档、PRD、共享契约、迁移计划、审查包及超过 30 行的 README/CHANGELOG 先由 `Sol high`（架构/红队规格）或 `Terra xhigh`（文档/变更日志）起草，主控审阅决策。
- **常驻默认**：安装本机 `codex-sol` 或受限 `cospan` 后，[常驻规则](rules/antigravity-subagent-dispatch.md)在普通会话也默认把纯文本重工程交 GPT 订阅池。

---

## 🛡️ 六大核心工程特性

1. **三级代码审查漏斗（省 60%+ 核心额度）**
   - ① 按任务运行确定性检查 → ② `Terra xhigh` 初筛文本/代码，`Hydrogen` 初筛截图 → ③ **仅重大代码改动或代码发版**：`Terra max` 补齐所缺测试并通过后，`Sol high` 只读红队；覆盖已足则跳过重复写测试。纯文档变更仅 `Terra xhigh` 审查；高风险架构/安全或多模态终审再交 Neon。最终审查前须通过集成结果的适用检查并记录审查快照；签署验收前若后续集成或返工修改代码，须重跑受影响检查并增量审查。
2. **三重硬防套娃锁（一字节不改 `~/.codex/config.toml`）**
   - 每次调用自动注入 `--disable multi_agent --disable multi_agent_v2 -c agents.max_depth=0 -c agents.max_threads=1` 并覆写 `developer_instructions`，彻底杜绝 `codex exec` 继承 Codex Desktop 全局子代理配置导致递归雪崩。
3. **双层长跑防误杀超时（允许重活长跑，只杀真僵尸）**
   - 单调时钟双计时器：**总墙钟默认 `1800s`（30 分钟，传 `0` 不限）** + **静默无输出挂死检测默认 `600s`（10 分钟零输出才强杀进程树并返回 `exit 124`）**，全并发异步读写 `stdin/stdout/stderr`，彻底根治 Windows / macOS 大 Prompt 管道死锁。
4. **原子交工发布 & 防钻牛角尖熔断**
   - 启动前先做同路径（拦截 `OutputFile` 指向 `PromptFile` / 参考图）与符号链接防呆且**绝不预删已有文件**，运行期写入每轮唯一 `.tmp`，仅 `exit 0` 后原子替换到 `-OutputFile`，失败自动清理 `.tmp`（每个力工及每次尝试使用独立输出路径，同时检查 `exit 0` 与交工单 `STATUS` / `VERDICT`，`BLOCKED` 不算完成）；工单模板内置「同根因报错最多 2 次熔断」与「两轮卡死换新兵」机制。
5. **源头默认即焚 + Desktop 100% 免疫缓存回收器 (`codex-gc`)**
   - `codex-sol` **默认 `--ephemeral`**，不制造几十 MB 含 Base64 图片的会话垃圾（仅需 `resume` 时显式传 `--persist`；`--worktree` 自动持久化）；
   - Python 与 Windows 版 **`codex-gc`** 均读取 `CODEX_HOME`（默认 `~/.codex`），并在报告中打印实际 `Codex Home`。默认 `DRY_RUN`（显式传 `--apply` / `-Apply` 才删除）；扫描及删除前检查各级祖先，拒绝符号链接和 Windows 重解析点/联接点。会话和生图缓存仅回收已证明 CLI 归属且超过保留期的目标，保护 Codex Desktop 会话、归档与生图、项目工作区、`auth.json`、`config.toml` 和 SQLite 数据库。另行启用 `--include-scratch` / `-IncludeScratch` 时，`scratch/sol-tasks` 下 `.md`、`.txt`、`.json`、`.log`、`.tmp` 文件按路径、扩展名和 `--scratch-days` / `-ScratchDays` 年龄阈值判定过期并删除，不要求 CLI 归属证明。
6. **通用软件工程 + 垂直领域插件即插即用**
   - 核心 [SKILL.md](SKILL.md) 保持 100% 通用工程视角；针对特定垂类（如视频制作、量化、爬虫）的专属规范可按需放在 `references/domain-*.md` 挂载，互不污染日常开发上下文。

---

## 🚀 快速上手 (Quickstart)

### 前置准备
1. 已安装并登录 **Google Antigravity (AGY)**（推荐主会话选用 **Gemini 4 Neon High**）；
2. 本机已安装 **OpenAI Codex CLI**（`npm i -g @openai/codex` 或已安装 **Codex Desktop** 应用）并完成 `codex login` 登录 ChatGPT 账号。

### 方式 A：macOS / Linux 一键安装（推荐）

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

### 方式 B：Windows (PowerShell 7) 一键安装

`codex-sol.ps1` 和 `codex.cmd` 需要原生 `codex.exe`：前者支持 Codex Desktop、PATH 或 `CODEX_CLI_BIN`，后者只查 PATH 与 Codex Desktop。只有 npm 命令 shim 的安装可将 `CODEX_CLI_BIN` 指向原生二进制并直接验证；`codex.cmd` 不读取此变量。也可从仓库根目录分别使用 Python 启动器 `python3 scripts/codex-sol.py` 和 `python3 scripts/codex-gc.py`。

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

# 4. 验证安装：选择适用的 Codex 命令
codex --version  # PATH 或 Codex Desktop 中有原生 codex.exe 时
& $env:CODEX_CLI_BIN --version  # 使用 CODEX_CLI_BIN 时直接验证
codex-gc  # 默认预览
# Python 备用方式（先进入克隆的仓库根目录）
python3 scripts/codex-sol.py --help
python3 scripts/codex-gc.py --help
```

> **AGY 免弹窗提示**：如果不想开全自动 Turbo 模式，可在 AGY **Settings → Command Allowlist** 中放行 `codex-sol` 前缀（或首次弹窗点击 *Always allow*），即可实现多路并发派兵零打断。
>
> **老用户平滑兼容**：本仓库由 `codex-sol-commander` 更名而来，CLI 命令 `codex-sol` / `codex-gc` 名称与参数完全不变，已有 Allowlist 和脚本无需修改。

---

## 可选集成：结合 Cospan 双通道调度

**Policy Brain + Transport Bus**：本 Skill 负责模型路由与工程护栏，[Cospan](https://github.com/keli-wen/cospan) 可选提供低摩擦的 `send` / `wait` 批量调度、`observe` / `continue`、AGY 实时侧栏 `cospan_board` 和多 harness 扩展（`dsh` / `claude` / `grok`）。内置默认仍是零额外依赖的 `codex-sol` + `codex-gc`。

| 场景 | 路由 |
|---|---|
| 常规 `Terra xhigh`、`Sol medium/high`、`Luna xhigh` | 可选 `cospan` CLI；每次传 `--restricted`，只读另加 `--readonly` |
| `Terra max`、`--worktree`、多参考图 `--image` | `codex-sol`；Cospan 会将 `max` 降为 `xhigh`，且不传上述 worktree / image 参数 |
| 严格防套娃、墙钟 + 静默双超时 | `codex-sol`；高风险、长任务或全局启用 Codex multi-agent 时也选此通道 |
| 无 Node.js ≥ 20 的默认环境 | `codex-sol` + `codex-gc`，无需安装 Cospan |
| 过期的 Codex CLI 会话 | `codex-gc` 先预览、授权后回收；Cospan 的 `~/.cospan/trajectories/` 另行管理 |

macOS / Linux 安装示例（需要 Node.js ≥ 20 和已认证的 Codex CLI）：

```bash
node --version
git clone https://github.com/keli-wen/cospan.git ~/.cospan/repo
node ~/.cospan/repo/bin/cospan.mjs install --host agy
# 合并配置，不覆盖其他键；无文件时创建。
node -e 'const fs = require("fs"), p = process.env.HOME + "/.cospan/config.json"; const c = fs.existsSync(p) ? JSON.parse(fs.readFileSync(p, "utf8")) : {}; if (!c || typeof c !== "object" || Array.isArray(c)) throw Error("config must be an object"); c.permissions = "restricted"; fs.writeFileSync(p, JSON.stringify(c, null, 2) + "\n");'
node ~/.cospan/repo/bin/cospan.mjs doctor --check
# 可选：创建命令链接（目标已存在时请先检查，不覆盖）
mkdir -p ~/.local/bin
ln -s ~/.cospan/repo/bin/cospan.mjs ~/.local/bin/cospan
```

配置示例为 `{"permissions": "restricted"}`；已有 JSON 请合并该键，勿覆盖其他设置。Cospan 默认是 `unrestricted`，且目标或其他配置层可能覆盖全局值：派发和续办始终显式传 `--restricted`；提示词写入 `Do not spawn subagents.`。AGY 安装的是 CLI skills 和侧栏，重载 AGY 后查看侧栏；从 AGY 用 CLI，而非 Cospan MCP 工具。若未创建命令链接，以下命令中的 `cospan` 请替换为 `node ~/.cospan/repo/bin/cospan.mjs`。将示例中的尖括号占位符替换为实际任务 ID。示例：

```bash
cospan send --to codex --model terra --effort xhigh --restricted --readonly --prompt-file review.prompt.md  # <review-id>
cospan send --to codex --model sol --effort medium --restricted --prompt-file implementation.prompt.md  # <work-id>
cospan wait <review-id> <work-id>  # 批量等待
cospan observe <review-id>
cospan continue --id <work-id> --restricted --prompt-file rework.prompt.md --wait
cospan send --to codex --model terra --effort xhigh --restricted --prompt-file review-fixes.prompt.md  # 新建可写任务
```

`continue` 继承原任务的只读或可写模式：可写任务可续办可写返工，只读审查任务只能续办只读追问；审查后的修复须新建可写的 `--restricted` 任务，如上例最后一行。

验收需检查 `wait` / `--wait` 退出码及结构化 `STATUS` / `VERDICT`；仅退出 0 不代表任务成功。Cospan 的 Codex `send` 会持久化 `codex_exec` 会话，`codex-gc` 能识别符合保留条件的 CLI 会话并保护 Desktop；Cospan 未提供 `codex-sol` 的硬防套娃和双超时。

---

## 🛠️ 脱离 AGY 独立使用（Standalone Codex CLI 工具箱）

即使你不打算使用 Antigravity，也可以把本仓库中的 **`codex-sol`** 与 **`codex-gc`** 当作独立的跨平台 Codex CLI 生产级封装工具（解决递归套娃、大 Prompt 卡死、并发 worktree 管理与缓存安全清理）：

```bash
# macOS / Linux（运行 scripts/install-mac.sh 后，或直接 python3 scripts/codex-sol.py）

# 1. 派发后端开发任务（默认 --ephemeral 即焚 + 三重防套娃 + 30m/10m 双层超时）
codex-sol --prompt-file task.prompt.md --work-dir /path/to/repo --output-file task.handoff.md --effort medium

# 2. 启用独立 Git Worktree 并发施工（互不污染工作区）
codex-sol --prompt-file modA.prompt.md --work-dir /path/to/repo --output-file modA.handoff.md --effort medium --worktree

# 3. 快速只读 PR / git diff 审查（Terra xhigh：106 tok/s，可维护性评分最高）
codex-sol --prompt-file review.prompt.md --work-dir /path/to/repo --output-file review.handoff.md --model gpt-6.1-terra --effort xhigh --sandbox read-only

# 4. 预览 CLI 会话与生图缓存清理（先核对实际根目录）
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

---

## 📁 仓库结构

```text
antigravity-codex-commander/
├── README.md                                  # 中文主文档
├── README.en.md                               # English documentation
├── LICENSE                                    # MIT 开源协议
├── SKILL.md                                   # Antigravity 指挥官主 Skill（通用多模型编排规范）
├── assets/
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

---

## 🤝 适用边界与贡献

- 本 Skill 专为 **Google Antigravity (AGY) 主控** 向下调度 **OpenAI Codex CLI** 与 AGY 子智能体设计，与 Codex Desktop 原生线程工作流互不冲突；
- 所有代码执行权限仍严格受 Codex CLI 自身沙箱（`workspace-write` / `read-only`）与工单边界约束；
- 欢迎提 Issue / PR 分享更多垂直领域插件模板（`references/domain-*.md`）、其他 CLI 适配或新模型实测路由调优！

---

## 📄 License

Released under the [MIT License](LICENSE).
