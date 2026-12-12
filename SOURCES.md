# 来源与借鉴说明（SOURCES）

本文件记录建设本仓库时实际查阅的上游资料、版本、访问日期，以及"借鉴了什么 / 没有借鉴什么"。
原则：**只借鉴机制与结构，不复制实现**；上游许可证要求保留出处，本仓库未引入其代码文件。

调研访问日期：**2026-12-12**（UTC）。

---

## 1. GitHub Spec Kit

| 项目 | 值 |
| --- | --- |
| 仓库 | https://github.com/spec-kit（`github/spec-kit`） |
| 访问方式 | `raw.githubusercontent.com` + GitHub REST API |
| 分支 | `main` |
| 调研 Commit | `425e9b14305d3e19547f36b9371c849c96fe6a74`（提交时间 2026-12-11T20:40:50Z） |
| 许可证 | MIT |
| 实际阅读的文件 | `README.md`、`AGENTS.md`、`templates/constitution-template.md`、`templates/spec-template.md`、`templates/plan-template.md`、`templates/tasks-template.md`、`templates/checklist-template.md`、`templates/commands/{specify,clarify,plan,tasks,analyze,checklist,implement,converge,constitution}.md` |

### 借鉴的机制

1. **阶段化流程**：constitution → specify → clarify → plan → checklist → tasks → analyze → implement → converge 的命令边界与产物依赖。
2. **需求模板结构**：User Scenarios（`Given/When/Then` 验收场景）、Functional Requirements、Key Entities、Success Criteria、Assumptions 的分区方式。
3. **`[NEEDS CLARIFICATION]` 标记 + 数量上限**：把不确定性显式化，而不是让模型猜。本仓库对应实现为 `[待确认: 具体问题]` 与 `clarification-template.md`。
4. **`[P]` 并行任务标记、阶段分组（Setup / Foundational / 按用户故事 / Polish）、任务含精确文件路径**。
5. **Plan 模板中的 Constitution Check 门禁**与"复杂度必须被证明"的取舍思想。
6. **Spec 质量检查清单**（无实现细节、可测、无遗留澄清项）作为 `specs/checklist-template.md` 的基础。
7. **AGENTS.md 只做导航、指向更深文档**的结构（与 OpenAI Harness Engineering 结论一致）。
8. **`converge` 思路**：实现后对比 spec/plan/tasks 与代码现状，把剩余工作追加为任务；本仓库对应 `prompts/verification.md` 与 G4 一致性门禁。

### 未借鉴 / 有意偏离

- 不使用 `specify` CLI、扩展/预设/工作流插件、`{SCRIPT}` 解析器与钩子机制：本仓库不引入第三方 CLI 依赖。
- 不采用 "tests 可选" 的默认策略：本仓库要求验证用例与 VER ID 绑定（见 `agent-rules/testing-rules.md`）。
- 不复制其模板原文（英文、面向通用产品）；本仓库模板为中文重写，并按"决策权在负责人+ChatGPT"的治理要求重排章节。
- 其 PowerShell 脚本要求 PowerShell 7+；本仓库脚本面向 PowerShell 5.1 与 7+。

---

## 2. OpenSpec

| 项目 | 值 |
| --- | --- |
| 仓库 | https://github.com/Fission-AI/OpenSpec |
| 访问方式 | `raw.githubusercontent.com` + GitHub REST API |
| 分支 | `main` |
| 调研 Commit | `051247716d725b5752d00274990cdafc6e5d6322`（提交时间 2026-12-12T01:10:46Z） |
| 许可证 | MIT |
| 实际阅读的文件 | `README.md`、`docs/concepts.md`、`openspec/changes/add-presets/{proposal.md,design.md,tasks.md,.openspec.yaml}`、`openspec/changes/add-presets/specs/cli-preset/spec.md`（Delta 示例）、`openspec/specs/*`（基线结构）、仓库文件树 |

### 借鉴的机制

1. **双轨结构**：`specs/`（当前能力基线）+ `changes/`（进行中的提案），归档时把 Delta 合并进基线。
2. **Delta Spec 三段式**：`## ADDED Requirements` / `## MODIFIED Requirements` / `## REMOVED Requirements`，以及"归档时如何作用于主 Spec"的映射表。
3. **需求写法**：`### Requirement:` + `#### Scenario:` + RFC 2119（SHALL/MUST/SHOULD/MAY），场景用 GIVEN/WHEN/THEN，可直接转为测试。
4. **变更作为自包含文件夹**：proposal / design / tasks / delta specs 放在一起，便于评审与并行。
5. **归档带日期前缀**（`archive/YYYY-MM-DD-<change>`）形成按时间可读的历史。
6. **提案中的 Capabilities 分类**：New Capabilities / Modified Capabilities，明确"影响哪些现有能力"。
7. **任务带"Verify:"子句**：每个任务写明如何验证。

### 未借鉴 / 有意偏离

- 不使用 OpenSpec CLI、schema/profile/preset、`.openspec.yaml` 元数据、skills 生成机制。
- 不采用"一个 change 可跨多 capability 目录并可被多个应用共享"的 store/beta 机制。
- Delta 目录结构改为 `changes/<CHG-ID>/specs/<capability>/spec.md`，并在提案中强制"为什么改 / 影响哪些能力 / 兼容性验证"三节。
- 需求/设计在变更目录中**分文件**（`requirements.md` 与 `design.md`），以满足"需求与设计必须分离"的要求。

