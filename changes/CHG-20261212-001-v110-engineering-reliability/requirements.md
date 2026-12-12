# 需求 Spec：V1.1.0 工程可靠性改进

<!-- approval-scope:begin stage=A1 -->

> 能力代码：`STD` ｜ 变更：`CHG-20261212-001-v110-engineering-reliability` ｜ 状态：`Draft`
> 起草：Piagent（依独立审查意见） ｜ 决策人：项目负责人 + ChatGPT ｜ 日期：2026-12-12
>
> 本文件只写"要什么、如何判定成功"。实现方式见同目录 `design.md`。
> 需求语义未决处不得由 Agent 默认实现，必须进入 `clarification.md`。

---

## 1. 业务目标

把 V1.0.0 的"文档化标准"升级为**可机械验证的工程闭环**：审批能绑定被批准的内容、生命周期不再自相矛盾、
生成项目在任何档位下都能按自身文档执行、任务状态机可被脚本校验、示例证据可区分真实与模拟。

**不做会怎样**：审批与门禁只能靠自觉，Agent 与人都能"声称已批准"，标准失去治理价值。

## 2. 范围

### 2.1 本次包含

- 审批记录结构、内容绑定、失效与依赖传播、检查脚本、信任边界声明。
- 生命周期重排（A0–A5、G0–G5），全仓库旧流程清零。
- 生成项目路径映射与三档自包含（含 Pi 适配开关）。
- 阶段权限矩阵、原型授权与隔离、语义未决不默认实现。
- 任务状态机与 Verified 授予、恢复与幂等。
- 示例工程对齐、边界测试、证据真实标注、干净重跑。
- 三个校验脚本 + GitHub Actions。
- 初始化脚本健壮性。
- 版本、迁移、影响清单、来源更新。

### 2.2 本次不包含

- 更换 SSO/数字签名/GPG 验证身份的方案（可由项目自行叠加）。
- 非 Windows CI（Linux/macOS runner）。
- 新增技术栈 profile（C++/Qt/数值/Python 维持现状）。
- 重写 V1.0.0 已归档的示例证据。
- 引入任何第三方依赖或 Agent 框架。

## 3. 用户场景

### 场景 A：审批可验证（P1）

作为项目负责人，我批准需求后修改了设计，希望系统告诉我"哪些下游审批已失效"，而不是继续显示"已批准"。

### 场景 B：生成项目可执行（P1）

作为使用者，我用 `minimal` 档初始化项目后，希望 `AGENTS.md` 引用的每个文件都真实存在，Prompt 不会指向不存在的模板。

### 场景 C：只读工作不被阻塞（P1）

作为编码 Agent，我在需求尚未批准时被要求"先调查现有代码并起草需求"，希望不必先拿到 A1。

### 场景 D：任务状态可信（P1）

作为评审人，我希望 `Verified` 只能由预批准门禁或人工授予，且下游任务只在 `Verified` 后解除阻塞。

### 场景 E：发布不再与验收打架（P1）

作为负责人，我希望一个版本能包含多个已验收并归档的变更，发布前单独做 A5。

## 4. 功能需求（FR）

### 4.1 审批机制（修订一）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-001` | 每个变更 **MUST** 提供机器可读审批记录 `approvals.json`，每条记录包含：变更 ID、审批阶段（A0–A5）、批准人、批准时间（ISO 8601 含时区）、批准对象路径、内容版本标识、内容 SHA-256、**哈希模式（`hash_mode`：`scope`/`file`，各阶段取值见 `design.md` §2.2 规则表）**、审批阶段依赖 `depends_on`、门禁证据依赖 `gates_required`（与 `depends_on` 为不同数据结构）、是否模拟（`simulated`，**`true` 在真实门禁中默认拒绝，仅显式演练开关可接受**）；A5 阶段 **MUST** 额外包含最终代码 `commit_sha`（40 位 hex），其余阶段该字段必须为 `null`。记录结构 **MUST** 可被脚本按固定 schema（`approval-record/v1`）校验。 | P1 |
| `FR-STD-002` | 审批 **MUST** 绑定被批准内容；内容在哈希范围内变化后该审批 **MUST** 判为失效（哈希不匹配），失效 **MUST** 按依赖关系向下游传播：A1→A2→A3；A4 依赖 A1/A2/A3；A5 依赖 G5 与所含变更的 A4。**哈希规范化 MUST 仅限 UTF-8 BOM 与换行符，不得删除行尾空白、不得裁剪末尾换行、不得改动其他字符。** 当记录为 `hash_mode=scope` 而标记被删除、清空或破坏时 **MUST** 判 `INVALID`，**MUST NOT** 降级为整文件回退。scope 解析 **MUST** 忽略 fenced code block 内的示例标记；多 `target` **MUST** 按确定性算法组合（含文件路径与无歧义文件边界）；`target` 路径 **MUST** 通过越界与符号链接安全检查（违反 → `INVALID`）。 | P1 |
| `FR-STD-003` | `tasks.md` **MUST** 将"任务定义"与"执行状态/日志"分离；A3 的哈希范围 **MUST** 只覆盖任务定义，执行状态、执行日志、决策日志、阻塞记录的正常更新 **MUST NOT** 导致 A3 失效。 | P1 |
| `FR-STD-004` | 系统 **MUST** 提供确定性脚本 `scripts/check-approval.ps1`，检查：审批缺失、记录结构非法、哈希不匹配、下游审批过期；退出码区分通过/失败；输出可读表格与机器可读结果。 | P1 |
| `FR-STD-005` | 标准 **MUST** 明确写出审批信任边界：SHA-256 只证明"被批准内容与当前内容一致"，**不证明**批准人身份、不防伪造、不替代签名；Agent **MUST NOT** 自行写入人工审批或修改已批准内容；未建立外部强制机制（分支保护/签名/服务端校验）的部分 **MUST** 如实声明。 | P1 |

