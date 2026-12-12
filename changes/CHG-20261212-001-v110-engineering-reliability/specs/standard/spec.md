# Delta Spec：standard（V1.1.0 工程可靠性）

> 路径：`changes/CHG-20261212-001-v110-engineering-reliability/specs/standard/spec.md`
> 变更：`CHG-20261212-001-v110-engineering-reliability` ｜ 基线：不存在（新能力：标准仓库自身的规范能力）

## Purpose

描述"标准仓库作为可验证工程体系"自身的规范能力：审批可绑定、生命周期无冲突、
生成项目可执行、任务状态可信、校验自动化、初始化健壮、版本可迁移。
（V1.0.0 的既有规范能力在归档后合并为该能力基线的初始内容。）

---

## ADDED Requirements

### Requirement: 结构化审批记录（FR-STD-001）

标准 **MUST** 为每个变更提供机器可读审批记录，包含变更 ID、审批阶段、批准人、批准时间、
批准对象、内容版本标识、内容 SHA-256、依赖阶段与模拟标记；记录结构 **MUST** 可被脚本按固定 schema 校验。

#### Scenario: 正常审批记录（AC-STD-001）

- **GIVEN** 一个含 A1/A2/A3 记录的变更
- **WHEN** 运行审批检查脚本
- **THEN** 退出码为 0，且三个阶段均判定为有效

### Requirement: 审批内容绑定与失效传播（FR-STD-002）

审批 **MUST** 绑定被批准内容；内容在哈希范围内变化后该审批 **MUST** 判为失效，
且失效 **MUST** 沿依赖关系传播至下游阶段（A1→A2→A3→A4；A5 依赖 G5 与所含变更 A4）。

#### Scenario: 批准后修改设计（AC-STD-002）

- **GIVEN** 已批准 A2 的变更
- **WHEN** 修改设计的哈希范围内容
- **THEN** 检查报告 A2 哈希不匹配、A3 下游过期，退出码非 0

#### Scenario: 正常状态更新不使审批失效（AC-STD-003）

- **GIVEN** 已批准 A3 的变更
- **WHEN** 只修改任务状态表与执行日志
- **THEN** A3 仍判定为有效，退出码为 0

### Requirement: 任务定义与状态分离（FR-STD-003）

任务文件 **MUST** 将任务定义与执行状态/日志分区；A3 哈希范围 **MUST** 只覆盖定义区。

#### Scenario: 多区域哈希稳定（AC-STD-004）

- **GIVEN** 同一阶段存在多对范围标记
- **WHEN** 按出现顺序拼接后计算哈希
- **THEN** 同一内容重复计算结果一致

### Requirement: 确定性审批检查脚本（FR-STD-004）

标准 **MUST** 提供 `check-approval.ps1`，检查审批缺失、结构非法、哈希不匹配与下游过期，
并以退出码区分通过与失败。

#### Scenario: 审批缺失（AC-STD-005）

- **GIVEN** 变更缺少 `approvals.json` 或缺少某阶段记录
- **WHEN** 运行检查
- **THEN** 退出码非 0 并指出缺失阶段

### Requirement: 审批信任边界声明（FR-STD-005）

标准 **MUST** 在 README、Agent 规则、工具适配文档与脚本输出中声明：
SHA-256 只证明内容一致、不证明批准人身份；Agent **MUST NOT** 自行授予或修改审批；
未建立外部强制机制的部分 **MUST** 如实说明。

#### Scenario: 三处声明一致（AC-STD-005）

- **GIVEN** 标准仓库
- **WHEN** 检索信任边界声明
- **THEN** README、Agent 规则、集成文档中均可找到同一声明

### Requirement: 生命周期唯一时序（FR-STD-010..012）

标准 **MUST** 统一采用 A0→A1→A2→A3→G1→实现/G2→G3→G4→A4（变更验收）→归档→
版本冻结/构建/封装→G5→A5（版本发布）→Release；归档前置 **MUST NOT** 引用 G5/A5；
G5 **MUST NOT** 要求变更未归档。

