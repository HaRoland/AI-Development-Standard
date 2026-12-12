# 集成：GitHub Spec Kit

> 调研对象：`github/spec-kit`，Commit `425e9b14305d3e19547f36b9371c849c96fe6a74`（2026-12-12 访问），MIT 许可证。
> 定位：**参考与可选工具**，不是本标准的依赖。本项目不使用其 CLI、扩展、预设或工作流引擎。

---

## 1. 两者的关系

| 维度 | Spec Kit | 本 标准 |
| --- | --- | --- |
| 运行形态 | `specify` CLI + 各 Agent 的命令/技能、扩展、预设、工作流 | 纯 Markdown + 两个 PowerShell 脚本 |
| 流程 | constitution → specify → clarify → plan → checklist → tasks → analyze → implement → converge | 同源流程，落地为 `workflows/` + `quality-gates/` + 审批点 |
| Spec 管理 | 每 feature 一个 `specs/NNN-name/` 目录（全量 spec） | 基线 `specs/baseline/` + 变更 Delta（增量） |
| 追踪机制 | 任务按 user story 分组，`[P]` 并行标记 | FR/NFR/AC/VER/T ID + 追踪矩阵 |
| 依赖 | Python 3.11+、uv、PowerShell 7+ | Windows PowerShell 5.1+ / PowerShell 7+，零第三方依赖 |

## 2. 如果你想同时使用 Spec Kit

可以，但必须避免"两套 Spec 流程"打架。推荐两种模式：

### 模式 A：只用其模板思路（推荐）

不安装 CLI，只把 `specs/requirements-template.md`、`specs/design-template.md`、`specs/task-template.md` 当作写作范本。
**基线仍以 `specs/baseline/` 为准**，变更仍走 `changes/`。

### 模式 B：用 Spec Kit 生成草稿，再纳入本标准

1. 在临时目录运行 `specify init`，产出 `specs/NNN-feature/spec.md`、`plan.md`、`tasks.md`；
2. **人工走查**后将内容迁移为：
   - `spec.md` → `changes/<CHG-ID>/requirements.md` + Delta Spec
   - `plan.md` → `changes/<CHG-ID>/design.md`
   - `tasks.md` → `changes/<CHG-ID>/tasks.md`（补齐 10 个必填字段）
3. 临时目录**不纳入**项目版本库，避免出现第二套事实来源。

禁止：同时维护 `specs/NNN-feature/spec.md` 与 `changes/<id>/requirements.md` 两份"同名需求"。

## 3. 概念映射

| Spec Kit | 本标准 | 备注 |
| --- | --- | --- |
| Constitution | `constitution.md` | 本标准增加了决策权、审批点、技术路线变更机制 |
| specify | `prompts/requirements-analysis.md` + `specs/requirements-template.md` | 强制需求/设计分离 |
| clarify | `specs/clarification-template.md` | 保留"最多 3 个高影响问题"的约束 |
| plan | `prompts/technical-design.md` + `specs/design-template.md` | 增加数学附录与 ADR 联动 |
| checklist | `specs/checklist-template.md` | **评审者**打分，Agent 只填证据 |
| tasks | `specs/task-template.md` | 每任务 10 个必填字段 + 修改范围 |
| analyze | G4 `quality-gates/spec-conformance.md` | 正反向覆盖检查 + 语义抽查 |
| implement | `prompts/implementation.md` + G2 | 逐任务门禁 |
| converge | `prompts/verification.md` + G4 | 实现后对照 spec/plan/tasks 补齐差距 |
| `AGENTS.md`（其仓库自身） | `AGENTS.md`（本标准） | 都只做导航与规则 |

## 4. 值得注意的上游设计（我们采纳的）

1. **命令即文件**：每个阶段一个 Markdown，含 `Outline` 与硬性约束，便于替换与审查。
2. **`[NEEDS CLARIFICATION]` 上限 3 个**：防止需求文档变成问题清单。
3. **任务含精确文件路径 + `[P]` 并行标记**：可直接映射为执行计划。
4. **Plan 中的 Constitution Check**：设计阶段就检查架构约束，而不是评审时才发现。
5. **`converge` 的"以 spec/plan/tasks 为唯一意图来源"**：避免用 git diff 猜测意图。

## 5. 我们有意不采纳的

| 上游做法 | 不采纳原因 |
| --- | --- |
| `{SCRIPT}` 占位符 + 模板解析器 | 引入运行时依赖，与"零依赖脚本"冲突 |
| 扩展/预设/工作流插件体系 | 对个人与小团队过重；本标准用目录 + 明文规则替代 |
| tests 可选 | 本标准要求 VER 与需求绑定，测试不可选 |
| 以分支名推导 spec 目录 | 依赖 git 分支约定，容易出错；本标准用显式 `CHG-ID` |
| PowerShell 7+ only | 目标机器可能只有 5.1；本标准兼容两者 |

## 6. 许可证与引用

- Spec Kit 为 MIT。本标准**未复制**其模板原文或源代码；结构借鉴关系记录在 `SOURCES.md`。
- 若你将 Spec Kit 的模板文本直接引入本项目，请自行保留其 MIT 许可声明。