### 4.2 生命周期与验收归档（修订二）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-010` | 标准 **MUST** 统一采用以下顺序：A0 → A1 → A2 → A3 → G1 → 实现/G2 → G3 → G4 → **A4（变更验收）** → Delta 合并与归档 → 版本冻结/构建/测试/封装 → **G5** → **A5（版本发布审批）** → Release。任一文件 **MUST NOT** 保留与此次序冲突的旧定义。 | P1 |
| `FR-STD-011` | A4 **MUST** 只针对单个功能变更（验收其 G3/G4 证据与 Spec 一致性）；A5 **MUST** 只针对正式交付版本，且 **MUST** 绑定最终代码 Commit SHA、交付清单（含交付物路径与每个文件的 SHA-256）与交付文件哈希（三者一致方可通过）。一个正式版本 **MUST** 允许包含多个已完成 A4 并归档的变更。 | P1 |
| `FR-STD-012` | 变更归档前置条件 **MUST NOT** 引用 G5 或 A5；G5 **MUST NOT** 要求变更尚未归档。 | P1 |

### 4.3 生成项目路径与档位（修订三）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-020` | 标准 **MUST** 提供"标准文件 → 生成项目路径"映射表，覆盖 `quality-gates/`→`quality/gates/`、`specs/*-template.md`→`templates/`、`changes/archive-guide.md`、`profiles/`、`workflows/`、`prompts/`、`agent-rules/`、`.pi/prompts/`、`.pi/skills/ai-sdd/SKILL.md`；映射 **MUST** 由初始化脚本与校验脚本共同遵守。 | P1 |
| `FR-STD-021` | `minimal` / `standard` / `full` 三档与 `-WithPiAdapter` 开关的 **MUST** 组合均能生成"自包含"项目：项目内每个 Markdown 引用 **MUST** 指向存在的文件；每个被复制或生成的 Prompt/Skill **MUST** 只依赖该档位实际存在的文件。 | P1 |
| `FR-STD-022` | `minimal` 档 **MUST** 具备完整可执行的轻量流程（自包含 AGENTS、轻量门禁 G1-lite/G2-lite、核心模板 requirements/design/tasks/verification），**MUST NOT** 生成引用缺失目录的 Prompt 或规范。 | P1 |
| `FR-STD-023` | 生成项目 **MUST** 记录标准版本、标准提交（可得时）与受管文件哈希；项目行为 **MUST NOT** 依赖标准仓库的实时内容（离线/移动后仍可用）。 | P1 |
| `FR-STD-024` | 项目整体移动到另一路径或另一台计算机后，在无网络、无标准仓库的条件下，项目内校验脚本 **MUST** 能通过（或仅报告与标准仓库无关的问题）。 | P2 |

### 4.4 阶段权限（修订四）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-030` | 标准 **MUST** 定义阶段权限矩阵，至少区分：只读调查、需求澄清、技术研究、文档起草（均 **MUST NOT** 要求 A1/A2/A3）、正式业务代码修改（**MUST** 要求 A1/A2/A3 + G1）、原型/实验（**MUST** 要求授权与隔离）、高影响变更（**MUST** 停止并申请）。矩阵 **MUST** 在 AGENTS、Agent Rules、Prompts、Skill 中一致引用，不得各写一套。 | P1 |
| `FR-STD-031` | 原型/实验代码 **MUST** 有明确书面授权（范围、时限、隔离位置、禁止合入）、**MUST** 位于独立目录或分支、**MUST NOT** 被引用为正式实现；**MUST NOT** 以原型名义绕过 A1/A2/A3。 | P1 |
| `FR-STD-032` | 涉及行为语义的未决问题（异常行为、默认值、边界语义、单位/精度）**MUST** 进入澄清流程并获得批准；Agent **MUST NOT** 自行选择默认实现并当作已确认需求。 | P1 |

