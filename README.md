<div align="center">

# ⚔️ Codex-Sol Commander (`太微掌教 · 多模型工程指挥系统`)

**让最强架构大脑只负责“拿事儿”，把重体力编码、审查、脚本与生图按最优性价比分流给多梯队 AI 军团。**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux-brightgreen.svg)](#快速上手-quickstart)
[![Models](https://img.shields.io/badge/Orchestration-Gemini%204%20%2B%20GPT--6.2%20Sol%20%2B%20GPT--6.1%20Terra-orange.svg)](#五核心--一备用编制与数据路由)
[![Zero Dependencies](https://img.shields.io/badge/Runtime-Python%203%20Stdlib%20%2F%20PowerShell-purple.svg)](#仓库结构)

*An open-source Antigravity (AGY) Skill + cross-platform CLI toolkit for orchestrating **Gemini 4 Neon High** (Commander) with **Gemini 4 Hydrogen**, **OpenAI GPT-6.2 Sol**, and **GPT-6.1 Terra** via local OpenAI Codex CLI — maximizing quality, speed, and token economy across both subscriptions.*

</div>

---

## 💡 为什么要做这个项目？

用单一顶级模型从头写到尾，通常会撞上四个痛点：
1. **上下文迅速爆炸**：翻几十个文件、反复跑报错、看截图/视频帧，很快把主会话拖慢拖贵；
2. **额度浪费在体力活上**：明明手里同时有 Antigravity / Gemini 额度和 ChatGPT Plus/Pro 订阅，却让最贵的指挥官干苦力；
3. **单一模型有盲区与短板**：有的模型写交互极强但可维护性偏弱、爱钻牛角尖；有的模型速度快、可维护性极高但不太擅长复杂前端；
4. **裸调 Codex CLI 坑多**：容易继承桌面端全局配置导致**递归套娃**、Windows 管道卡死 stdin、长任务被误杀、会话日志和生图缓存悄悄吃光几十 GB 硬盘甚至误删 Codex Desktop 数据。

**`codex-sol-commander`** 经过真实千步级重度多模态与工程项目实战打磨，将 **“主控零媒体 + 双账单池分流 + 数据驱动路由 + 三级审查漏斗 + 硬防套娃 + Desktop 100% 免疫回收”** 全部工程化封箱，支持 **macOS / Linux / Windows** 开箱即用。

---

## 🏗️ 指挥架构一览

```mermaid
flowchart TD
    U["用户需求 / 业务目标"] --> C["L0 太微掌教 · Gemini 4 Neon High\n(纯总控不操刀：拆架构 / 定契约 / 审 diff / 零媒体入栈)"]

    C -->|"前端 UI/CSS/设计系统主力\n高风险架构 & 多模态终审"| N["L1 太微化身 · neon-executor\n同境深度判断 · 审美 40.0"]
    C -->|"极速侦察 / 视觉初检 / 轻量 UI 小改\n(AGY 内门池 ≤2~3)"| H["L3 清风灵使 · Gemini 4 Hydrogen\n91 tok/s · 审美 36.0"]

    C -->|"codex-sol (ChatGPT 订阅池 · 后端主力)\n同仓强耦合 ≤4 / 零耦合批量 6~10"| W{"Codex 外门军团\n(硬锁防套娃 + 默认即焚 + 双层超时)"}

    W -->|"前后端日常 PR/diff 常规审查\n杂活脚本 (106 tok/s)"| TX["L4 厚土阵师·副手\nGPT-6.1 Terra (xhigh)\n可维护性 64.0"]
    W -->|"复杂后端 / SQL / ETL / 后端单测"| TM["L4 厚土阵师·筑\nGPT-6.1 Terra (max)\n后端 56.6"]
    W -->|"后端多文件开发 / 工程脚本 / 订阅生图"| SM["L2 烈阳剑尊·中境\nGPT-6.2 Sol (medium)\n后端 63.0 · 内置 image_gen"]
    W -->|"疑难攻坚 / 高危异构红队"| SH["L2 烈阳剑尊·高境\nGPT-6.2 Sol (high)\n后端 64.3 · 推理 90"]

    TX & TM & SM & SH -->|"仅回传纯文本交工单 (-o)\n+ git diff 验收"| C
    H & N -->|"仅回传简洁纯文本交工单"| C
```

---

## 📊 五核心 + 一备用编制与数据路由

路由策略直接基于公开多维编码评测（[modeldial.com](https://modeldial.com/leaderboard/coding) Coding Leaderboard v2）与千步实战调优，采用 **“主会话不操刀 · 前端归 Neon 子代理 · 后端交 GPT 施工”** 的硬分轨原则，把每个模型放在胜率最高的区间：

| 品阶 | 仙号（代号） | 模型与档位 | 速度 | 核心强项 | 避坑红线 | 最佳战场 |
|---|---|---|---:|---|---|---|
| **L0 主控** | **太微掌教** | Gemini 4 Neon (High) 主会话 | 57 tok/s | 可维护性 **59.0** · 审美 **40.0** · 推理 **90.0** | **不亲自写业务代码**，零图片/零视频入栈 | 架构拆解、共享契约、派工编排、审 `git diff`、拍板验收 |
| **L1 前端主力 / 终审** | **太微化身** | `neon-executor` *(inherit)* | 57 tok/s | 同主控级 **审美 40.0** · 可维护性 **59.0** · 独立上下文 | 严禁用于抽帧/仓库侦察/常规后端 | **核心前端 UI / CSS / Design System 与页面施工**；高风险架构与核心视觉终审 |
| **L2 后端主力 / 攻坚** | **烈阳剑尊** | GPT-6.2 Sol (`medium` / `high`) | 51 tok/s | 后端 **64.3** · 工程执行力极强 · 内置 `image_gen` | **审美弱（25–27），禁止主导前端 UI/CSS/页面视觉**；锁死不超 `high` | `medium`：后端多文件功能开发、后端重构、脚本、订阅生图<br>`high`：疑难排查、高危异构只读红队 |
| **L3 快刀 / 视觉初检** | **清风灵使** | `hydrogen-executor` *(flash)* | **91 tok/s** | 极速近两倍速 · **审美 36.0** · 边界理解强 | 避开复杂后端 SQL/数据转换 | 仓库侦察、实测截图视觉初检、中小 UI 组件与 30 秒极速微调 |
| **L4 副手 / 后端基建** | **厚土阵师** | GPT-6.1 Terra (`xhigh` / `max`) | **106 / 76 tok/s** | **`xhigh` 可维护性 64.0（高出 Sol 12 分）且半价**；`max` 后端 **56.6** | **审美极弱（21.0），严禁写前端 UI/CSS**；审查绝不开 `max` | **`xhigh`**：前后端日常 PR/diff 常规只读审查、杂活脚本<br>**`max`**：复杂后端逻辑、SQL/ETL、整套后端单测 |
| **备用** | **微月杂役** | GPT-6 Luna (`xhigh`) | **185 tok/s** | 极速白菜价 | 仅零逻辑机械活（用 `xhigh` 非 `max`） | 批量重命名、纯模板格式转换 |

---

## 🛡️ 六大核心工程特性

1. **三级代码审查漏斗（省 60%+ 核心额度）**
   - `① 机器确定性门禁 (lint/typecheck/test/build)` → `② 常规 AI 初筛（厚土阵师 Terra xhigh 查 diff 可维护性 / 清风灵使 Hydrogen 查视觉 UI）` → `③ 高危红队（烈阳剑尊 Sol high 只读）& 最终终审（太微化身 Neon）`。
2. **三重硬防套娃锁（不动原配置）**
   - 自动注入 `--disable multi_agent --disable multi_agent_v2 -c agents.max_depth=0 -c agents.max_threads=1` 并覆写 `developer_instructions`，彻底杜绝 `codex exec` 继承你 Codex Desktop 的全局子代理配置引发递归雪崩，同时**一字节不改你的 `~/.codex/config.toml`**。
3. **双层长跑防误杀超时（允许重活长跑，只杀真僵尸）**
   - 采用单调时钟双计时器：**总墙钟默认 `1800s`（30 分钟，传 `0` 不限）** + **静默无输出挂死检测默认 `600s`（10 分钟零输出才强杀进程树并返回 `exit 124`）**，全并发异步读写 stdin/stdout/stderr 杜绝大 Prompt 死锁。
4. **原子交工发布 & 防钻牛角尖**
   - 启动前自动清除同名旧交工单，写入每轮唯一 `.tmp`，仅 `exit 0` 后原子替换到 `-OutputFile`，彻底杜绝失败后残留旧 `DONE` 误导主控；工单内置「同报错最多 2 次熔断」与「两轮卡死换新兵」规则。
5. **源头默认即焚 + Desktop 100% 免疫回收器 (`codex-gc`)**
   - `codex-sol` **默认 `--ephemeral`** 不产生几十 MB 含 Base64 图片的会话垃圾（仅明确需 `resume` 时显式传 `-Persist` / `--persist`；`-Worktree` 自动持久化）；
   - 配套 **`codex-gc`** 默认 `DRY_RUN`（传 `-Apply` / `--apply` 才删），逐级校验祖先路径拒绝符号链接/联接点，通过元数据与文件锁归属登记簿 **只回收 `codex_exec` / `codex-sol` 自身缓存，对 Codex Desktop 会话、归档会话、Desktop 生图、项目工作区、`auth.json`、`config.toml`、`sqlite` 100% 免疫保护**。
6. **通用化 + 垂直领域即插即用**
   - 核心 `SKILL.md` 保持 100% 通用软件工程视角；需要针对特定垂类（如视频制作、量化、爬虫）定制红线时，仅需在 `references/domain-*.md` 按需挂载，互不污染上下文。

---

## 🚀 快速上手 (Quickstart)

### 前置准备
1. 已安装并登录 **Antigravity (AGY)**（推荐主会话选用 **Gemini 4 Neon High**）；
2. 本机已安装 **OpenAI Codex CLI**（`npm i -g @openai/codex` 或已安装 **Codex Desktop** 应用）且已完成 `codex login` 登录 ChatGPT 账号。

### 方式 A：macOS / Linux 一键安装（推荐）

```bash
# 1. 克隆到 Antigravity 全局技能目录（或通过 cc-Switch 直接导入本仓库）
git clone https://github.com/Daytimeflow/codex-sol-commander.git \
  ~/.gemini/config/skills/codex-sol-commander

# 2. 一键安装 ~/.local/bin/codex-sol 与 ~/.local/bin/codex-gc（纯 Python 3 标准库，零依赖）
bash ~/.gemini/config/skills/codex-sol-commander/scripts/install-mac.sh

# 3. （可选）同步配套的 AGY 子智能体与全局派发规则
mkdir -p ~/.gemini/config/agents ~/.gemini/config/rules
cp ~/.gemini/config/skills/codex-sol-commander/agents/*.md ~/.gemini/config/agents/
cp ~/.gemini/config/skills/codex-sol-commander/rules/*.md ~/.gemini/config/rules/
```

### 方式 B：Windows (PowerShell 7) 一键安装

```powershell
# 1. 克隆到 Antigravity 全局技能目录
git clone https://github.com/Daytimeflow/codex-sol-commander.git `
  "$env:USERPROFILE\.gemini\config\skills\codex-sol-commander"

# 2. 安装 Windows 启动器与回收器到 ~/.local/bin（请确保 %USERPROFILE%\.local\bin 在 PATH 中）
New-Item -ItemType Directory -Path "$env:USERPROFILE\.local\bin" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\codex-sol-commander\scripts\win\*" `
  "$env:USERPROFILE\.local\bin\" -Force

# 3. （可选）同步配套 AGY 子智能体与全局派发规则
New-Item -ItemType Directory -Path "$env:USERPROFILE\.gemini\config\agents","$env:USERPROFILE\.gemini\config\rules" -Force | Out-Null
Copy-Item "$env:USERPROFILE\.gemini\config\skills\codex-sol-commander\agents\*.md" "$env:USERPROFILE\.gemini\config\agents\" -Force
Copy-Item "$env:USERPROFILE\.gemini\config\skills\codex-sol-commander\rules\*.md" "$env:USERPROFILE\.gemini\config\rules\" -Force

# 4. 验证安装
codex --version
codex-gc
```

### 验证 & 日常命令速查

```bash
# macOS / Linux
codex-sol --prompt-file task.prompt.md --work-dir /path/to/repo --output-file task.handoff.md --effort medium
codex-sol --prompt-file review.prompt.md --work-dir /path/to/repo --output-file review.handoff.md --model gpt-6.1-terra --effort xhigh --sandbox read-only
codex-gc --image-days 7 --session-days 7 --include-scratch          # 安全预览（不删文件）
codex-gc --apply --image-days 7 --session-days 7                    # 确认后真实回收
```

```powershell
# Windows
codex-sol -PromptFile task.prompt.md -WorkDir C:\path\to\repo -OutputFile task.handoff.md -Effort medium
codex-sol -PromptFile review.prompt.md -WorkDir C:\path\to\repo -OutputFile review.handoff.md -Model gpt-6.1-terra -Effort xhigh -Sandbox read-only
codex-gc -ImageDays 7 -SessionDays 7 -IncludeScratch                # 安全预览（不删文件）
codex-gc -Apply -ImageDays 7 -SessionDays 7                         # 确认后真实回收
```

> **提示**：在 AGY 中使用时，如果不想开全自动 Turbo 模式，可在 **Settings → Command Allowlist** 中放行 `codex-sol` 前缀（或首次弹窗点击 *Always allow*），即可实现多路并发派兵零弹窗打断。

---

## 📁 仓库结构

```text
codex-sol-commander/
├── README.md                                  # 项目主页说明文档
├── LICENSE                                    # MIT 开源协议
├── SKILL.md                                   # Antigravity 指挥官主 Skill（V2.1 通用版）
├── references/
│   └── prompt-templates.md                    # 5 套标准工单模板（开发 / 审查 / 生图 / 返工 / 终审）
├── agents/                                    # 配套 AGY 子智能体模板
│   ├── hydrogen-executor.md                   # 清风灵使（Gemini 4 Hydrogen High）
│   └── neon-executor.md                       # 太微化身（Gemini 4 Neon High）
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

## 🤝 适用边界与说明

- 本 Skill 专为 **Antigravity (AGY) 主控（推荐 Gemini 4 Neon High）** 向下调度 **OpenAI Codex CLI** 与 AGY 子智能体设计，与 Codex Desktop 原生线程工作流互不冲突；
- 所有代码执行权限仍严格受 Codex CLI 自身沙箱（`workspace-write` / `read-only`）及工单边界约束；
- 欢迎提 Issue / PR 分享更多垂类插件模板（`references/domain-*.md`）或新模型实测路由调优！

---

## 📄 License

Released under the [MIT License](LICENSE).
