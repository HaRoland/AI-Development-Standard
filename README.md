# AI-Development-Standard

面向 AI Agent 协同软件研发的统一工程标准仓库（版本 `1.0.0`）。

本仓库不是某个软件的代码，而是一套**可直接执行**的研发基准：

- 一套项目治理规则（Constitution + Agent 职责边界 + 人工审批点）；
- 一套文档体系（知识库 + 需求 Spec + 技术设计 + 任务 + 验证 + 变更历史）；
- 六套工作流（新项目 / 存量项目 / 新功能 / 缺陷 / 重构 / 发布）；
- 六道质量门禁（G0–G5）；
- 一套项目脚手架与初始化脚本（一条命令生成合规项目）；
- 一套自检脚本（检查文件完整性、占位符、内部引用与初始化安全性）。

所有规范与模板使用中文书写；文件名、标识符、命令、状态值保持英文。

---

## 1. 这个仓库解决什么问题

AI 编码 Agent 的典型失败模式不是"写不出代码"，而是：

| 失败模式 | 本仓库的对应机制 |
| --- | --- |
| 需求未经确认就开始写代码 | `workflows/feature-development.md` + `quality-gates/pre-implementation.md`（G1） |
| Agent 擅自更换算法、模型、求解器或依赖 | `agent-rules/decision-boundaries.md` + `constitution/constitution-template.md` 第 7、10 章 |
| 需求、设计、代码、测试之间没有对应关系 | 统一 ID 体系（FR / NFR / AC / VER / T）+ `specs/verification-template.md` 的追踪矩阵 |
| 文档越写越大，Agent 读不到重点 | `AGENTS.md` 只做导航，正文放 `knowledge/`，按需逐级加载 |
| 改动无法追溯"为什么改" | `changes/`（变更提案 + Delta Spec + 归档）与 `decisions/`（ADR） |
| 测试没跑就宣布通过 | `quality-gates/task-completion.md` 要求粘贴真实命令输出 |
| 小型项目被重流程拖死 | 初始化支持 `minimal` / `standard` / `full` 三档，门禁按档位裁剪 |

---

## 2. 目录导航

| 路径 | 内容 | 何时读 |
| --- | --- | --- |
| `AGENTS.md` | Agent 进入本仓库或生成项目后的唯一入口与铁律 | 每次任务开始 |
| `constitution/` | 项目宪法模板（治理规则最高约束） | 立项、技术路线变更 |
| `knowledge/` | 项目知识库模板：概览、架构、模块、接口、依赖、技术债 | 需要理解系统现状时 |
| `specs/` | 需求、澄清、检查清单、技术设计、数据模型、任务、验证模板 | 需求 → 设计 → 任务 → 验证 |
| `decisions/` | ADR 模板（架构决策记录与编号规则） | 做出不可逆技术决策时 |
| `changes/` | 变更提案、Delta Spec、归档指南 | 对既有系统做增量修改 |
| `workflows/` | 六套可执行流程（输入、角色、步骤、产物、审批点、退出条件） | 不确定"下一步做什么"时 |
| `agent-rules/` | Agent 行为规则：全局、决策边界、编码、测试、文档、评审 | 编码与评审前 |
| `quality-gates/` | G0–G5 门禁检查清单 | 每个阶段收尾 |
| `profiles/` | 技术栈补充规范：C++、数值算法、Qt 桌面、Python | 项目确定技术栈后 |
| `integrations/` | Spec Kit / Piagent / Codex / Claude Code 适配说明 | 接入具体工具时 |
| `prompts/` | 10 个可直接使用的提示词（Pi prompt template 兼容） | 每个研发环节 |
| `scaffold/` | 新项目骨架（由初始化脚本复制并替换占位符） | 仅脚本使用 |
| `scripts/` | `init-project.ps1`、`validate-standard.ps1` | 初始化项目、校验标准 |
| `examples/sample-project/` | 完整示例：从初始化到两次变更归档与验收 | 第一次使用本标准时 |
| `SOURCES.md` | 上游参考资料、版本/Commit、许可证与借鉴范围 | 需要追溯来源时 |

---

## 3. 快速开始

### 3.1 创建一个符合标准的新项目