### 4.5 任务状态机（修订五）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-040` | 标准 **MUST** 定义六种状态 `Todo` / `InProgress` / `Blocked` / `Done` / `Verified` / `Cancelled` 的进入条件、退出条件、执行角色与异常处理；**MUST** 定义合法转换集合。 | P1 |
| `FR-STD-041` | G2 门禁 **MUST** 与状态机一致：G2 是任务进入 `Done` 的前置条件与证据，**MUST NOT** 要求任务在实现未完成时提前标记 `Done`；任务状态表 **MUST** 可被脚本按合法转换集校验。 | P1 |
| `FR-STD-042` | `Verified` **MUST** 由预先批准的自动化门禁（`-VerifyTask`，仅非关键任务）或人工验收授予；**MUST NOT** 由 Agent 自行授予。**关键任务的判定标准与清单 MUST 在 A3 批准时确定**，Agent **MUST NOT** 自行增删或修改关键任务标记。`-VerifyTask` 的命令执行 **MUST** 受约束：命令与任务定义区"测试方法"规范化后完全相等才执行（禁止拼接/追加/替换）、**MUST** 用直接进程启动且禁止 `Invoke-Expression` 等 shell 二次解析、**MUST** 有超时与输出上限、工作目录 **MUST** 限定在项目根内。 | P1 |
| `FR-STD-043` | 下游任务依赖 **MUST** 只在上游 `Verified` 后解除阻塞；`Done` 但未 `Verified` **MUST** 仍视为阻塞。 | P1 |
| `FR-STD-044` | 执行中断后 **MUST** 能从持久化状态（状态表 + 日志最后事件）恢复并确定下一步；重复执行已完成任务 **MUST NOT** 无条件重做（需显式 `-RedoTask` 或显式状态回退并记录）。 | P2 |

### 4.6 示例工程（修订六）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-050` | 示例工程 **MUST** 遵守修订后的流程与模板（A4/A5、审批记录、任务状态定义/状态分离），并 **MUST** 明确标注所有演示性审批为"示例（模拟）"，不得作为真实审批证明。 | P1 |
| `FR-STD-051` | 示例 **MUST** 补齐此前未独立验证的边界：CSV 覆盖已存在文件、最小网格 `nx=3` 的 CSV/求解路径；并 **MUST** 消除 CSV 格式与项目宪法数据版本条款的冲突。 | P1 |
| `FR-STD-052` | 示例的"本次运行证据" **MUST** 来自干净检出后的实际执行（构建/运行、全量测试、参考算例、性能命令）；**MUST NOT** 直接复用旧版本测量值充当新版本实测。 | P1 |
| `FR-STD-053` | 历史验证记录 **MUST NOT** 被篡改；改进 **MUST** 以追加"修订记录"的方式说明，并保留原始执行结果。 | P1 |

### 4.7 自动化质量门禁（修订七）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-060` | 系统 **MUST** 提供 `validate-project.ps1`（项目级）、`validate-change.ps1`（变更级）、`check-approval.ps1`（审批级）三个脚本；三者 **MUST** 零第三方依赖、兼容 PowerShell 5.1 与 7+、退出码语义一致（`0` 通过 / `1` 存在错误 / `2` 用法或解析错误；`-VerifyTask` 测试未通过时为 `3`）。各自的检查项范围见 `FR-STD-061`。 | P1 |
| `FR-STD-061` | 校验 **MUST** 至少覆盖：项目结构、引用路径、必需模板、规范版本一致性、审批记录与内容一致性、需求 ID 唯一性、需求↔任务↔验证引用完整性、任务依赖 DAG 与循环检测、合法状态转换、Delta Spec 基本结构、生成项目实际可用性。 | P1 |
| `FR-STD-062` | 校验 **MUST** 限定为机械可判定项；**MUST NOT** 用关键词搜索冒充"技术方案合理性审查"；语义审查仍由 G1/G4 人工门禁负责，且脚本输出 **MUST** 明确这一点。 | P1 |
| `FR-STD-063` | 仓库 **MUST** 提供 `.github/workflows/validate-standard.yml`，在 `push` 与 `pull_request` 上执行：标准仓库校验、初始化行为测试（三档 × Pi 开关）、生成项目校验、示例工程测试；**MUST** 在 Windows PowerShell 5.1 与 PowerShell 7 两个执行环境中各跑一遍。 | P1 |
| `FR-STD-064` | CI **MUST** 采用最小权限（仅 `contents: read`），**MUST NOT** 声明或使用任何 secrets/凭据，**MUST NOT** 上传构建产物或本地文件为 artifact，**MUST NOT** 修改仓库设置、分支保护，**MUST NOT** 具备向远端推送代码的能力。 | P1 |

