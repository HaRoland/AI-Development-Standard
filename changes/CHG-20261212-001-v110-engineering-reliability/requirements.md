# 需求 Spec：V1.1.0 工程可靠性改进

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
| `FR-STD-001` | 每个变更 **MUST** 提供机器可读审批记录 `approvals.json`，每条记录包含：变更 ID、审批阶段（A0–A5）、批准人、批准时间（ISO 8601 含时区）、批准对象路径、内容版本标识、内容 SHA-256、依赖阶段、是否模拟（`simulated`）。记录结构 **MUST** 可被脚本按固定 schema 校验。 | P1 |
| `FR-STD-002` | 审批 **MUST** 绑定被批准内容；内容按约定的哈希范围变化后，该审批 **MUST** 判为失效（哈希不匹配）。审批失效 **MUST** 按依赖关系向下游传播：A1→A2→A3；A4 依赖 A1/A2/A3；A5 依赖 G5 与所含变更的 A4。 | P1 |
| `FR-STD-003` | `tasks.md` **MUST** 将"任务定义"与"执行状态/日志"分离；A3 的哈希范围 **MUST** 只覆盖任务定义，执行状态、执行日志、决策日志、阻塞记录的正常更新 **MUST NOT** 导致 A3 失效。 | P1 |
| `FR-STD-004` | 系统 **MUST** 提供确定性脚本 `scripts/check-approval.ps1`，检查：审批缺失、记录结构非法、哈希不匹配、下游审批过期；退出码区分通过/失败；输出可读表格与机器可读结果。 | P1 |
| `FR-STD-005` | 标准 **MUST** 明确写出审批信任边界：SHA-256 只证明"被批准内容与当前内容一致"，**不证明**批准人身份、不防伪造、不替代签名；Agent **MUST NOT** 自行写入人工审批或修改已批准内容；未建立外部强制机制（分支保护/签名/服务端校验）的部分 **MUST** 如实声明。 | P1 |

### 4.2 生命周期与验收归档（修订二）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-010` | 标准 **MUST** 统一采用以下顺序：A0 → A1 → A2 → A3 → G1 → 实现/G2 → G3 → G4 → **A4（变更验收）** → Delta 合并与归档 → 版本冻结/构建/测试/封装 → **G5** → **A5（版本发布审批）** → Release。任一文件 **MUST NOT** 保留与此次序冲突的旧定义。 | P1 |
| `FR-STD-011` | A4 **MUST** 只针对单个功能变更（验收其 G3/G4 证据与 Spec 一致性）；A5 **MUST** 只针对正式交付版本（验收其 G5 证据、版本内容与发布包）。一个正式版本 **MUST** 允许包含多个已完成 A4 并归档的变更。 | P1 |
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
| `FR-STD-041` | G2 门禁 **MUST** 与状态机一致：G2 是 `Done` 的前置，而不是要求"提前 Done"；`Verified` **MUST** 由预批准的自动化门禁（仅限非关键任务）或人工验收授予；**MUST NOT** 由 Agent 自行授予。 | P1 |
| `FR-STD-042` | 下游任务依赖 **MUST** 只在上游 `Verified` 后解除阻塞；`Done` 但未 `Verified` **MUST** 仍视为阻塞。 | P1 |
| `FR-STD-043` | 执行中断后 **MUST** 能从持久化状态（`tasks.md` §3 状态表 + §4 日志最后事件）恢复，且 **MUST** 能判断"下一步是什么"；重复执行已完成任务 **MUST NOT** 无条件重做（需显式 `-Redo` 或状态回退并记录）。 | P2 |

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
| `FR-STD-060` | 系统 **MUST** 提供 `validate-project.ps1`（项目结构/引用/模板/版本/审批/ID/追踪）、`validate-change.ps1`（变更一致性/依赖/状态转换/Delta 结构）、`check-approval.ps1`（审批）。三者 **MUST** 零第三方依赖、兼容 PowerShell 5.1 与 7+、退出码语义一致。 | P1 |
| `FR-STD-061` | 校验 **MUST** 至少覆盖：项目结构、引用路径、必需模板、规范版本一致性、审批记录与内容一致性、需求 ID 唯一性、需求↔任务↔验证引用完整性、任务依赖 DAG 与循环检测、合法状态转换、Delta Spec 基本结构、生成项目实际可用性。 | P1 |
| `FR-STD-062` | 校验 **MUST** 限定为机械可判定项；**MUST NOT** 用关键词搜索冒充"技术方案合理性审查"；语义审查仍由 G1/G4 人工门禁负责，且脚本输出 **MUST** 明确这一点。 | P1 |
| `FR-STD-063` | 仓库 **MUST** 提供 `.github/workflows/validate-standard.yml`，在 `push` 与 `pull_request` 上执行：标准仓库校验、初始化行为测试（三档 × Pi 开关）、生成项目校验、示例工程测试；矩阵 **MUST** 覆盖 Windows PowerShell 5.1 与 PowerShell 7；权限 **MUST** 最小化（`contents: read`），**MUST NOT** 使用密钥或上传敏感文件。 | P1 |

