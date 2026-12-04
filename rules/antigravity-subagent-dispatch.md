---
trigger: always_on
description: Antigravity 的子智能体并发与派发规则
---

# 子智能体派发

- 只有主会话派发子智能体。子智能体直接执行分派事项，需要新增工作时回报主会话。
- 每个主会话平时最多同时运行 2 个子智能体，批量任务有 3 份独立工作且产物互不冲突时，当前批次可临时并发 3 个。批次结束恢复上限 2 个。
- 主会话本身单独计数。运行中的执行、浏览器和生图子智能体均占用并发名额。有依赖的工作在前置结果就绪后派发。
- **GPT-First Pure-Text Offload**：本机安装 `cospan` 或 `codex-sol` 时，≥5 文件代码/日志侦察与根因审计、后端/脚本/测试、非视觉前端逻辑、复用锁定 Token 与组件的批量 CRUD 页面、PR/diff 审查、长设计文档/PRD/README/CHANGELOG 默认交 GPT 订阅池，而非 AGY 子智能体。**滚雪球熔断**：非视觉排查或改代码若主会话连续 `read_file` / `run_command` 超过 2–3 轮仍未收口，或准备改 >2 个文件/写脚本，立刻切 GPT 订阅池接手，禁止主会话顺手硬干。深度侦察用 `Terra xhigh`，复杂根因与架构草案用 `Sol high`，回传 ≤30 行结构化交接。本机已装 `cospan` 时，常规 `Terra xhigh` / `Sol medium/high` / `Luna xhigh` 默认优先在当前工作区目录运行 `cospan`，让 AGY 右侧 `Cospan` 侧栏实时更新；每次 `send` / `continue` 显式传 `--restricted`，全局配置仅作纵深防护；只读侦察、审计和审查另加 `--readonly`（单独 `--restricted` 是 workspace-write），跨目录只读侦察和审查在可读时仍优先使用 `cospan --readonly --restricted`，提示词禁止子代理。未安装 `cospan`，或涉及 `Terra max`、`--worktree`、`--image`、写入当前工作区外目录（如 `--add-dir` 或向 `scratch/` 落盘产物）、硬三重防套娃锁或墙钟 + 静默双超时，使用 `codex-sol`（已装 `cospan` 却回退时汇报注明原因）。
- `hydrogen-executor`（`flash`）仅用于截图等多模态视觉初检、≤10 秒且涉及 ≤2–3 文件的微探测、1–2 文件 CSS/UI 样式微调。
- `neon-executor` 用于前端视觉设计系统、核心布局与旗舰页面，以及高风险架构/安全或多模态终审。仅从 Gemini 4 Neon（High）主会话以 `inherit` 派发；其他主模型需要该档位时使用明确选择该档位的独立会话。
- **缓存与换场纪律**：可并行任务同轮异步 `cospan send` 后用 `cospan wait <id1> <id2> --timeout 10m` 合并回收（默认超时 100s，超时返回退出码 2 时继续 `wait` 至落定），减少主会话空等回调；10 秒内只读检查尽量合并同步执行。主会话每完成一个独立阶段，或累计派发并回收 ≥4–5 轮外包/子代理任务后，在向用户汇报末尾附 1 句提醒先 `/compact`（或新开会话）再进下一阶段。