### 4.8 初始化脚本健壮性（修订八）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-070` | 初始化 **MUST** 校验目标路径合法性（非法字符、盘符根、仓库内部、非目录、已存在文件），并 **MUST** 防护符号链接/Junction 导致的越界写入：解析后的写入路径 **MUST** 始终位于目标根之下；检测到重解析点 **MUST** 拒绝或要求显式开关。 | P1 |
| `FR-STD-071` | 初始化 **MUST** 在写盘前预检标准仓库完整性（`VERSION` 格式、必需模板清单、`standard-manifest.json` 文件哈希）；当标准仓库版本与目标项目已记录的 `standard_version` 不一致时 **MUST** 拒绝执行并说明迁移路径（除非显式 `-AllowVersionMismatch`）。 | P1 |
| `FR-STD-072` | 初始化输入 **MUST** 安全处理：JSON **MUST** 由序列化器生成（禁止手拼字符串）；`ReportPath` 已存在时 **MUST** 默认失败（除非显式 `-ForceReport`）；自动推导与显式传入的 `ProjectId` **MUST** 使用同一规范化规则且不一致时报错。 | P1 |
| `FR-STD-073` | 重复初始化 **MUST** 不覆盖人工内容；档位或 Pi 适配变化时 **MUST** 报告差异（新增/缺失/不适用）且 **MUST NOT** 静默删除文件；初始化失败时 **MUST** 报告失败阶段、路径、原因与已完成项。 | P1 |

### 4.9 版本与迁移（交付约束组：任务书 §10，非八项改进需求）

> 说明：本组不属独立审查提出的八项改进，而是本次交付的版本管理要求，单独成组避免混淆。

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-080` | V1.1.0 **MUST** 提供 `VERSION`=1.1.0、`CHANGELOG.md` 条目、`MIGRATION-1.0.0-to-1.1.0.md`、受影响文件清单、兼容性说明、`SOURCES.md` 更新记录。 | P1 |
| `FR-STD-081` | **MUST** 保留 V1.0.0 的全部 Git 历史与已归档文件；**MUST NOT** 删除或重写既有历史；**MUST NOT** 添加开源许可证。 | P1 |

### 4.10 交付方式（交付约束组：任务书 §11，非八项改进需求）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-090` | 全部修订 **MUST** 在分支 `feature/v1.1.0-engineering-reliability` 完成，推送后创建指向 `main` 的 PR；**MUST NOT** 强制推送、**MUST NOT** 重写 `main`、**MUST NOT** 自行合并 PR 或宣布正式验收。 | P1 |

## 5. 非功能需求（NFR）

| ID | 类别 | 指标 | 目标值 | 测量方法 |
| --- | --- | --- | --- | --- |
| `NFR-STD-001` | 依赖 | 第三方运行时依赖 | 0 | 脚本仅用内置 cmdlet/.NET；审查 import/模块 |
| `NFR-STD-002` | 兼容性 | PowerShell 5.1 与 7+ | 两者均通过全部脚本测试 | 双版本执行 CI 矩阵 |
| `NFR-STD-003` | 确定性 | 相同输入产生相同输出 | 哈希/校验结果一致；无时间戳进入哈希 | 重复运行比较 |
| `NFR-STD-004` | 性能 | 标准仓库全量校验（含 6 次初始化） | ≤ 180 s（CI 单版本） | 计时输出 |
| `NFR-STD-005` | 可读性 | 中文正文、英文标识符 | 100% | 抽查 + 校验器 |
| `NFR-STD-006` | 离线 | 校验与示例测试无需网络 | 断网通过 | 断网执行 |

## 6. 输入与输出

| 方向 | 内容 | 约束 |
| --- | --- | --- |
| 输入 | V1.0.0 仓库快照、独立审查意见（8 类）、既有模板/脚本/示例 | 只读基线 `e5b1f6f` |
| 输出 | V1.1.0 仓库内容、5 个校验脚本/测试、CI 工作流、迁移与影响文档、PR | 分支提交，不合并 |

## 7. 异常与边界（EDGE）