```powershell
# 预览将创建哪些文件（不写盘）
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\init-project.ps1 `
    -TargetPath D:\COD\MyNewProject -ProjectName MyNewProject -DryRun

# 正式初始化（standard 档）
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\init-project.ps1 `
    -TargetPath D:\COD\MyNewProject -ProjectName MyNewProject

# 小型工具/一次性脚本，可用最小档
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\init-project.ps1 `
    -TargetPath D:\COD\MyTool -ProjectName MyTool -Profile minimal

# 生成初始化报告文件
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\init-project.ps1 `
    -TargetPath D:\COD\MyNewProject -ProjectName MyNewProject `
    -ReportPath D:\COD\MyNewProject\init-report.md

# 同时生成 Pi 适配产物（.pi/prompts、.pi/skills/ai-sdd）
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\init-project.ps1 `
    -TargetPath D:\COD\MyNewProject -ProjectName MyNewProject -WithPiAdapter
```

`full` 档会额外复制 `workflows/`、`prompts/`、`profiles/`、`integrations/` 到项目内，便于离线查阅。
`-AllowNestedTarget` 仅用于生成 `examples/`，正常项目不要使用（脚本默认拒绝在标准仓库内部创建项目）。

脚本约束：仅创建缺失文件；已存在文件一律跳过并记入报告；重复执行不会产生重复目录，也不会覆盖人工填写的内容。它不联网、不安装依赖、不修改任何全局配置。

### 3.2 初始化之后做什么

1. 打开新项目的 `AGENTS.md`，按"读取顺序"加载上下文；
2. 填写 `constitution.md`（技术原则、架构约束、审批规则）；
3. 用 `prompts/requirements-analysis.md` 产出第一份需求 Spec（草稿放 `changes/CHG-.../requirements.md`）；
4. 人工审批 A1/A2/A3 通过后，用 `prompts/implementation.md` 逐任务编码；
5. 按 `quality-gates/` 逐道门禁验证，记录真实命令输出；
6. 验收后按 `changes/archive-guide.md` 合并 Delta 到基线并归档。

### 3.3 校验标准仓库自身

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validate-standard.ps1
# 只做文件/链接/占位符检查，跳过脚本行为测试
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validate-standard.ps1 -SkipScriptTests
```

---

## 4. 核心约定

### 4.1 需求与技术设计分离

- **需求 Spec**（`specs/requirements-template.md`）：只描述"要什么、为什么、如何判定成功"，禁止出现语言、框架、库、类名。
- **技术设计**（`specs/design-template.md`）：描述"怎么做"，可以出现算法、数据结构、接口签名、复杂度、精度。
- 数值/算法类项目在技术设计中附加"数学附录"：定义、公式、变量、假设、离散化、稳定性、精度、参考算例。

### 4.2 能力基线与增量变更（Delta Spec）

- `specs/baseline/<capability>/spec.md`：系统**当前**已具备的能力，是唯一事实来源。
- `changes/<change-id>/specs/<capability>/spec.md`：只写变化，使用 `## ADDED Requirements` / `## MODIFIED Requirements` / `## REMOVED Requirements`。
- 变更验收后合并进基线，原变更目录整体移入 `changes/archive/`。
- 不在本体系内再引入第二套 Spec 管理方式（例如同时维护"全量 spec + delta spec"两份同名文档）。

### 4.3 ID 规则（全局唯一、可追踪）

| 对象 | 格式 | 示例 |
| --- | --- | --- |
| 能力代码 | 3–8 位大写字母/数字 | `HEAT`、`AUTH`、`CLI` |
| 功能需求 | `FR-<CAP>-###` | `FR-HEAT-001` |
| 非功能需求 | `NFR-<CAP>-###` | `NFR-HEAT-002` |
| 验收场景 | `AC-<CAP>-###`（必须挂到某个 FR） | `AC-HEAT-003` |
| 异常/边界 | `EDGE-<CAP>-###` | `EDGE-HEAT-001` |
| 验证用例 | `VER-<CAP>-###`（对应具体测试） | `VER-HEAT-004` |
| 任务 | `T###`（变更内编号，全引用写作 `<change-id>/T003`） | `CHG-20261212-001/T003` |
| 变更 | `CHG-YYYYMMDD-NNN-<slug>` | `CHG-20261212-001-heat1d-solver` |
| 架构决策 | `ADR-NNNN-<slug>` | `ADR-0001-explicit-ftcs-scheme` |
| 技术债 | `DEBT-###` | `DEBT-007` |
| 风险 | `RISK-###` | `RISK-002` |

