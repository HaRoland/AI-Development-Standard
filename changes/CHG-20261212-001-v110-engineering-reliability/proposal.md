# 变更提案：V1.1.0 工程可靠性改进

> 变更 ID：`CHG-20261212-001-v110-engineering-reliability` ｜ 类型：`technical-route`（标准治理与工程可靠性）
> 状态：`Draft`（等待 A1/A2/A3） ｜ 提出：Piagent（依独立审查意见） ｜ 日期：2026-12-12
> 基线版本：V1.0.0 ｜ 基线提交：`e5b1f6f753917b6f305d4018fe6a1ab328255525`
> 目标版本：V1.1.0 ｜ 修订：r1(d2209db) → r2(c2d9c2d) → r3(本次)
> r3 修订（2026-12-13 第三轮审查）：哈希规范化收窄为仅 BOM+换行符、标记删除一律 INVALID、A5 绑定 Commit/清单/文件哈希、-VerifyTask 执行安全约束、S-001..006 全部采纳
> r4 修订（2026-12-13 第四轮审查）：哈希规范全仓统一（N1–N3、阶段 hash_mode、fence 忽略、多 target 算法、路径安全）；Delta 以 requirements 为唯一来源重建（37 FR/43 AC）；任务测试方法列命令化；ADR 草稿前置为 A2 对象；depends_on/gates_required 分离；simulated 默认拒绝；release-manifest Schema；VER 口径 70 个（编号政策见 verification §2.1）

---

## 1. 为什么修改（Why）

独立审查对 V1.0.0 提出 8 类问题，其中 3 类是**可被机械验证的硬伤**，2 类是**流程自相矛盾**，
其余为健壮性与证据质量问题。逐条证据（均为 V1.0.0 实际文件）：

| # | 审查意见 | 证据（V1.0.0 实际内容） | 后果 |
| --- | --- | --- | --- |
| 1 | 审批不可验证、不可绑定内容 | `changes/proposal-template.md` §9 只有"审批人/结论/日期"三列；无内容版本、无哈希；设计改动后审批仍显示"批准" | 审批是"声称"，不是"证据" |
| 2 | 验收与归档循环依赖 | `README.md` §4.6：A4 = "G3/G4/G5 全绿"；`changes/archive-guide.md` §1：归档要求 "A4 已签署"；而 G5 发布门禁在归档之后 | 变更永远无法同时满足 A4 与归档 |
| 3 | 生成项目引用悬空 | `scaffold/AGENTS.md` 固定引用 `agent-rules/`、`templates/`；`minimal` 档不生成 `agent-rules/`，且只生成 2 个门禁；`scaffold/pi-skill/SKILL.md` 引用 `templates/archive-guide.md` 在 minimal 下不存在 | 生成项目按文档无法执行 |
| 4 | 阶段门禁误伤只读工作 | `prompts/implementation.md` 前置检查只对"编码"生效，但 `scaffold/pi-skill/SKILL.md` 第二步把"A1–A3 未批准"作为**所有**动作的硬门禁 | 需求澄清、代码调查被错误阻塞 |
| 5 | 任务状态机矛盾 | `quality-gates/task-completion.md` 要求"任务从 `InProgress` 改为 `Done` 之前"过 G2；但 `tasks.md` §5 又要求 G2 时已记录完成结果；`Verified` 授予人未定义 | 状态流转不可执行，Verified 可被 Agent 自授 |
| 6 | 示例证据可信度不足 | 示例审批为手填表格，未与"示例"标注区分；CSV 覆盖、nx=3 未独立测试；宪法 §6 要求数据文件带版本字段，CSV 无版本字段 | 示例可能被误当作真实审批证明 |
| 7 | 缺少自动化门禁 | 只有 `validate-standard.ps1`，没有项目级/变更级/审批级校验，没有 CI | 规则无法在提交时强制执行 |
| 8 | 初始化健壮性 | `init-project.ps1` 手工拼接 JSON；`ReportPath` 冲突时改名而非拒绝；未检查 junction/symlink；档位变化无提示；缺测试 | 越界写入、元数据失真、静默漂移 |

**不做的后果**：本标准的核心主张是"证据优于声称"。若审批与门禁本身不可验证，标准退化为文档模板集合，
无法支撑"AI 参与研发但人类保留决策权"的治理目标。

## 2. 影响哪些现有能力

| 能力 | 影响类型 | 说明 |
| --- | --- | --- |
| `standard`（本标准自身规范，本次新建能力基线） | 增强 | 新增审批记录、阶段权限、任务状态机、校验脚本、CI |
| 文档模板（`specs/`、`changes/`、`constitution/`） | 破坏性变更 | `tasks.md` 拆分为"定义/状态"两部分；审批表改为 `approvals.json` |
| 工作流与门禁（`workflows/`、`quality-gates/`） | 行为变更 | A4/A5 语义拆分，G2 与状态机对齐 |
| 初始化脚手架（`scaffold/`、`scripts/init-project.ps1`） | 破坏性变更（项目结构） | 新增 `minimal` 自包含骨架、`prompt-manifest.json`、标准清单 |
| 示例工程（`examples/sample-project/`） | 行为变更（仅测试与文档） | 新增边界测试、审批标注、宪法条款对齐 |
| 现有 V1.0.0 生成项目 | 需要迁移 | 见 `MIGRATION-1.0.0-to-1.1.0.md`（本次新增） |