| ID | 条件 | 期望行为 |
| --- | --- | --- |
| `EDGE-STD-001` | `approvals.json` 缺失 | `check-approval.ps1` 退出码非 0，指出缺失阶段 |
| `EDGE-STD-002` | 审批后修改被批准内容 | 哈希不匹配 → 该阶段失效，并标记下游过期 |
| `EDGE-STD-003` | 只改 `tasks.md` 状态/日志 | A3 仍有效（哈希范围不含状态） |
| `EDGE-STD-004` | `approvals.json` 记录缺少必填字段或阶段非法 | 结构错误，退出码非 0 |
| `EDGE-STD-005` | 任务依赖成环 | `validate-change.ps1` 报错并给出环路径 |
| `EDGE-STD-006` | 状态非法跳转（如 `Todo`→`Verified`） | 校验失败 |
| `EDGE-STD-007` | 目标路径位于标准仓库内部 / 盘符根 / 已存在文件 | 初始化拒绝并说明 |
| `EDGE-STD-008` | 目标路径含 Junction/Symlink 指向外部 | 默认拒绝；`-AllowReparsePoints` 才继续并警告 |
| `EDGE-STD-009` | `ReportPath` 已存在 | 默认失败；`-ForceReport` 才覆盖并记录 |
| `EDGE-STD-010` | 路径含中文/空格/Unicode | 正常创建；命令引用带引号 |
| `EDGE-STD-011` | 标准模板缺失 | 预检失败，不写任何文件 |
| `EDGE-STD-012` | 二次初始化换档位 | 不删除已有文件；报告新增/缺失/不适用 |
| `EDGE-STD-013` | 示例在无网络干净检出运行 | 全部测试与算例通过 |
| `EDGE-STD-014` | CSV 目标文件已存在 | 覆盖并在接口文档声明；有测试 |
| `EDGE-STD-015` | `nx=3`（最小网格）导出 | 正常 3 行数据 |
| `EDGE-STD-016` | 记录 `hash_mode=scope` 但标记被删除/清空/破坏 | 判 `INVALID`，不回退整文件 |
| `EDGE-STD-017` | `-VerifyTask` 传入与定义区不一致的命令，或命令超时/输出超限 | 不一致 → 拒绝（退出码 2）；超时/超限 → 按失败处理（退出码 3，证据标 `timeout`/`truncated`） |
| `EDGE-STD-018` | 审批 `target` 路径含 `..`/盘符/UNC/绝对路径，或解析后越出根、或经符号链接指向根外 | 判 `INVALID`，不计算哈希 |
| `EDGE-STD-019` | release-manifest 交付路径越界/重复/文件缺失，或版本与 `VERSION` 不一致 | 逐项判 `INVALID`，A5 不通过 |

## 8. 验收标准（AC）

### 审批（FR-STD-001..005）

- `AC-STD-001`：GIVEN 一个含 A1/A2/A3 记录的变更，WHEN 运行 `check-approval.ps1`，THEN 退出码 0 并输出三个阶段"有效"。
- `AC-STD-002`：GIVEN 上述变更，WHEN 修改 `design.md` 的哈希范围内内容，THEN `check-approval.ps1` 报 A2 哈希不匹配、A3 下游过期，退出码非 0。
- `AC-STD-003`：GIVEN 同上，WHEN 只修改 `tasks.md` 的状态表与执行日志，THEN A3 仍有效，退出码 0。
- `AC-STD-004`：GIVEN `approvals.json` 删除 `stage` 字段，WHEN 运行检查，THEN 报结构错误。
- `AC-STD-005`：GIVEN 标准文档，WHEN 检索信任边界，THEN `README`、`agent-rules`、`integrations/piagent.md` 均明确"哈希不证明身份、Agent 不得自批"。
- `AC-STD-006`（FR-STD-002）：GIVEN 记录 `hash_mode=scope`，WHEN 删除或破坏标记，THEN `check-approval.ps1` 判 `INVALID`（退出码非 0），**不**回退为整文件哈希。

### 生命周期（FR-STD-010..012）

- `AC-STD-010`：GIVEN 全仓库文档，WHEN 运行 `validate-standard.ps1`，THEN 无"A4 需要 G5"或"G5 需要归档"的冲突描述（由清单/交叉引用检查覆盖）。
- `AC-STD-011`：GIVEN 两个已 A4 并归档的变更，WHEN 执行发布流程，THEN G5 与 A5 只针对版本，且不需要重新 A4。
- `AC-STD-013`（FR-STD-012）：GIVEN `changes/archive-guide.md` 与 `quality-gates/release-acceptance.md`，WHEN 检查前置条件，THEN 归档前置不含 G5/A5，且 G5 不要求变更处于未归档状态。
- `AC-STD-012`（FR-STD-011）：GIVEN 一个 A5 记录，WHEN 运行检查，THEN 记录 `commit_sha`、发布清单 Commit、交付文件重算哈希三者一致，且 git 可用时与 `git rev-parse HEAD` 相等；任一不符判 `INVALID`。

### 档位与路径（FR-STD-020..024）