#### Scenario: 无冲突残留（AC-STD-010）

- **GIVEN** V1.1.0 仓库
- **WHEN** 运行标准校验
- **THEN** 不再存在"A4 需要 G5"或"G5 需要未归档"的描述

#### Scenario: 多变更一个版本（AC-STD-011）

- **GIVEN** 两个已通过 A4 并归档的变更
- **WHEN** 执行发布流程
- **THEN** G5 与 A5 只针对版本，不重新 A4

### Requirement: 路径映射与档位自包含（FR-STD-020..024）

标准 **MUST** 提供标准文件到生成项目的路径映射；三种档位与 Pi 开关的组合 **MUST** 生成
自包含项目（引用全部可解析）；minimal **MUST** 具备完整轻量流程且不生成指向缺失文件的 Prompt；
生成项目 **MUST** 记录标准版本/提交/受管文件哈希并在移动与离线后仍可校验。

#### Scenario: 六组合可用（AC-STD-020）

- **GIVEN** 三档 × Pi 开关共 6 种组合
- **WHEN** 初始化并运行项目校验
- **THEN** 全部引用可解析且退出码为 0

#### Scenario: minimal 引用完整（AC-STD-021）

- **GIVEN** minimal 项目
- **WHEN** 检查 `AGENTS.md` 中的每个文件引用
- **THEN** 引用的文件均存在

#### Scenario: 移动后离线可用（AC-STD-022）

- **GIVEN** 已生成项目被移动到新路径
- **WHEN** 断网运行项目校验与示例测试
- **THEN** 通过

### Requirement: 阶段权限矩阵（FR-STD-030..032）

标准 **MUST** 定义并在各规则文件一致引用阶段权限矩阵：只读调查/澄清/研究/起草 **MUST NOT**
要求 A1–A3；正式业务代码 **MUST** 要求 A1/A2/A3+G1；原型 **MUST** 授权与隔离；
行为语义未决 **MUST** 进入澄清，Agent **MUST NOT** 自行默认实现。

#### Scenario: 只读不受阻（AC-STD-030）

- **GIVEN** 未批准的变更
- **WHEN** Agent 执行只读调查与需求起草
- **THEN** 允许，且技能与提示词不强制要求 A1

#### Scenario: 编码被阻（AC-STD-031）

- **GIVEN** 未批准的变更
- **WHEN** Agent 尝试修改业务代码
- **THEN** 被阻止并输出待批准清单

#### Scenario: 语义未决不默认（AC-STD-032）

- **GIVEN** 需求未定义异常行为
- **WHEN** Agent 进入实现
- **THEN** 停止并进入澄清流程

### Requirement: 任务状态机（FR-STD-040..043）

标准 **MUST** 定义六状态的进入/退出条件、执行角色、异常处理与合法转换集合；
G2 **MUST** 与状态机一致；`Verified` **MUST** 由预批准自动化门禁（非关键）或人工授予，
Agent **MUST NOT** 自授；下游依赖 **MUST** 只在 `Verified` 后解除；中断 **MUST** 可恢复，
重复执行 **MUST NOT** 无条件重做。

#### Scenario: 非法转换被拒（AC-STD-040）

- **GIVEN** 任务状态从 Todo 直接变为 Verified
- **WHEN** 运行变更校验
- **THEN** 报告非法状态转换

#### Scenario: Done 未 Verified 仍阻塞（AC-STD-041）

- **GIVEN** 上游任务 Done 但未 Verified
- **WHEN** 校验下游任务
- **THEN** 下游仍判定为阻塞

#### Scenario: 恢复与幂等（AC-STD-042）

- **GIVEN** 执行中断后重新进入
- **WHEN** 读取状态表与日志
- **THEN** 能确定下一步，已完成任务被跳过并报告

### Requirement: 示例工程证据规范（FR-STD-050..053）

示例 **MUST** 遵守修订后流程，演示性审批 **MUST** 标注为模拟；
边界用例 **MUST** 补齐；本次运行证据 **MUST** 来自干净检出实测；
历史验证记录 **MUST NOT** 被篡改，改进以追加修订记录说明。

