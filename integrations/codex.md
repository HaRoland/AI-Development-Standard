# 集成：Codex（OpenAI Codex CLI / 云端 Codex）

> 依据：OpenAI "Harness engineering" 文章（2026-12-12 访问）与 `openai/openai-cookbook`（Commit `70ddb44b…`）中的 `AGENTS.md`、`articles/codex_exec_plans.md`。
> 说明：Codex 的具体产品形态与配置项随版本变化；**本文件只声明与本标准相关的通用部分**，具体以你所装版本的官方文档为准。

---

## 1. 核心契合点：`AGENTS.md`

Harness Engineering 的核心结论与 Codex 的机制一致：

- `AGENTS.md` 会被注入上下文，它是**地图**而不是手册（原文经验：约 100 行）；
- 单一巨型指令文件会挤占任务上下文、迅速腐化、无法机械校验；
- 因此本标准的 `AGENTS.md` 只保留：铁律 + 读取顺序 + 目录职责 + 完成定义。

项目初始化后，项目根的 `AGENTS.md` 即可作为 Codex 的入口，无需额外配置。

## 2. 接入步骤

```text
1. 初始化项目（带 AGENTS.md）
2. 在项目根启动 Codex
3. 首次任务：明确要求"先读 AGENTS.md，再按读取顺序加载"
4. 需要某环节时，直接把 prompts/<name>.md 的内容粘贴为提示（Codex 无本标准要求的命令文件机制）
```

若你的 Codex 版本支持项目级指令文件（如额外的 `AGENTS.md` 层级或自定义指令），可把 `agent-rules/` 的路径写进去，效果相同。

## 3. 提示词用法

Codex 没有"文件名即命令"的约定，因此：

| 环节 | 用法 |
| --- | --- |
| 需求分析 | 粘贴 `prompts/requirements-analysis.md` 全文 + 你的需求描述 |
| 技术设计 | 粘贴 `prompts/technical-design.md` + `CHG-ID` |
| 实现 | 粘贴 `prompts/implementation.md` + `CHG-ID` |
| 验证 | 粘贴 `prompts/verification.md` + `CHG-ID` |
| 评审 | 粘贴 `prompts/code-review.md` + `CHG-ID` |

提示词中的"前置检查""硬性约束""输出格式"是生效关键，不要只贴中间部分。

## 4. Execution Plans（ExecPlan）与本标准

cookbook 的 `articles/codex_exec_plans.md` 提出用 `PLANS.md` 定义"活文档式执行计划"（里程碑、决策日志、进度日志）。本标准与此对应的实现：

| ExecPlan 要素 | 本标准位置 |
| --- | --- |
| 目的与可观察结果 | `requirements.md`（业务目标 + AC） |
| 里程碑 | `tasks.md` §3 阶段划分 |
| 进度日志 | `tasks.md` §5 执行日志 |
| 决策日志 | `tasks.md` §6 决策日志 |
| 已知债务 | `knowledge/technical-debt.md` |
| 计划归档 | `changes/archive/` |

差异：本标准把"计划"绑定到**变更**而非独立 `PLANS.md`，避免与 Spec 双轨。

## 5. 哪些 Harness 机制适合借鉴（按投入产出排序）

| 机制 | 是否落地在本标准 | 落地方式 |
| --- | --- | --- |
| 仓库即事实来源 | 是 | `knowledge/` + `changes/` + `decisions/` |
| 渐进式上下文 | 是 | AGENTS.md 读取顺序（`AGENTS.md` §3） |
| 机械强制（lint/结构测试） | 部分 | `validate-standard.ps1`；项目级 lint 由各 profile 规定 |
| 反馈闭环（失败→改环境） | 是 | 工作流"失败处理" + `CHANGELOG.md` 迁移说明 |
| 技术债持续偿还 | 是 | `technical-debt.md` 的偿还节奏 |
| 自定义 linter 注入修复提示 | 否（可选） | 需要项目自行实现，写进该项目 `agent-rules` |
| 自动 doc-gardening / 质量评分 | 否 | 需要持续 Agent 调度，超出个人项目成本 |
| 最小阻塞合并门禁 | 否（有意偏离） | 本标准要求人工审批 A1–A4 |

## 6. 注意事项

- 不要把本标准的价格观/流程硬塞进 Codex 的系统提示；用项目内 `AGENTS.md` 即可。
- 若 Codex 自动生成了 `AGENTS.md`，请替换为本标准的精简版，避免内容膨胀。
- 涉及推送/合并：本标准不授权任何 Agent 向远端推送（见 `agent-rules/global-rules.md` §5）。