- `AC-STD-020`：GIVEN 6 种组合（3 档 × Pi 开关），WHEN 初始化并运行 `validate-project.ps1`，THEN 全部引用可解析、退出码 0。
- `AC-STD-021`：GIVEN `minimal` 项目，WHEN 打开 `AGENTS.md`，THEN 其中每个文件引用都存在（含轻量门禁与核心模板）。
- `AC-STD-022`：GIVEN 生成项目，WHEN 移动到新目录并断网，THEN `validate-project.ps1` 与示例测试通过。
- `AC-STD-023`（FR-STD-023）：GIVEN 生成项目，WHEN 检查 `.ai-standard.json`，THEN 含 `standard_version`、`standard_commit`（有真实 SHA 记 sha，否则 `unknown`，不得推测）、`file_hashes`，且受管文件重算哈希与清单一致。
- `AC-STD-024`（FR-STD-020）：GIVEN `docs/PATH-MAP.md` 与初始化产物，WHEN 逐条比对，THEN 每条标准文件→项目路径的映射与实际生成结果一致，无未登记映射。

### 阶段权限（FR-STD-030..032）

- `AC-STD-030`：GIVEN 未批准变更，WHEN Agent 执行只读调查/起草需求，THEN 允许且 Skill/Prompt 不要求 A1。
- `AC-STD-031`：GIVEN 未批准变更，WHEN Agent 尝试修改业务代码，THEN 被阻止并输出待批准清单。
- `AC-STD-032`：GIVEN 需求缺少异常行为定义，WHEN Agent 实现，THEN 必须停止并进入澄清。
- `AC-STD-033`（FR-STD-031）：GIVEN 已授权的原型位于 `prototype/<slug>/`，WHEN 正式模块引用原型代码或原型文件出现在交付物中，THEN 校验报错；原型授权文件缺范围/时限/隔离 → 校验失败。

### 任务状态（FR-STD-040..044）

- `AC-STD-040`（FR-STD-040）：GIVEN 任务从 `Todo`，WHEN 直接标 `Verified`，THEN `validate-change.ps1` 报非法转换。
- `AC-STD-041`（FR-STD-043）：GIVEN 任务 `Done` 但上游/自身未 `Verified`，WHEN 校验依赖，THEN 下游仍为阻塞。
- `AC-STD-042`（FR-STD-044）：GIVEN 中断后重新进入，WHEN 读取状态表与日志，THEN 能确定下一步且不重复执行已完成任务。
- `AC-STD-043`（FR-STD-041）：GIVEN 修订后的 G2 门禁与状态机，WHEN 对照检查，THEN G2 定义为 `Done` 的前置条件，无"提前 Done"矛盾。
- `AC-STD-044`（FR-STD-042）：GIVEN 非关键任务，WHEN `-VerifyTask` 真实执行批准的验证命令且退出码 0，THEN 状态变为 `Verified` 并留存证据；GIVEN 关键任务，WHEN 同样操作，THEN 拒绝授予并要求人工验收；GIVEN 任何任务，WHEN Agent 试图直接写 `Verified`，THEN 校验失败。
- `AC-STD-045`（FR-STD-042）：GIVEN `-TestCommand` 与定义区不一致（拼接/追加），WHEN 执行，THEN 拒绝（退出码 2）；GIVEN 命令超时，WHEN 超过 `-TimeoutSec`，THEN 进程被杀、判失败（退出码 3，证据含 `timeout`）；GIVEN 超大输出，THEN 截断并标 `truncated`，证据仍存全量哈希。

### 示例（FR-STD-050..053）

- `AC-STD-050`：GIVEN 示例仓库，WHEN 查看审批记录，THEN 每条含 `"simulated": true` 与示例说明。
- `AC-STD-051`：GIVEN 干净检出，WHEN 运行全量测试，THEN 新增边界用例通过，数量与结果本次实测记录。
- `AC-STD-052`：GIVEN 示例宪法与 CSV 接口文档，WHEN 对照，THEN 版本策略表述一致。
- `AC-STD-053`（FR-STD-053）：GIVEN 已归档的历史验证文件，WHEN `git diff main..HEAD`，THEN 历史 `verification.md` 等原始记录未被修改（仅追加修订记录）。
- `AC-STD-054`（FR-STD-052）：GIVEN 干净检出，WHEN 运行性能测量，THEN 记录包含本次实际命令与输出（时间戳晚于本次检出），不得引用旧版本数值。

### 自动化与 CI（FR-STD-060..064）