---

## 3. OpenAI Harness Engineering

| 项目 | 值 |
| --- | --- |
| 文章 | https://openai.com/index/harness-engineering/ |
| 标题 | Harness engineering: leveraging Codex in an agent-first world |
| 作者 | Ryan Lopopolo（OpenAI） |
| 访问日期 | 2026-12-12 |
| 参考代码 | https://github.com/openai/openai-cookbook |
| cookbook Commit | `70ddb44b10ae224e8ae03e4c8a046c41957a7462`（提交时间 2026-12-11T23:59:34Z） |
| cookbook 实际阅读文件 | `articles/codex_exec_plans.md`（PLANS.md / ExecPlans）、`AGENTS.md` |
| 许可证 | 文章为 OpenAI 版权内容；cookbook 为 MIT |

### 借鉴的机制

1. **AGENTS.md 是目录而不是百科全书**（原文约 100 行）：把上下文预算留给任务本身；单一巨型指令文件会"crowd out"任务、迅速腐化、无法机械校验。→ 本仓库 `AGENTS.md` 只做导航 + 铁律，正文分散到 `knowledge/`、`workflows/`。
2. **渐进式披露（progressive disclosure）**：从小而稳定的入口开始，逐步指向更深的事实来源。→ README 4.3 / AGENTS 第 3 节的读取顺序。
3. **仓库即事实来源（repository knowledge as system of record）**：不在仓库里的知识等于不存在。→ 全部决策、计划、债务、验收记录都必须落在仓库文件中。
4. **执行计划（ExecPlan）作为一等产物**：活文档，含进度日志与决策日志；计划、已完成计划、技术债同仓版本化。→ `changes/<id>/tasks.md` 的进度/决策日志章节 + `knowledge/technical-debt-template.md`。
5. **机械强制而非口头约定**：自定义 linter / 结构测试 / 文档一致性 CI。→ `quality-gates/` + `scripts/validate-standard.ps1`（可被 CI 直接调用）。
6. **黄金原则 + 周期性"垃圾回收"**：把品味固化为可机械检查的规则，持续小步偿还技术债。→ `agent-rules/coding-rules.md`、`profiles/*` 的强制项、`knowledge/technical-debt-template.md` 的偿还节奏。
7. **架构边界显式化**：固定分层、受限依赖方向、跨切面单一入口。→ `knowledge/architecture-template.md` 的"依赖方向与禁止边"章节、`constitution` 架构约束章节。
8. **反馈闭环**：Agent 失败被视为"环境/工具/文档缺口"的信号，修复应回到仓库。→ `workflows/*` 的"失败处理"与 `CHANGELOG.md` 迁移说明。

### 未借鉴 / 有意偏离

- 不采用"最小阻塞式合并门禁 / 高吞吐低审查"策略：本体系面向个人与小团队，要求人工审批 A1–A4。
- 不采用"文档质量评分（QUALITY_SCORE）自动评分""doc-gardening 自动 PR"等需要持续 Agent 调度基础设施的做法；改为在 G4/G5 中人工+脚本抽查。
- 不照搬其 `docs/` 目录名与 `PLANS.md`：本仓库使用 `knowledge/` + `changes/<id>/tasks.md`，避免与 `specs/` 职责重叠。
- 不假设任何特定 CI 平台或自定义 linter 框架；门禁以"可粘贴真实命令输出"为准。

---

## 4. 本仓库的自主设计

以下内容不在上游项目中，为本标准原创（详见 README 与各模板）：

1. **决策权分离模型**：项目负责人 + ChatGPT 决策，Piagent 执行；`agent-rules/decision-boundaries.md` 的"三选一升级路径"（继续/待批/停止）。
2. **统一 ID 体系与追踪矩阵**：`FR/NFR/AC/EDGE/VER/T/CHG/ADR/DEBT/RISK`，`specs/verification-template.md` 的矩阵格式。
3. **审批点 A0–A4 与门禁 G0–G5 的一一映射**，并在变更提案中固化"审批记录"表。
4. **三档初始化**（`minimal` / `standard` / `full`）与"已存在文件跳过 + 报告"的幂等策略。
5. **`validate-standard.ps1` 的行为级校验**：DryRun 与二次初始化在临时目录真实执行，验证不覆盖/不重复。
6. **数值算法"数学附录"模板**：符号表、假设、离散化、稳定性条件、精度指标、参考算例、正确性验证（`specs/design-template.md` 与 `profiles/numerical-algorithm.md`）。
7. **示例项目**：一维热传导显式差分求解器，含真实可运行的 Python 测试与两次变更归档记录。

---

## 5. 许可证处理

- 上游 Spec Kit、OpenSpec、openai-cookbook 均为 MIT：本仓库仅在文档层面借鉴机制，**未复制其源代码或模板原文**，因此不附带其版权声明文本；引用关系在本文件与相关文档中注明。
- OpenAI 文章为版权内容：本仓库只做要点转述与机制借鉴，不转载原文段落。
- **本仓库自身尚未选择许可证**。这是一个需要项目负责人决定的事项，已列入交付报告的"待人工决定"清单；在此之前请勿对外分发。
