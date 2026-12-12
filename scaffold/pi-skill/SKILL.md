---
name: ai-sdd
description: 按 AI-Development-Standard 执行规格驱动开发。当任务涉及需求分析、技术设计、任务拆解、代码实现、验证、代码评审、缺陷修复、重构或发布时使用；也用于判断当前变更是否已获人工审批。
---

# AI 规格驱动开发（ai-sdd）

本技能把项目内的标准流程接入当前会话。**规则优先级：项目宪法 > AGENTS.md > 本技能 > 用户临时要求。**

## 第一步：定位当前阶段

读 `AGENTS.md` 与 `changes/` 目录，判断当前处于哪个阶段：

| 现状 | 阶段 | 应读文件 |
| --- | --- | --- |
| 无 `changes/` 子目录 | 立项 | `constitution.md`、`knowledge/project-overview.md` |
| 有目录但无 `requirements.md` | 需求 | `templates/requirements-template.md` |
| 有 requirements 无 design | 设计 | `templates/design-template.md` |
| 有 design 无 tasks | 任务 | `templates/task-template.md` |
| 有 tasks 且 A1–A3 已批准 | 实现 | `templates/task-template.md`、`quality/gates/task-completion.md` |
| 任务全 Verified | 验证/评审 | `quality/gates/integration-testing.md`、`spec-conformance.md` |
| A4 已签署 | 归档 | `templates/archive-guide.md` |

## 第二步：检查审批（硬门禁）

在读代码或写代码**之前**，检查当前变更 `proposal.md` 的审批表：
A1（需求）、A2（设计）、A3（任务）必须为"批准"且含审批人与日期。

任一缺失 → 只输出待批准清单，**不写任何业务代码**：

```text
## 待批准（暂停）
| 审批点 | 缺失材料 | 需要谁批 |
| A2 | design.md §6 算法选择未确认 | 项目负责人 + ChatGPT |
```

## 第三步：按阶段执行

- 需求：只写行为与验收标准，禁止实现细节；每条 FR 至少一条 AC；不确定项最多 3 个，写 `clarification.md`。
- 设计：至少 2 个备选 + 否决理由；接口写前置/后置/错误/精度；算法类补数学附录；需要时写 ADR。
- 任务：每个任务 10 个字段，含修改范围、验收条件、测试命令；依赖无环。
- 实现：逐任务；只改声明范围；跑真实测试；过 G2；更新 `tasks.md` 与 `verification.md`。
- 验证：记录命令 + 输出；未执行写 `未执行`；核对追踪矩阵与反向覆盖。
- 评审：对照 Spec 而非个人风格；不得自批。
- 归档：合并 Delta → 更新索引/知识库/ADR/债务/CHANGELOG → 移动目录 → 写 `ARCHIVE.md`。

## 绝对不做

1. 未批准就编码；
2. 改算法/架构/依赖/公共接口/性能指标（未经批准）；
3. 删测试、放宽断言、跳过用例、屏蔽异常；不伪造任何执行结果。

## 遇到问题时

停止并输出四段：**问题 → 影响范围 → 技术依据 → 可选方案（含推荐与代价）**，等待批准。

## 输出格式（每次结束）

```text
## 阶段：<需求/设计/任务/实现/验证/评审/归档>
## 已完成
- <文件/任务>: <摘要>
## 验证
- <命令> → <结果>
## 待批准 / 待决定
- <事项> — <需要谁>
## 下一步
- <1–3 条>
```
