# Delta Spec：standard（V1.1.0 工程可靠性，r4 全量重核）

> 路径：`changes/CHG-20261212-001-v110-engineering-reliability/specs/standard/spec.md`
> 变更：`CHG-20261212-001-v110-engineering-reliability` ｜ 基线：不存在（新能力 `standard`）
> **r4 重建：以 `requirements.md` 为唯一需求来源；37 个 FR 逐条成 Requirement；43 个 AC 各被引用恰好一次；无重复、无悬空、无语义错配。**

<!-- approval-scope:begin stage=A1 -->

## Purpose

描述"标准仓库作为可验证工程体系"自身的规范能力：审批可绑定、生命周期无冲突、生成项目可执行、任务状态可信、校验自动化、初始化健壮、版本可迁移、交付可核验。

## ADDED Requirements

### Requirement: 结构化审批记录（FR-STD-001）

系统 MUST 为每个变更提供机器可读审批记录 approvals.json（schema approval-record/v1），字段含变更 ID、阶段、批准人、带时区 ISO 8601 时间、对象路径、内容版本、内容 SHA-256、hash_mode（scope/file，取值见阶段规则）、depends_on、gates_required（与 depends_on 为不同数据结构）、simulated（true 在真实门禁默认拒绝）；A5 MUST 另含 commit_sha（40 位 hex），其余阶段为 null。

#### Scenario: 记录结构错误被拒（AC-STD-004）

- **GIVEN** approvals.json 中某记录删除 stage 字段
- **WHEN** 运行 check-approval.ps1
- **THEN** 报结构错误并退出非 0

### Requirement: 内容绑定与失效传播（FR-STD-002）

审批 MUST 绑定被批准内容，内容变化判 STALE 并沿 A1→A2→A3→A4 传播；规范化 MUST 仅限 UTF-8 BOM 与换行符，MUST NOT 删除行尾空白或裁剪末尾换行；scope 记录的标记被删除/清空/破坏 MUST 判 INVALID 且 MUST NOT 降级为整文件回退；scope 解析 MUST 忽略 fenced code block 内示例；多 target MUST 按含路径与无歧义边界的确定性算法组合；target 路径 MUST 通过越界与符号链接安全检查。

#### Scenario: 批准后修改设计使下游过期（AC-STD-002）

- **GIVEN** A1/A2/A3 已批准的变更
- **WHEN** 修改 design.md 哈希范围内容
- **THEN** A2 判 STALE（哈希不匹配），A3 因依赖过期，退出码非 0

#### Scenario: 标记删除判 INVALID（AC-STD-006）

- **GIVEN** 记录 hash_mode=scope
- **WHEN** 删除或破坏 approval-scope 标记
- **THEN** 判 INVALID，不回退为整文件哈希

### Requirement: 任务定义与状态分离（FR-STD-003）

tasks MUST 将任务定义与执行状态/日志分区；A3 哈希范围 MUST 只覆盖定义区；状态、日志、决策、阻塞记录的正常更新 MUST NOT 导致 A3 失效。

#### Scenario: 状态更新不使 A3 失效（AC-STD-003）

- **GIVEN** A3 已批准
- **WHEN** 只修改状态表与执行日志
- **THEN** A3 仍为 VALID，退出码 0

### Requirement: 确定性审批检查脚本（FR-STD-004）

系统 MUST 提供 check-approval.ps1，检查审批缺失、结构非法、哈希不匹配与下游过期，以退出码区分（0 有效 / 1 有失效或 SIMULATED / 2 缺失不可解析），并输出可读表格与机器可读结果；simulated 默认拒绝，仅 -AllowSimulated 演练可接受。

#### Scenario: 正常变更全部有效（AC-STD-001）

- **GIVEN** 变更含 A1/A2/A3 记录且内容未变
- **WHEN** 运行 check-approval.ps1
- **THEN** 退出码 0，三阶段输出有效

### Requirement: 审批信任边界声明（FR-STD-005）

标准 MUST 在 README、Agent 规则、工具适配文档与脚本输出中声明：SHA-256 只证明内容一致、不证明批准人身份；Agent MUST NOT 自行授予或修改审批；未建立外部强制机制 MUST 如实说明。

#### Scenario: 三处声明一致（AC-STD-005）

- **GIVEN** 标准仓库
- **WHEN** 检索信任边界声明
- **THEN** README、agent-rules、integrations/piagent.md 与脚本输出中均可找到同一声明