**受影响的使用方**：所有使用本标准的项目；Pi/Codex/Claude Code 提示词调用者；依赖 `validate-standard.ps1` 的 CI。

## 3. 变更内容

### 3.1 新增了什么（ADDED）

1. **结构化审批**：`changes/<ID>/approvals.json`（schema `approval-record/v1`），含变更 ID、阶段、批准人、时间、批准对象、内容版本标识、SHA-256、依赖阶段、是否模拟。
2. **审批检查脚本** `scripts/check-approval.ps1`：缺失 / 哈希不匹配 / 下游过期 / 记录结构非法。
3. **项目级与变更级校验** `scripts/validate-project.ps1`、`scripts/validate-change.ps1`。
4. **阶段权限矩阵** `agent-rules/stage-permissions.md`（只读调查 / 澄清 / 草稿 / 原型 / 正式实现 / 高影响变更）。
5. **任务状态机规范**：六状态 + 进入/退出条件 + 授予人 + 恢复与幂等规则。
6. **`minimal` 自包含骨架**：`scaffold/minimal/`（AGENTS、轻量门禁、核心模板），不再引用未生成目录。
7. **提示词能力清单** `scaffold/prompt-manifest.json`：每个 Prompt 依赖哪些文件、哪些档位可用，初始化时据此裁剪。
8. **标准清单与漂移检测**：`.ai-standard.json` 增加 `standard_commit`、`profile`、`file_hashes`；`validate-project.ps1` 报告漂移。
9. **GitHub Actions** `.github/workflows/validate-standard.yml`（Windows PowerShell 5.1 + 7 矩阵）。
10. **迁移文档** `MIGRATION-1.0.0-to-1.1.0.md`、`docs/IMPACT-1.1.0.md`（受影响文件清单）、审批信任边界说明。

### 3.2 修改了什么（MODIFIED）

| 对象 | 修改 |
| --- | --- |
| `README.md` §4.6 / §3 / §2 | A0–A5 定义；生命周期顺序；脚本清单；档位能力表 |
| `AGENTS.md` | 铁律与读取顺序按新流程重排；脚本入口；只读工作不受 G1 阻塞 |
| `constitution/constitution-template.md` | A4/A5 分离；阶段权限；任务状态引用；CSV 类数据版本策略 |
| `specs/task-template.md` | §2 任务定义（哈希范围）与 §3 任务状态分离；Verified 授予方式 |
| `specs/requirements-template.md` / `design-template.md` | 审批表改为 `approvals.json` 指引；加入 `approval-scope` 标记 |
| `specs/verification-template.md` | 增加自动化门禁表、A4/A5 证据、示例/真实标注 |
| `changes/proposal-template.md` | 审批段改为机器记录 + 渲染说明；A4/A5 |
| `changes/archive-guide.md` | 归档前置改为 A4（不再要求 G5） |
| `workflows/*`（6 篇） | 步骤与审批点对齐新生命周期 |
| `quality-gates/*`（6 篇） | A4/A5 归属、G2 与状态机一致、自动化证据要求 |
| `agent-rules/*`（6 篇） | 阶段权限、审批信任边界、Verified、原型隔离 |
| `prompts/*`（10 篇） | 前置检查按阶段区分；只读任务不被阻塞；A4/A5 |
| `scaffold/**` | 与新模板/门禁/审批一致；minimal 自包含 |
| `scripts/init-project.ps1` | 路径防护、JSON 序列化、ReportPath、档位变化、失败报告 |
| `scripts/validate-standard.ps1` | 新文件清单、跨文件一致性、调用三个新脚本 |
| `examples/sample-project/**` | 新流程与审批标注、边界测试、宪法条款、干净重跑证据 |

### 3.3 删除了什么（REMOVED）

| 对象 | 原因 | 替代 |
| --- | --- | --- |
| `proposal.md` §9 手工审批表作为**权威记录** | 无法绑定内容 | `approvals.json`（`proposal.md` §9 保留说明与脚本渲染输出） |
| `tasks.md` 单一表中的 `状态` 列 | 与哈希范围冲突 | 独立的 `§3 任务状态` 表 |
| "A4 = 交付/发布验收" 旧定义 | 循环依赖 | A4 变更验收、A5 版本发布 |
| minimal 档中对 `agent-rules/`、`workflows/`、`templates/archive-guide.md` 的引用 | 文件不存在 | minimal 自包含 AGENTS + 核心模板副本 |

> 不删除 V1.0.0 的任何 Git 历史或已归档证据；示例中旧的 A4 记录以追加 `REVISION-v1.1.0.md` 说明，不修改原文。

## 4. 接口与数据结构影响