### 4.8 初始化脚本健壮性（修订八）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-070` | 初始化 **MUST** 校验目标路径合法性（非法字符、盘符根、仓库内部、非目录、已存在文件），并 **MUST** 防护符号链接/Junction 导致的越界写入：解析后的写入路径 **MUST** 始终位于目标根之下；检测到重解析点 **MUST** 拒绝或要求显式开关。 | P1 |
| `FR-STD-071` | 初始化 **MUST** 在写盘前预检标准仓库完整性（版本、必需模板、清单哈希）；JSON **MUST** 用序列化器生成；`ReportPath` 已存在时 **MUST** 默认失败（除非显式 `-ForceReport`）；自动与显式 `ProjectId` **MUST** 使用同一规则。 | P1 |
| `FR-STD-072` | 重复初始化 **MUST** 不覆盖人工内容；档位或 Pi 适配变化时 **MUST** 报告差异（新增/缺失/不适用），**MUST NOT** 静默删除文件；失败时 **MUST** 报告失败阶段、路径、原因与已完成项。 | P1 |
| `FR-STD-073` | 初始化 **MUST NOT** 混用不同版本的标准文件；若标准仓库版本与清单不一致 **MUST** 拒绝执行并说明。 | P2 |

### 4.9 版本与迁移（修订十）

| ID | 需求描述 | 优先级 |
| --- | --- | --- |
| `FR-STD-080` | V1.1.0 **MUST** 提供 `VERSION`=1.1.0、`CHANGELOG.md` 条目、`MIGRATION-1.0.0-to-1.1.0.md`、受影响文件清单、兼容性说明、`SOURCES.md` 更新记录。 | P1 |
| `FR-STD-081` | **MUST** 保留 V1.0.0 的全部 Git 历史与已归档文件；**MUST NOT** 删除或重写既有历史；**MUST NOT** 添加开源许可证。 | P1 |

### 4.10 交付方式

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

## 8. 验收标准（AC）

### 审批（FR-STD-001..005）

- `AC-STD-001`：GIVEN 一个含 A1/A2/A3 记录的变更，WHEN 运行 `check-approval.ps1`，THEN 退出码 0 并输出三个阶段"有效"。
- `AC-STD-002`：GIVEN 上述变更，WHEN 修改 `design.md` 的哈希范围内内容，THEN `check-approval.ps1` 报 A2 哈希不匹配、A3 下游过期，退出码非 0。
- `AC-STD-003`：GIVEN 同上，WHEN 只修改 `tasks.md` 的状态表与执行日志，THEN A3 仍有效，退出码 0。
- `AC-STD-004`：GIVEN `approvals.json` 删除 `stage` 字段，WHEN 运行检查，THEN 报结构错误。
- `AC-STD-005`：GIVEN 标准文档，WHEN 检索信任边界，THEN `README`、`agent-rules`、`integrations/piagent.md` 均明确"哈希不证明身份、Agent 不得自批"。

### 生命周期（FR-STD-010..012）

- `AC-STD-010`：GIVEN 全仓库文档，WHEN 运行 `validate-standard.ps1`，THEN 无"A4 需要 G5"或"G5 需要归档"的冲突描述（由清单/交叉引用检查覆盖）。
- `AC-STD-011`：GIVEN 两个已 A4 并归档的变更，WHEN 执行发布流程，THEN G5 与 A5 只针对版本，且不需要重新 A4。

### 档位与路径（FR-STD-020..024）

- `AC-STD-020`：GIVEN 6 种组合（3 档 × Pi 开关），WHEN 初始化并运行 `validate-project.ps1`，THEN 全部引用可解析、退出码 0。
- `AC-STD-021`：GIVEN `minimal` 项目，WHEN 打开 `AGENTS.md`，THEN 其中每个文件引用都存在（含轻量门禁与核心模板）。
- `AC-STD-022`：GIVEN 生成项目，WHEN 移动到新目录并断网，THEN `validate-project.ps1` 与示例测试通过。

### 阶段权限（FR-STD-030..032）