### Requirement: 生命周期唯一时序（FR-STD-010）

标准 MUST 统一采用 A0→A1→A2→A3→G1→实现/G2→G3→G4→A4（变更验收）→归档→版本冻结/构建/封装→G5→A5（版本发布）→Release；任一文件 MUST NOT 保留冲突旧定义。

#### Scenario: 无冲突残留（AC-STD-010）

- **GIVEN** V1.1.0 仓库
- **WHEN** 运行标准校验并检索旧表述
- **THEN** 不存在 A4 需要 G5 或 G5 需要未归档的描述

### Requirement: A4/A5 语义与多变更一版本（FR-STD-011）

A4 MUST 只针对单个功能变更；A5 MUST 只针对正式交付版本并绑定最终代码 Commit SHA、交付清单（版本+Commit+交付物路径与各自 SHA-256，原始字节）与交付文件哈希，三者一致方可通过；一个正式版本 MUST 允许包含多个已完成 A4 并归档的变更。

#### Scenario: 多变更一版本（AC-STD-011）

- **GIVEN** 两个已 A4 并归档的变更
- **WHEN** 执行发布流程
- **THEN** G5 与 A5 只针对版本，不重新 A4

#### Scenario: A5 三项绑定核对（AC-STD-012）

- **GIVEN** 一个 A5 记录与 release-manifest
- **WHEN** 运行检查
- **THEN** 记录 commit_sha、清单 Commit、交付文件重算哈希三者一致，git 可用时与 HEAD 相等；任一不符判 INVALID

### Requirement: 归档与 G5 互不引用（FR-STD-012）

变更归档前置条件 MUST NOT 引用 G5 或 A5；G5 MUST NOT 要求变更尚未归档。

#### Scenario: 归档前置无 G5/A5（AC-STD-013）

- **GIVEN** archive-guide 与 release-acceptance 门禁
- **WHEN** 检查前置条件
- **THEN** 归档前置不含 G5/A5，G5 不要求变更未归档

### Requirement: 路径映射表（FR-STD-020）

标准 MUST 提供标准文件到生成项目的路径映射，覆盖 quality-gates→quality/gates、specs 模板→templates、changes/archive-guide、profiles、workflows、prompts、agent-rules、.pi/prompts、.pi/skills/ai-sdd/SKILL.md 与 AGENTS/constitution 引用；初始化脚本与校验脚本 MUST 共同遵守。

#### Scenario: 映射与产物一致（AC-STD-024）

- **GIVEN** docs/PATH-MAP.md 与初始化产物
- **WHEN** 逐条比对
- **THEN** 每条映射与实际生成结果一致，无未登记映射

### Requirement: 三档自包含（FR-STD-021）

minimal/standard/full 三档与 WithPiAdapter 开关的组合 MUST 生成自包含项目：项目内每个 Markdown 引用 MUST 指向存在的文件，每个 Prompt/Skill MUST 只依赖该档位实际存在的文件。

#### Scenario: 六组合引用可解析（AC-STD-020）

- **GIVEN** 3 档 × Pi 开关共 6 种组合
- **WHEN** 初始化并运行项目校验
- **THEN** 全部引用可解析，退出码 0

### Requirement: minimal 轻量完整（FR-STD-022）

minimal MUST 具备完整可执行的轻量流程（自包含 AGENTS-lite、G1-lite/G2-lite、核心模板），MUST NOT 生成引用缺失目录的 Prompt 或规范；支持与不支持范围 MUST 明示。

#### Scenario: minimal 引用完整（AC-STD-021）

- **GIVEN** minimal 项目
- **WHEN** 检查 AGENTS-lite 中每个文件引用
- **THEN** 引用的文件均存在

### Requirement: 标准版本可追溯（FR-STD-023）

生成项目 MUST 记录标准版本、标准提交（有真实 SHA 记 sha，否则 unknown，MUST NOT 推测）与受管文件哈希；项目行为 MUST NOT 依赖标准仓库实时内容。

#### Scenario: 清单内容正确（AC-STD-023）

- **GIVEN** 生成项目
- **WHEN** 检查 .ai-standard.json
- **THEN** 含 standard_version、standard_commit（真实 sha 或 unknown）、file_hashes，且受管文件重算哈希一致

### Requirement: 移动与离线可用（FR-STD-024）