| 对象 | 变更 | 兼容性 | 迁移 |
| --- | --- | --- | --- |
| `approvals.json`（新） | schema `approval-record/v1` | 新增 | V1.0.0 项目补建记录时一律标 `"simulated": true` 或重新审批 |
| `tasks.md` 结构 | 定义/状态分离 | **破坏性** | 按迁移文档拆分；旧文件可作为 v1 保留但 `validate-change` 报错提示升级 |
| `.ai-standard.json` | 新增 `standard_commit` / `file_hashes` / `prompt_profile` | 兼容（新增字段） | 旧项目由 `validate-project` 提示补全 |
| 新增脚本参数 | `check-approval.ps1`、`validate-project.ps1`、`validate-change.ps1` | 新增 | 无 |
| `init-project.ps1` | 新增 `-ForceReport`；`ReportPath` 冲突默认失败 | 行为变更 | 明确需要覆盖时显式传参 |
| 审批阶段 | A4 收窄、A5 新增 | 语义变更 | A4 签署内容改为"变更验收"，版本发布需 A5 |

## 5. 兼容性验证方案

| 兼容点 | 方法 | 用例 |
| --- | --- | --- |
| V1.0.0 仓库仍可被新校验器识别 | 对 `e5b1f6f` 快照运行 `validate-standard.ps1 -AllowLegacy`（只报告不失败） | `VER-STD-030` |
| 旧项目不被自动改写 | `validate-project.ps1` 只报告，不写文件 | `VER-STD-031` |
| 三档 × Pi 开关均可用 | 6 种组合真实初始化后运行 `validate-project.ps1` | `VER-STD-021` |
| 移动目录/离线 | 初始化后整体移动目录，断网运行校验与示例测试 | `VER-STD-023` |
| 脚本双版本 | PowerShell 5.1 与 7 分别跑全部脚本测试 | `VER-STD-062` |

## 6. 替代方案

| 方案 | 优点 | 代价 | 结论 |
| --- | --- | --- | --- |
| 仅文档补充，不加脚本 | 成本最低 | 仍然无法机械验证，审查问题 1/5/7 未解决 | 否决 |
| 引入 Pester / YAML 库 | 测试与解析更省事 | 违反零第三方依赖 | 否决 |
| 审批用 Git commit 签名代替 | 强身份 | 依赖 GPG/SSH 配置，与"不装工具"冲突；仍无法表达阶段依赖 | 否决（可由项目自行叠加） |
| 把任务状态放进独立文件 `status.json` | 与定义彻底分离 | 双份事实、人工编辑易错 | 否决（改为同文件分区） |

## 7. 影响评估

| 维度 | 评估 |
| --- | --- |
| 工作量 | 31 个任务，约 6–8 人日（含测试） |
| 风险 | 模板破坏性变更导致旧项目无法直接复用；用迁移文档 + 版本标记缓解 |
| 技术债 | 新增：审批只证明内容一致、不证明身份（明确声明，不掩饰）；CI 仅 Windows |
| ADR | 需要：`ADR-0001-approval-record-and-hash-scope`、`ADR-0002-lifecycle-a4-a5-split`、`ADR-0003-minimal-profile-self-contained` |
| 依赖变更 | 无（零第三方依赖） |
| 对 V1.0.0 用户 | 需要按迁移文档升级；旧归档不变 |

## 8. 交付物清单

| 文件 | 状态 |
| --- | --- |
| `requirements.md` | 本包已提交（待 A1） |
| `clarification.md` | 本包已提交 |
| `design.md` | 本包已提交（待 A2） |
| `tasks.md` | 本包已提交（待 A3） |
| `checklist.md` | 本包已提交（评审人填写） |
| `verification.md` | 本包已提交（计划；结果待实现后填写） |
| `specs/standard/spec.md`（Delta） | 本包已提交 |
| `review-response.md` | 本包已提交（审查意见 → 任务映射） |
| `approvals.json` | 本包已提交（空记录，待批准后由审批人写入） |
| `MIGRATION-1.0.0-to-1.1.0.md`、`docs/IMPACT-1.1.0.md` | 实现阶段产出 |

## 9. 审批记录（机器可读）

权威记录：`approvals.json`（本变更目录内）。本文件不再手工维护审批表。

当前状态（由 `check-approval.ps1` 输出，尚未实现脚本时为人工核对）：

| 阶段 | 状态 | 需要谁 |
| --- | --- | --- |
| A1 需求 | `Pending` | 项目负责人（ChatGPT 论证） |
| A2 设计 | `Pending` | 项目负责人 + ChatGPT |
| A3 任务 | `Pending` | 项目负责人 |

## 10. 变更后归档检查

- [ ] Delta 已合并进 `specs/baseline/standard/spec.md`
- [ ] `specs/index.md` 追踪矩阵已更新
- [ ] 三份 ADR 状态为 `Accepted`
- [ ] `VERSION` = 1.1.0，`CHANGELOG.md` 已记录
- [ ] 迁移文档与影响清单已产出
- [ ] 变更目录移入 `changes/archive/2026-12-12-v110-engineering-reliability/`