- `AC-STD-030`：GIVEN 未批准变更，WHEN Agent 执行只读调查/起草需求，THEN 允许且 Skill/Prompt 不要求 A1。
- `AC-STD-031`：GIVEN 未批准变更，WHEN Agent 尝试修改业务代码，THEN 被阻止并输出待批准清单。
- `AC-STD-032`：GIVEN 需求缺少异常行为定义，WHEN Agent 实现，THEN 必须停止并进入澄清。

### 任务状态（FR-STD-040..043）

- `AC-STD-040`：GIVEN 任务从 `Todo`，WHEN 直接标 `Verified`，THEN `validate-change.ps1` 报非法转换。
- `AC-STD-041`：GIVEN 任务 `Done` 但上游/自身未 `Verified`，WHEN 校验依赖，THEN 下游仍为阻塞。
- `AC-STD-042`：GIVEN 中断后重新进入，WHEN 读取状态表与日志，THEN 能确定下一步且不重复执行已完成任务。

### 示例（FR-STD-050..053）

- `AC-STD-050`：GIVEN 示例仓库，WHEN 查看审批记录，THEN 每条含 `"simulated": true` 与示例说明。
- `AC-STD-051`：GIVEN 干净检出，WHEN 运行全量测试，THEN 新增边界用例通过，数量与结果本次实测记录。
- `AC-STD-052`：GIVEN 示例宪法与 CSV 接口文档，WHEN 对照，THEN 版本策略表述一致。

### 自动化与 CI（FR-STD-060..063）

- `AC-STD-060`：GIVEN 标准仓库，WHEN 运行三个脚本，THEN 各自退出码符合定义，且无第三方依赖。
- `AC-STD-061`：GIVEN 人为构造 11 类缺陷（ID 重复、追踪断链、环依赖、非法状态、Delta 结构错误等），WHEN 校验，THEN 每类均被捕获（负向测试）。
- `AC-STD-062`：GIVEN 推送分支，WHEN GitHub Actions 运行，THEN 两个 PowerShell 版本均绿；日志中无敏感信息。

### 初始化（FR-STD-070..073）

- `AC-STD-070`：GIVEN 目标为已存在文件、盘符根、仓库内部、Junction，WHEN 初始化，THEN 拒绝且给出原因，未写入任何文件。
- `AC-STD-071`：GIVEN `ReportPath` 已存在，WHEN 初始化，THEN 失败；加 `-ForceReport` 才覆盖。
- `AC-STD-072`：GIVEN 已初始化项目，WHEN 用不同档位再次初始化，THEN 不删除文件并报告差异。

### 版本（FR-STD-080..081）

- `AC-STD-080`：GIVEN 分支完成，WHEN 检查，THEN `VERSION`=1.1.0、CHANGELOG 有对应条目、迁移/影响文档存在、SOURCES 有更新记录。
- `AC-STD-081`：GIVEN 仓库历史，WHEN `git log main..HEAD`，THEN main 未被改写；无 LICENSE 文件。

## 9. 依赖与假设

| 类型 | 内容 | 影响 | 若不成立 |
| --- | --- | --- | --- |
| 依赖 | Windows PowerShell 5.1 / 7+ 可执行 | 脚本测试基线 | 仅声明未验证，不宣称通过 |
| 依赖 | GitHub Actions windows runner 提供 python | 示例测试 | 在 workflow 中显式 setup-python |
| 假设 | 审批人由项目负责人手工填写 `approvals.json` | 信任边界 | 已在文档声明局限 |
| 假设 | 项目内测试命令可由人工在 G2 记录 | Verified 证据 | 关键任务强制人工验收 |

## 10. 未决问题

| 问题 ID | 问题 | 影响 | 状态 |
| --- | --- | --- | --- |
| `Q-001` | 审批记录用 JSON 还是 YAML | 解析复杂度/依赖 | 见 `clarification.md`（建议 JSON） |
| `Q-002` | 哈希范围用标记还是固定章节 | 模板破坏性 | 见 `clarification.md`（建议标记） |
| `Q-003` | `Verified` 自动化门禁由谁执行 | 状态可信度 | 见 `clarification.md`（建议显式 `-VerifyTask`） |
| `Q-004` | minimal 是否保留 workflows | 档位复杂度 | 见 `clarification.md`（建议不保留，提供轻量流程） |

> 上述 4 项在 `clarification.md` 给出建议与代价，等待 A1 决策后回写。**本文件不将其视为已定。**

## 11. 需求变更记录

| 日期 | 变更 | 原因 | 影响 |
| --- | --- | --- | --- |
| 2026-12-12 | 初稿 | 独立审查 V1.0.0 | — |

## 12. 审批（A1）

本变更的审批记录在 `approvals.json`，当前为空（未批准）。本文件不再手工维护签字表。