项目整体移动到另一路径或另一台计算机后，在无网络、无标准仓库条件下，项目内校验 MUST 能通过（或仅报告与标准仓库无关的问题）。

#### Scenario: 移动后断网通过（AC-STD-022）

- **GIVEN** 已生成项目被移动到新路径
- **WHEN** 断网运行项目校验与示例测试
- **THEN** 通过

### Requirement: 阶段权限矩阵（FR-STD-030）

标准 MUST 定义并在各规则文件一致引用阶段权限矩阵：只读调查/澄清/研究/起草 MUST NOT 要求 A1–A3；正式业务代码 MUST 要求 A1/A2/A3+G1；高影响变更 MUST 停止并申请。

#### Scenario: 只读不被阻（AC-STD-030）

- **GIVEN** 未批准变更
- **WHEN** 执行只读调查与需求起草
- **THEN** 允许，Skill/Prompt 不要求 A1

#### Scenario: 编码被阻（AC-STD-031）

- **GIVEN** 未批准变更
- **WHEN** 尝试修改业务代码
- **THEN** 被阻止并输出待批准清单

### Requirement: 原型授权与隔离（FR-STD-031）

原型/实验 MUST 有书面授权（范围、时限、隔离位置、禁止合入）、位于独立目录或分支、MUST NOT 被正式实现引用、MUST NOT 以原型名义绕过 A1/A2/A3。

#### Scenario: 原型隔离可检（AC-STD-033）

- **GIVEN** 已授权原型位于 prototype/<slug>/
- **WHEN** 正式模块引用原型或原型进入交付物，或授权文件缺范围/时限/隔离
- **THEN** 校验报错

### Requirement: 语义未决不默认实现（FR-STD-032）

涉及行为语义的未决问题（异常行为、默认值、边界语义、单位/精度）MUST 进入澄清流程并获得批准；Agent MUST NOT 自行选择默认实现。

#### Scenario: 未决即澄清（AC-STD-032）

- **GIVEN** 需求未定义异常行为
- **WHEN** 进入实现
- **THEN** 停止并进入澄清流程

### Requirement: 六状态与合法转换（FR-STD-040）

标准 MUST 定义 Todo/InProgress/Blocked/Done/Verified/Cancelled 的进入条件、退出条件、执行角色与异常处理，以及合法转换集合；状态表 MUST 可被脚本校验。

#### Scenario: 非法转换被拒（AC-STD-040）

- **GIVEN** 任务状态 Todo
- **WHEN** 直接标 Verified
- **THEN** validate-change.ps1 报非法状态转换

### Requirement: G2 与状态机一致（FR-STD-041）

G2 MUST 是任务进入 Done 的前置条件与证据，MUST NOT 要求未实现即标记 Done；状态表 MUST 可按合法转换集校验。

#### Scenario: 无提前 Done 矛盾（AC-STD-043）

- **GIVEN** 修订后的 G2 门禁与状态机
- **WHEN** 对照检查
- **THEN** G2 定义为 Done 前置条件，无提前 Done 矛盾

### Requirement: Verified 授予与命令执行安全（FR-STD-042）

Verified MUST 由预先批准的自动化门禁（-VerifyTask，仅非关键任务）或人工验收授予，MUST NOT 由 Agent 自授；关键任务判定标准与清单 MUST 在 A3 批准时确定；-VerifyTask 命令执行 MUST 受约束：与定义区测试方法规范化后完全相等才执行（禁止拼接/追加/替换）、MUST 直接进程启动且禁止 shell 二次解析、MUST 有超时与输出上限、工作目录 MUST 限定项目根内。

#### Scenario: 授予与拒绝路径（AC-STD-044）

- **GIVEN** 非关键任务 / 关键任务 / 任何任务
- **WHEN** 分别执行 -VerifyTask、对关键任务执行、直接写 Verified
- **THEN** 非关键授予并留证据；关键拒绝要求人工；直接写判失败

#### Scenario: 执行约束生效（AC-STD-045）

- **GIVEN** -TestCommand 与定义区不一致 / 命令超时 / 超大输出
- **WHEN** 执行
- **THEN** 不一致拒绝（退出码 2）；超时杀进程（退出码 3 含 timeout）；输出截断标 truncated 且证据仍含全量哈希

### Requirement: 下游只看 Verified（FR-STD-043）