#### Scenario: 模拟审批可见（AC-STD-050）

- **GIVEN** 示例仓库
- **WHEN** 查看审批记录
- **THEN** 每条含模拟标记与说明

#### Scenario: 干净重跑（AC-STD-051）

- **GIVEN** 干净检出
- **WHEN** 运行全量测试与参考算例
- **THEN** 通过且结果记录为本次执行

### Requirement: 自动化校验与 CI（FR-STD-060..063）

标准 **MUST** 提供三个零依赖校验脚本，覆盖结构/引用/模板/版本/审批/ID/追踪/DAG/状态/Delta/
生成项目可用性共 11 类；**MUST NOT** 用关键词搜索冒充语义审查；
**MUST** 提供 GitHub Actions，在 push/PR 上以 PS 5.1 与 7+ 矩阵执行标准校验、初始化行为测试、
生成项目校验与示例测试，权限最小化且不使用密钥。

#### Scenario: 11 类缺陷可检出（AC-STD-061）

- **GIVEN** 人为构造的 11 类缺陷
- **WHEN** 运行校验
- **THEN** 每类均被捕获

#### Scenario: CI 双版本（AC-STD-062）

- **GIVEN** 分支推送或 PR
- **WHEN** GitHub Actions 运行
- **THEN** 两个 PowerShell 版本均通过

### Requirement: 初始化健壮性（FR-STD-070..073）

初始化 **MUST** 校验目标路径与重解析点、预检标准仓库完整性、用序列化器生成 JSON、
对 ReportPath 冲突默认失败、统一 ProjectId 规则、重复初始化不覆盖并报告档位差异、
失败时报告阶段与已完成项、不混用不同版本标准文件。

#### Scenario: 危险路径被拒（AC-STD-070）

- **GIVEN** 目标为已存在文件、盘符根、仓库内部或外部 Junction
- **WHEN** 执行初始化
- **THEN** 拒绝并说明原因，且未写入任何文件

#### Scenario: ReportPath 保护（AC-STD-071）

- **GIVEN** 报告路径已存在
- **WHEN** 执行初始化
- **THEN** 失败；显式覆盖参数才继续

#### Scenario: 换档位不删文件（AC-STD-072）

- **GIVEN** 已初始化项目
- **WHEN** 用不同档位再次初始化
- **THEN** 不删除已有文件并报告差异

### Requirement: 版本与迁移交付（FR-STD-080..090）

V1.1.0 **MUST** 提供 VERSION、CHANGELOG、迁移说明、影响清单、兼容性说明与来源更新；
**MUST** 保留 V1.0.0 全部历史；**MUST NOT** 添加许可证；
全部修订 **MUST** 在独立分支完成并创建 PR，**MUST NOT** 强制推送、重写 main、自行合并或宣布验收。

#### Scenario: 五要素齐备（AC-STD-080）

- **GIVEN** 分支完成
- **WHEN** 检查交付物
- **THEN** VERSION=1.1.0 且迁移/影响/兼容/来源记录齐全

#### Scenario: 历史保留（AC-STD-081）

- **GIVEN** 仓库历史
- **WHEN** 对比 main
- **THEN** main 未被改写，无新增许可证文件

---

## 变更影响摘要

| 类型 | 数量 | 需求 ID |
| --- | --- | --- |
| ADDED | 12 | FR-STD-001..005、010..012、020..024、030..032、040..043、050..053、060..063、070..073、080..090 |
| MODIFIED | 0 | — |
| REMOVED | 0 | — |

## 与既有能力的交叉影响

| 其他能力 | 影响 | 同步变更 |
| --- | --- | --- |
| 无既有基线（首次为标准仓库建能力基线） | — | 归档时创建 `specs/baseline/standard/spec.md`，V1.0.0 的既有规范条目并入 |

## 归档前检查

- [x] 每条 Requirement 有 ID 与 Scenario
- [x] 与 `requirements.md` FR 一致
- [x] 无重复 ID
- [ ] A1/A2 已批准（待批）
