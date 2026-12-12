# 任务清单：V1.1.0 工程可靠性改进

> 变更：`CHG-20261212-001-v110-engineering-reliability` ｜ 状态：`Draft`（A3 待批）
> 本文件采用修订后的"定义 / 状态分离"结构：**§2 与 §4 属于任务定义（A3 哈希范围）**，
> **§3、§5、§6、§7 属于执行状态（A3 哈希范围之外，正常更新不使 A3 失效）**。
>
> 审批范围标记：

<!-- approval-scope:begin stage=A3 -->
## 2. 任务定义总表

| Task ID | 需求 | 设计章节 | 目标 | 依赖 | 修改范围 | 交付物 | 验收条件 | 测试方法 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `T001` | FR-STD-001..005 | §2 | 定义 `approvals.json` schema 与示例文件 | — | `changes/**` 模板、`scaffold/` | schema 文档 + `approvals.example.json` | 结构校验器可解析示例 | `VER-STD-001` |
| `T002` | FR-STD-002..003 | §2.2 | 实现哈希范围标记与失效传播 | T001 | `scripts/lib/standard-lib.ps1` | `Get-ApprovalScope`、`Get-ContentSha256` | 三类场景（有效/不匹配/状态更新）判定正确 | `VER-STD-002..004` |
| `T003` | FR-STD-004..005 | §2.4 | 实现 `check-approval.ps1` | T002 | `scripts/check-approval.ps1` | 脚本 + 退出码语义 + 信任边界输出 | 正负测试全通过 | `VER-STD-005..008` |
| `T004` | FR-STD-010..012 | §3 | 统一生命周期 A0–A5/G0–G5 | T001 | `README.md`、`AGENTS.md`、`workflows/*`、`quality-gates/*`、`changes/*`、`prompts/*` | 无冲突文档 | 校验清单无旧流程残留 | `VER-STD-009..010` |
| `T005` | FR-STD-020..024 | §4 | 路径映射表与 Prompt 能力清单 | T004 | `docs/PATH-MAP.md`、`scaffold/prompt-manifest.json` | 映射 + manifest | 6 组合引用全部可解析 | `VER-STD-020..023` |
| `T006` | FR-STD-022 | §4 | minimal 自包含骨架 | T005 | `scaffold/minimal/*` | AGENTS-lite、G1-lite/G2-lite、4 核心模板、2 Prompt | minimal 项目自检通过 | `VER-STD-024` |
| `T007` | FR-STD-030..032 | §5 | 阶段权限矩阵 + 原型授权 + 语义未决 | T004 | `agent-rules/stage-permissions.md`、`agent-rules/*`、`prompts/*`、`scaffold/pi-skill/SKILL.md` | 矩阵与规则一致 | 各文件引用同一矩阵 | `VER-STD-011..013` |
| `T008` | FR-STD-040..043 | §6 | 任务状态机与 G2 对齐 | T004 | `specs/task-template.md`、`quality-gates/task-completion.md` | 状态表 + 合法转换集 | 校验器与文档一致 | `VER-STD-014..016` |
| `T009` | FR-STD-041..043 | §6.3 | `-VerifyTask` 自动授予与恢复/幂等 | T008 | `scripts/validate-change.ps1` | 授予与恢复逻辑 | 自动/关键/重复三路径正确 | `VER-STD-017..019` |
| `T010` | FR-STD-060..062 | §8.1–8.2 | `validate-project.ps1` / `validate-change.ps1` | T002 | `scripts/validate-project.ps1`、`scripts/validate-change.ps1`、`scripts/lib/standard-lib.ps1` | 两脚本 + 11 类覆盖 | 正负测试全通过 | `VER-STD-040..047` |
| `T011` | FR-STD-060 | §8.1 | `validate-standard.ps1` 接入新脚本与新文件清单 | T010 | `scripts/validate-standard.ps1` | 更新清单与调用 | 标准仓库校验绿 | `VER-STD-048` |
| `T012` | FR-STD-063 | §8.3 | GitHub Actions 工作流 | T011 | `.github/workflows/validate-standard.yml`、`scripts/ci-validate.ps1` | workflow + CI 串接脚本 | push/PR 触发，双 PS 版本 | `VER-STD-063` |
| `T013` | FR-STD-070..073 | §9 | 初始化脚本健壮性 | T005 | `scripts/init-project.ps1` | 路径防护、JSON、ReportPath、档位差异、失败报告 | 异常输入测试通过 | `VER-STD-050..055` |
| `T014` | FR-STD-050 | §7.1 | 示例审批标注与 A4/A5 对齐 | T004 | `examples/sample-project/**` | simulated 审批 + ARCHIVE 警示 | 检查输出 simulated 警示 | `VER-STD-060` |
| `T015` | FR-STD-051 | §7.2 | 示例边界测试与 CSV 版本一致性 | T014 | `examples/sample-project/tests/`、`knowledge/interfaces/csv-export.md`、`constitution.md` | 新用例 + 版本策略 | 全量测试通过 | `VER-STD-061` |
| `T016` | FR-STD-052..053 | §7.4 | 干净检出重跑证据与修订记录 | T015 | `examples/sample-project/quality/reports/REVISION-v1.1.0-replay.md` | 本次实测记录 | 命令+输出为本次执行 | `VER-STD-062` |
| `T017` | FR-STD-021..024 | §4 | 三档 × Pi 开关 × 移动/离线验证 | T006,T013 | `tests/standard/` | 行为测试 | 6 组合 + 移动后通过 | `VER-STD-025..029` |
| `T018` | FR-STD-080..081 | §16 | 版本、CHANGELOG、迁移、影响清单、SOURCES | T004,T010 | `VERSION`、`CHANGELOG.md`、`MIGRATION-1.0.0-to-1.1.0.md`、`docs/IMPACT-1.1.0.md`、`SOURCES.md` | 文档齐全 | 五要素齐备 | `VER-STD-064` |
| `T019` | FR-STD-090 | — | 分支推送与 PR（不合并） | T018 | Git 远程 | 分支 + PR 链接 | PR 指向 main，未合并 | 人工确认 |
| `T020` | FR-STD-010 | §3 | 交叉引用一致性修复（全仓库） | T004 | 全部受影响文档 | 无冲突残留 | 校验清单全绿 | `VER-STD-048` |
| `T021` | FR-STD-005 | §2.4 | 信任边界写入三处文档与脚本输出 | T003 | `README.md`、`agent-rules/decision-boundaries.md`、`integrations/piagent.md`、`check-approval.ps1` | 一致声明 | 三处可检索到同一声明 | `VER-STD-008` |
| `T022` | FR-STD-062 | §8.2 | 校验器声明"不做语义审查" | T010 | 三个脚本输出 + README | 声明 | 输出含声明行 | `VER-STD-047` |
| `T023` | NFR-STD-004 | §12 | 性能测量（本次实测） | T012 | `quality/reports/` | 计时数据 | ≤180 s 或说明 | `VER-STD-065` |
| `T024` | FR-STD-080 | §16 | ADR 三份 | T001,T004 | `decisions/ADR-000*.md` | ADR-0003/0004/0005 | 状态 Accepted（批准后） | 人工确认 |