下游任务依赖 MUST 只在上游 Verified 后解除阻塞；Done 但未 Verified MUST 仍视为阻塞。

#### Scenario: Done 未 Verified 仍阻塞（AC-STD-041）

- **GIVEN** 上游任务 Done 但未 Verified
- **WHEN** 校验下游任务
- **THEN** 下游仍为阻塞

### Requirement: 中断恢复与幂等（FR-STD-044）

执行中断后 MUST 能从持久化状态（状态表+日志最后事件）恢复并确定下一步；重复执行已完成任务 MUST NOT 无条件重做（需显式 -RedoTask 或显式状态回退并记录）。

#### Scenario: 恢复且不重做（AC-STD-042）

- **GIVEN** 执行中断后重新进入
- **WHEN** 读取状态表与日志
- **THEN** 能确定下一步，已完成任务被跳过并报告

### Requirement: 示例遵守与模拟标注（FR-STD-050）

示例工程 MUST 遵守修订后流程与模板；演示性审批 MUST 标注 simulated=true 并写 notes，MUST NOT 作为真实审批证明；A4/A5 语义 MUST 对齐。

#### Scenario: 模拟审批可见（AC-STD-050）

- **GIVEN** 示例仓库
- **WHEN** 查看审批记录
- **THEN** 每条含 simulated=true 与示例说明

### Requirement: 示例边界与版本策略一致（FR-STD-051）

示例 MUST 补齐 CSV 覆盖已存在文件与最小网格 nx=3 的边界测试；CSV 格式版本策略 MUST 与项目宪法数据版本条款一致。

#### Scenario: 干净检出边界用例通过（AC-STD-051）

- **GIVEN** 干净检出
- **WHEN** 运行全量测试
- **THEN** 含新增边界用例在内全部通过，数量与结果为本次实测

#### Scenario: CSV 与宪法一致（AC-STD-052）

- **GIVEN** 示例宪法与 CSV 接口文档
- **WHEN** 对照
- **THEN** 版本策略表述一致

### Requirement: 本次运行证据（FR-STD-052）

示例的运行证据 MUST 来自干净检出后的实际执行（运行/测试/算例/性能），MUST NOT 直接复用旧版本测量值；性能记录 MUST 含本次实际命令与输出。

#### Scenario: 性能为本次实测（AC-STD-054）

- **GIVEN** 干净检出
- **WHEN** 运行性能测量
- **THEN** 记录包含本次实际命令与输出（时间戳晚于本次检出），不引用旧数值

### Requirement: 历史记录不篡改（FR-STD-053）

历史验证记录 MUST NOT 被篡改；改进 MUST 以追加修订记录方式说明并保留原始执行结果。

#### Scenario: 历史文件未被改（AC-STD-053）

- **GIVEN** 已归档历史验证文件
- **WHEN** git diff main..HEAD
- **THEN** 历史 verification.md 等原始记录未被修改，仅追加修订记录

### Requirement: 三脚本与统一契约（FR-STD-060）

系统 MUST 提供 validate-project.ps1、validate-change.ps1、check-approval.ps1；三者 MUST 零第三方依赖、兼容 PowerShell 5.1 与 7+、退出码语义一致（0/1/2，-VerifyTask 测试未通过为 3）。

#### Scenario: 脚本契约一致（AC-STD-060）

- **GIVEN** 标准仓库
- **WHEN** 运行三个脚本
- **THEN** 退出码符合定义，且无第三方依赖

### Requirement: 11 类确定性覆盖（FR-STD-061）

校验 MUST 至少覆盖：项目结构、引用路径、必需模板、规范版本一致性、审批记录与内容一致性、需求 ID 唯一性、需求↔任务↔验证引用完整性、任务依赖 DAG 与循环检测、合法状态转换、Delta Spec 基本结构、生成项目实际可用性。

#### Scenario: 11 类缺陷均可检（AC-STD-061）

- **GIVEN** 人为构造 11 类缺陷（ID 重复、追踪断链、环依赖、非法状态、Delta 结构错误等）
- **WHEN** 运行校验
- **THEN** 每类均被捕获

### Requirement: 不做语义审查（FR-STD-062）

校验 MUST 限定为机械可判定项，MUST NOT 用关键词搜索冒充技术方案合理性审查；语义审查由 G1/G4 人工门禁负责，脚本输出 MUST 明确这一点。

#### Scenario: 声明行存在（AC-STD-065）