- `AC-STD-060`：GIVEN 标准仓库，WHEN 运行三个脚本，THEN 各自退出码符合定义，且无第三方依赖。
- `AC-STD-061`：GIVEN 人为构造 11 类缺陷（ID 重复、追踪断链、环依赖、非法状态、Delta 结构错误等），WHEN 校验，THEN 每类均被捕获（负向测试）。
- `AC-STD-062`（FR-STD-063）：GIVEN 推送分支，WHEN GitHub Actions 运行，THEN 两个 PowerShell 执行环境均绿；日志中无敏感信息。
- `AC-STD-063`（FR-STD-063）：GIVEN workflow 文件，WHEN 检查触发与步骤，THEN 含 push/pull_request 触发与四类测试步骤（标准校验/初始化行为/生成项目/示例）。
- `AC-STD-064`（FR-STD-064）：GIVEN workflow 文件，WHEN 检查权限与凭据，THEN 仅 `contents: read`、无 secrets、无 artifact 上传、无推送能力。
- `AC-STD-065`（FR-STD-062）：GIVEN 三个校验脚本的输出，WHEN 检查，THEN 含"语义审查由 G1/G4 人工门禁负责"声明行，且不出现以关键词匹配冒充"方案合理性"的结论。

### 初始化（FR-STD-070..073）

- `AC-STD-070`（FR-STD-070）：GIVEN 目标为已存在文件、盘符根、仓库内部、Junction，WHEN 初始化，THEN 拒绝且给出原因，未写入任何文件。
- `AC-STD-071`（FR-STD-072）：GIVEN `ReportPath` 已存在，WHEN 初始化，THEN 失败；加 `-ForceReport` 才覆盖。
- `AC-STD-072`（FR-STD-073）：GIVEN 已初始化项目，WHEN 用不同档位再次初始化，THEN 不删除文件并报告差异。
- `AC-STD-073`（FR-STD-071）：GIVEN 标准仓库模板缺失或版本与清单不一致，WHEN 执行初始化，THEN 预检失败、退出非 0，且未写入任何文件。

### 版本（FR-STD-080..081）

- `AC-STD-080`：GIVEN 分支完成，WHEN 检查，THEN `VERSION`=1.1.0、CHANGELOG 有对应条目、迁移/影响文档存在、SOURCES 有更新记录。
- `AC-STD-081`：GIVEN 仓库历史，WHEN `git log main..HEAD`，THEN main 未被改写；无 LICENSE 文件。

### 交付方式（FR-STD-090）

- `AC-STD-090`：GIVEN 分支已推送，WHEN 检查 PR，THEN PR 指向 `main`、状态 open、未合并；`main` SHA 与基线 `e5b1f6f` 一致；r1/r2/r3/r4 提交历史完整保留。

## 9. 依赖与假设

| 类型 | 内容 | 影响 | 若不成立 |
| --- | --- | --- | --- |
| 依赖 | Windows PowerShell 5.1 / 7+ 可执行 | 脚本测试基线 | 仅声明未验证，不宣称通过 |
| 依赖 | GitHub Actions windows runner 提供 python | 示例测试 | 在 workflow 中显式 setup-python |
| 假设 | 审批人由项目负责人手工填写 `approvals.json` | 信任边界 | 已在文档声明局限 |
| 假设 | 项目内测试命令可由人工在 G2 记录 | Verified 证据 | 关键任务强制人工验收 |

<!-- approval-scope:end stage=A1 -->

## 10. 澄清问题状态

### 10.1 已决（2026-12-13 审查指示；待 A1 签署后随需求正式生效）

| 问题 | 决定 | 落地位置 |
| --- | --- | --- |
| `Q-001` | 采用 JSON 审批记录，明确 Schema 版本（`approval-record/v1`） | `design.md` §2.1 |
| `Q-002` | 采用 approval-scope 标记 + SHA-256；**r3/r4 修正**：规范化仅 BOM+换行；按 `hash_mode` 判定——scope 记录无/坏标记 → `INVALID`（不回退），file 记录整文件比对；标记重复或格式错误 → `INVALID` | `design.md` §2.2、§2.5 |
| `Q-003` | 普通任务用显式 `-VerifyTask` 授予 `Verified`；关键任务人工验收；**关键任务判定标准与清单在 A3 批准时确定，Agent 不得自定** | `design.md` §6.3、`tasks.md` §4 关键任务表 |
| `Q-004` | 采用自包含轻量 minimal，明确支持与不支持范围 | `design.md` §4.5 |

### 10.2 已决（S-001..S-006，2026-12-13 第三轮审查采纳推荐值）

| 编号 | 主题 | 决定（采纳推荐值） | 影响位置 |
| --- | --- | --- | --- |
| `S-001` | A4 签署人 | 项目负责人（唯一） | `design.md` §3.3 |
| `S-002` | A5 签署人 | 项目负责人（ChatGPT 论证入 `notes`） | `design.md` §3.3 |
| `S-003` | 审批时间格式 | ISO 8601 含时区；无时区 → 结构错误 | `design.md` §2.1 |
| `S-004` | 模拟审批 | `simulated=true` + `notes` 必填；**不得满足任何真实门禁** | `design.md` §2.1 |
| `S-005` | `standard_commit` | 有真实 Commit SHA 则记录，否则记 `unknown`，**不得推测** | `design.md` §4.3 |
| `S-006` | 旧项目兼容 | `-AllowLegacy` **仅报告**兼容性问题，**不自动修改项目、不豁免安全门禁**（审批缺失仍失败） | `design.md` §9、`§2.2` |