追踪链固定为：

```text
FR/NFR → AC → 技术设计章节 → T### → VER### → 提交/交付记录
```

`specs/verification-template.md` 中的"追踪矩阵"是这条链的落地表格，评审时逐行核对。

### 4.4 状态词表（保持英文，勿翻译）

- 变更：`Draft` → `Approved` → `InProgress` → `Verified` → `Archived`（异常态 `Blocked`、`Rejected`）
- 任务：`Todo` → `InProgress` → `Blocked` → `Done` → `Verified`（`Cancelled`）
- 需求：`Draft` → `Approved` → `Implemented` → `Verified` → `Deprecated`

### 4.5 占位符规则

- 双花括号包裹的占位符**只允许**初始化脚本替换，模板中不得使用其他花括号占位符。允许集合：
  `{{PROJECT_NAME}}`、`{{PROJECT_ID}}`、`{{PROJECT_ROOT}}`、`{{INIT_DATE}}`、`{{STANDARD_VERSION}}`、`{{STANDARD_ROOT}}`。
- 需要人工填写的地方统一写 `[待填写]`；需要澄清的地方写 `[待确认: 具体问题]`，并在 `clarification` 记录中闭环。
- 未确认的技术信息保持 `[待填写]`，Agent 不得猜测后写成事实。

### 4.6 人工审批点

| 编号 | 审批点 | 通过条件 | 对应门禁 |
| --- | --- | --- | --- |
| A0 | 项目立项/宪法批准 | Constitution 与知识库骨架完成 | G0 |
| A1 | 需求确认 | 需求 Spec 无 `[待确认]`，AC 可测 | G1（前半） |
| A2 | 技术方案确认 | 技术设计、算法/依赖选择、性能指标明确 | G1（后半） |
| A3 | 任务拆解确认 | 每个 FR 至少一个任务，依赖与验收条件完整 | G1（收尾） |
| A4 | 交付验收 | G3/G4/G5 全绿，验证数据真实 | G5 |

审批人默认是项目负责人；ChatGPT 负责方案论证，Piagent 只能"提交待批"，不能自批。

---

## 5. 角色分工（治理要求，不可由 Agent 自行更改）

| 事项 | 决策权 |
| --- | --- |
| 业务需求、数学模型、算法与求解器、架构、技术栈、核心数据结构、接口规范、性能指标与验收方法 | 项目负责人 + ChatGPT |
| 代码库调查、按批准的 Spec 编码、构建调试、单元/集成测试、性能分析、接口集成、代码审查、文档同步、版本封装、交付验证 | Piagent（执行） |

Piagent 发现方案有问题时，必须提交"问题描述 + 影响范围 + 技术依据 + 可选方案"，等待批准后再实施；不得擅自替换算法、模型、求解器、依赖或架构。详见 `agent-rules/decision-boundaries.md`。

---

## 6. 标准自身的版本与升级

- `VERSION`：当前标准版本（语义化版本）。
- `CHANGELOG.md`：每次改动记录"改了什么、为什么、影响哪些模板、已有项目如何迁移"。
- 已初始化项目的 `.ai-standard.json` 记录 `standard_version` 与 `standard_root`；升级时按 CHANGELOG 的迁移说明逐条处理，不覆盖人工内容。
- 修改模板必须同时更新：`VERSION`、`CHANGELOG.md`、受影响的 `scaffold/` 对应文件，并运行 `validate-standard.ps1`。

### 兼容性

- 脚本：Windows PowerShell 5.1 与 PowerShell 7+ 均可运行；不依赖任何第三方模块。
- 编码：所有 Markdown 为 UTF-8（无 BOM）；`.ps1` 为 UTF-8 with BOM（PowerShell 5.1 解析中文所需）。

---

## 7. 许可证与来源

本仓库为个人内部工程规范，**尚未选择开源许可证**（不擅自添加 LICENSE）。上游参考项目的许可证与引用范围见 `SOURCES.md`：只借鉴机制与结构，未复制其整体实现，未引入上游代码文件。