- **GIVEN** 三个校验脚本的输出
- **WHEN** 检查输出
- **THEN** 含语义审查由 G1/G4 人工门禁负责声明行，且无关键词式方案合理性结论

### Requirement: CI 触发与双环境（FR-STD-063）

仓库 MUST 提供 .github/workflows/validate-standard.yml，在 push 与 pull_request 上执行标准仓库校验、初始化行为测试（三档 × Pi 开关）、生成项目校验与示例工程测试；MUST 在 Windows PowerShell 5.1 与 PowerShell 7 两个环境各跑一遍。

#### Scenario: 双环境均绿（AC-STD-062）

- **GIVEN** 推送分支或 PR
- **WHEN** GitHub Actions 运行
- **THEN** 两个 PowerShell 执行环境均通过，日志无敏感信息

#### Scenario: 触发与步骤齐全（AC-STD-063）

- **GIVEN** workflow 文件
- **WHEN** 检查触发与步骤
- **THEN** 含 push/pull_request 触发与四类测试步骤

### Requirement: CI 最小权限（FR-STD-064）

CI MUST 采用最小权限（仅 contents: read），MUST NOT 声明或使用 secrets/凭据，MUST NOT 上传构建产物或本地文件为 artifact，MUST NOT 修改仓库设置/分支保护或具备推送代码能力。

#### Scenario: 权限与凭据合规（AC-STD-064）

- **GIVEN** workflow 文件
- **WHEN** 检查权限与凭据
- **THEN** 仅 contents: read、无 secrets、无 artifact 上传、无推送能力

### Requirement: 初始化路径安全（FR-STD-070）

初始化 MUST 校验目标路径合法性（非法字符、盘符根、仓库内部、非目录、已存在文件），并 MUST 防护符号链接/Junction 越界写入：解析后的写入路径 MUST 始终位于目标根之下，检测到重解析点 MUST 拒绝或要求显式开关。

#### Scenario: 危险路径被拒（AC-STD-070）

- **GIVEN** 目标为已存在文件、盘符根、仓库内部或外部 Junction
- **WHEN** 执行初始化
- **THEN** 拒绝并说明原因，且未写入任何文件

### Requirement: 标准预检与版本一致（FR-STD-071）

初始化 MUST 在写盘前预检标准仓库完整性（VERSION 格式、必需模板清单、standard-manifest.json 文件哈希）；标准仓库版本与目标项目已记录 standard_version 不一致时 MUST 拒绝执行并说明迁移路径（除非显式 -AllowVersionMismatch）。

#### Scenario: 预检失败不写盘（AC-STD-073）

- **GIVEN** 标准仓库模板缺失或版本与清单不一致
- **WHEN** 执行初始化
- **THEN** 预检失败、退出非 0，未写入任何文件

### Requirement: 初始化输入安全（FR-STD-072）

初始化输入 MUST 安全处理：JSON MUST 由序列化器生成（禁止手拼字符串）；ReportPath 已存在时 MUST 默认失败（除非显式 -ForceReport）；自动推导与显式传入的 ProjectId MUST 使用同一规范化规则且不一致时报错。

#### Scenario: ReportPath 保护（AC-STD-071）

- **GIVEN** 报告路径已存在
- **WHEN** 执行初始化
- **THEN** 失败；显式 -ForceReport 才覆盖

### Requirement: 重复初始化与失败报告（FR-STD-073）

重复初始化 MUST 不覆盖人工内容；档位或 Pi 适配变化 MUST 报告差异（新增/缺失/不适用）且 MUST NOT 静默删除文件；初始化失败 MUST 报告失败阶段、路径、原因与已完成项。

#### Scenario: 换档位不删文件（AC-STD-072）

- **GIVEN** 已初始化项目
- **WHEN** 用不同档位再次初始化
- **THEN** 不删除已有文件并报告差异

### Requirement: 版本与迁移交付（FR-STD-080）

V1.1.0 MUST 提供 VERSION=1.1.0、CHANGELOG 条目、迁移说明、受影响文件清单、兼容性说明与 SOURCES 更新记录。

#### Scenario: 五要素齐备（AC-STD-080）

- **GIVEN** 分支完成
- **WHEN** 检查交付物
- **THEN** VERSION/CHANGELOG/迁移/影响/SOURCES 齐全

### Requirement: 历史保留与无许可证（FR-STD-081）