<!-- approval-scope:end stage=A3 -->

## 3. 任务状态（执行状态，A3 哈希范围之外）

> 状态值：`Todo / InProgress / Blocked / Done / Verified / Cancelled`
> 转换规则见 `specs/task-template.md` §3（修订后）；本表由执行 Agent 更新。

| Task ID | 状态 | 更新时间 | Verified 依据 | 备注 |
| --- | --- | --- | --- | --- |
| T001 | `Todo` | — | — | 等待 A3 |
| T002 | `Todo` | — | — | 等待 A3 |
| …（全部 Todo） | `Todo` | — | — | A3 未批准 |

## 4. 任务详情（定义区，A3 哈希范围之内）

<!-- approval-scope:begin stage=A3 -->

### T003 实现 `check-approval.ps1`

| 项 | 内容 |
| --- | --- |
| 对应需求 | `FR-STD-004`、`FR-STD-005`、`AC-STD-001..005` |
| 设计章节 | `design.md §2.4` |
| 前置依赖 | T001、T002 |
| 修改范围 | `scripts/check-approval.ps1`、`tests/standard/test-approval.ps1` |
| 目标 | 四态判定（VALID/STALE/MISSING/INVALID）+ 退出码语义 + 信任边界输出 |
| 交付物 | 脚本、正负测试、`approvals.example.json` |
| 验收条件 | `AC-STD-001..005` 全通过；`approver` 为 Agent 名称被拒绝 |
| 测试方法 | `powershell -File tests/standard/test-approval.ps1`（两版本） |

（其余任务详情在实施时按同格式展开；A3 批准时以本节已列任务为准，新增任务需重新走 A3。）

<!-- approval-scope:end stage=A3 -->

## 5. 执行日志（状态区，A3 哈希范围之外）

| 时间 | 任务 | 动作 | 结果 | 备注 |
| --- | --- | --- | --- | --- |
| 2026-12-12 | — | 变更包起草 | — | 等待 A1/A2/A3 |

## 6. 决策日志（状态区）

| 时间 | 问题 | 决定 | 依据 | 需审批 |
| --- | --- | --- | --- | --- |
| 2026-12-12 | 审批存储格式 | 建议 JSON（Q-001） | 零依赖 + 确定性 | 是（A1） |
| 2026-12-12 | 哈希范围 | 建议标记法（Q-002） | 状态更新不失效 A3 | 是（A1） |
| 2026-12-12 | Verified 授予 | 建议 `-VerifyTask` 显式执行（Q-003） | 证据真实 | 是（A2） |
| 2026-12-12 | minimal 范围 | 建议自包含轻量（Q-004） | 可执行性 | 是（A1） |

## 7. 阻塞与升级（状态区）

| 时间 | 阻塞原因 | 影响 | 等待 |
| --- | --- | --- | --- |
| 2026-12-12 | A1/A2/A3 未批准 | 实施任务全部 `Todo` | 项目负责人 |

## 8. 完成统计（状态区）

| 项 | 值 |
| --- | --- |
| 任务总数 | 24 |
| Verified | 0 |
| Blocked | 0（等待审批，属 `Todo`） |

## 9. 审批

任务定义的审批记录在 `approvals.json`（A3 阶段，当前未批准）。本文件不手工维护签字表。