> 全部备选方案与代价存档见 `clarification.md` 第二部分（保留不删）。

> **本文件当前状态：Draft（A1/A2/A3 均未签署）。** 已决事项在 A1 签署后才构成已批准需求；当前唯一未决即 A1/A2/A3 正式签署。

## 11. 需求变更记录

| 日期 | 变更 | 原因 | 影响 |
| --- | --- | --- | --- |
| 2026-12-12 | 初稿 | 独立审查 V1.0.0 | — |
| 2026-12-13 | r2：FR-STD-060 收紧措辞；063 拆出 064（CI 安全）；041 拆出 042 并新增 044；071/072/073 重新分工；AC-043/044/063/064 新增；4.9/4.10 标为交付约束组；新增 §13 FR 自查 | 第二轮审查要求（审查意见 4、5、6、7） | 需求数 35→37，AC 27→31；追踪矩阵同步更新 |
| 2026-12-13 | r3：FR-001 增 `hash_mode`/A5 `commit_sha`；FR-002 增规范化红线（仅 BOM+换行）与标记删除→INVALID；FR-011 增 A5 三项绑定；FR-042 增命令执行安全约束；S-001..006 改为已决；新增 EDGE-016/017、AC-006/012/045 | 第三轮审查决定（§二、§三） | AC 31→34，EDGE 15→17，VER 54→57 |
| 2026-12-13 | r4：FR-001 增 `gates_required` 与 simulated 默认拒绝；FR-002 增 fence 忽略、多 target 组合、target 路径安全；新增 EDGE-018/019、AC-023/033/053/054/065/073/090；A1 scope 标记；§10.1 旧定义清理 | 第四轮审查（r4 §一/§二/§五） | AC 34→41，EDGE 17→19 |

## 12. 审批（A1）

本变更的审批记录在 `approvals.json`，当前为空（未批准）。本文件不再手工维护签字表。

## 13. FR 自查记录（第二轮审查 §二.4 的答复）

自查范围：`FR-STD-001..090` 全部需求（35→37 条，含拆分后新增 064、044）。

| 检查项 | 结论 | 处置 |
| --- | --- | --- |
| 重复 | 未发现语义重复。`FR-STD-012` 与 `010/011` 相关但为反回归细则（归档/G5 互不引用），保留并标注"细则"。`060` 与 `061` 原有覆盖范围重叠 → `060` 收紧为"脚本存在性+兼容性+退出码"，覆盖清单仅存于 `061`。 | 已修 |
| 过度合并（一条多关注点） | 3 处：`063`（执行范围+权限安全）→ 拆出 `064`；`041`（G2 一致+Verified 授予）→ 拆为 `041`（G2）+ `042`（授予），原 `042/043` 顺延为 `043/044`；`071`（预检+JSON+ReportPath+ProjectId 四件事）→ 重新分配为 `071`（预检+版本一致）、`072`（输入与序列化安全）、`073`（幂等+档位差异+失败报告），原 `073` 版本混用并入 `071`。 | 已修 |
| 过度拆分 | 未发现碎裂需求；每条均对应可独立验收的工程能力。 |
| 不可验证 | 逐条比对 AC 覆盖：`FR-STD-030`（矩阵一致）→ 结构比对；`FR-STD-053`（历史不篡改）→ `git diff main..HEAD` 机械可查；其余均有脚本/测试断言。补充 `AC-STD-043/044/063/064` 覆盖新增/收窄的 FR。 | 已修 |
| 超出八项改进范围 | `FR-STD-080/081`（版本管理）与 `FR-STD-090`（Git 交付）不属八项改进，但为任务书 §10/§11 的明确要求 → 保留并单列为"交付约束组"（§4.9、§4.10），不计入八项改进统计。 | 已标注 |
| NFR/EDGE 可追溯 | 6 条 NFR、15 条 EDGE 均映射到设计章节/任务/VER，见 `verification.md` §5 扩展矩阵。 | 已补 |

自查后计数（r4）：FR 37、NFR 6、EDGE 19、AC 43、VER 70。

- FR：001–005、010–012、020–024、030–032、040–044、050–053、060–064、070–073、080–081、090（共 37）。
- AC：001–006、010–013、020–024、030–033、040–045、050–054、060–065、070–073、080–081、090（共 43；r4 增 013/023/024/033/053/054/065/073/090）。
- EDGE：001–019（共 19；r4 增 018/019）。
- VER：001–031、040–048、050–079（共 70；保留未用编号 032–039、049；详见 `verification.md` §2 编号政策）。