MUST 保留 V1.0.0 全部 Git 历史与已归档文件；MUST NOT 删除或重写既有历史；MUST NOT 添加开源许可证。

#### Scenario: 历史与许可证合规（AC-STD-081）

- **GIVEN** 仓库历史
- **WHEN** git log main..HEAD
- **THEN** main 未被改写，无 LICENSE 文件

### Requirement: 交付方式（FR-STD-090）

全部修订 MUST 在分支 feature/v1.1.0-engineering-reliability 完成并创建指向 main 的 PR；MUST NOT 强制推送、重写 main、自行合并 PR 或宣布正式验收。

#### Scenario: PR 状态正确（AC-STD-090）

- **GIVEN** 分支已推送
- **WHEN** 检查 PR
- **THEN** PR 指向 main、open、未合并；main SHA 与基线 e5b1f6f 一致；r1–r4 历史完整

## 变更影响摘要

| 类型 | 数量 | 说明 |
| --- | --- | --- |
| ADDED | 37 | FR-STD-001..005、010–012、020–024、030–032、040–044、050–053、060–064、070–073、080–081、090 |
| MODIFIED | 0 | — |
| REMOVED | 0 | — |

## FR ↔ AC 映射表（每个 AC 恰好引用一次；无悬空 AC、无重复引用）

| FR | AC |
| --- | --- |
| FR-STD-001 | AC-STD-004 |
| FR-STD-002 | AC-STD-002、AC-STD-006 |
| FR-STD-003 | AC-STD-003 |
| FR-STD-004 | AC-STD-001 |
| FR-STD-005 | AC-STD-005 |
| FR-STD-010 | AC-STD-010 |
| FR-STD-011 | AC-STD-011、AC-STD-012 |
| FR-STD-012 | AC-STD-013 |
| FR-STD-020 | AC-STD-024 |
| FR-STD-021 | AC-STD-020 |
| FR-STD-022 | AC-STD-021 |
| FR-STD-023 | AC-STD-023 |
| FR-STD-024 | AC-STD-022 |
| FR-STD-030 | AC-STD-030、AC-STD-031 |
| FR-STD-031 | AC-STD-033 |
| FR-STD-032 | AC-STD-032 |
| FR-STD-040 | AC-STD-040 |
| FR-STD-041 | AC-STD-043 |
| FR-STD-042 | AC-STD-044、AC-STD-045 |
| FR-STD-043 | AC-STD-041 |
| FR-STD-044 | AC-STD-042 |
| FR-STD-050 | AC-STD-050 |
| FR-STD-051 | AC-STD-051、AC-STD-052 |
| FR-STD-052 | AC-STD-054 |
| FR-STD-053 | AC-STD-053 |
| FR-STD-060 | AC-STD-060 |
| FR-STD-061 | AC-STD-061 |
| FR-STD-062 | AC-STD-065 |
| FR-STD-063 | AC-STD-062、AC-STD-063 |
| FR-STD-064 | AC-STD-064 |
| FR-STD-070 | AC-STD-070 |
| FR-STD-071 | AC-STD-073 |
| FR-STD-072 | AC-STD-071 |
| FR-STD-073 | AC-STD-072 |
| FR-STD-080 | AC-STD-080 |
| FR-STD-081 | AC-STD-081 |
| FR-STD-090 | AC-STD-090 |

> 核对：FR 37 条、AC 43 个，与 requirements.md 的 AC 全集（43 个）差集为空。

## 与既有能力的交叉影响

| 其他能力 | 影响 | 同步变更 |
| --- | --- | --- |
| 无既有基线（首次为标准仓库建能力基线） | — | 归档时创建 `specs/baseline/standard/spec.md`，V1.0.0 既有规范条目并入 |

## 归档前检查

- [x] 每条 Requirement 含 FR ID 与至少一个 Scenario（AC）
- [x] AC 与 `requirements.md` 全集一致；AC-004=结构错误、AC-005=信任边界，各仅出现一次
- [x] FR-STD-044、FR-STD-064 已含
- [x] FR-001/002/011/042 含 r3/r4 约束（gates_required、simulated 默认拒绝、规范化红线、A5 三项绑定与原始字节哈希、命令执行安全）
- [x] A1 scope 标记已加（与 requirements.md 的 A1 标记同属 A1 对象）
- [ ] A1/A2 已批准（待批）

<!-- approval-scope:end stage=A1 -->
