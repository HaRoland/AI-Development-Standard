# 任务清单：V1.1.0 工程可靠性改进

> 变更：`CHG-20261212-001-v110-engineering-reliability` ｜ r2 修订：2026-12-13 ｜ 状态：`Draft`（A3 待批）
> 结构：**§2 与 §4 属任务定义（A3 哈希范围）**；**§3、§5、§6、§7、§8 属执行状态（A3 哈希范围之外）**。
> r2 变更：拆分原 T004/T010/T013（原 24 任务 → 31 任务），新增 §4.1 关键任务表，任务编号按阶段重排。
> r3 变更（2026-12-13）：§4.1 关键任务表补"分类依据"列（任务书 §三.4）；"测试方法"列必须为可直接执行的完整命令行（Q-007 决定）。
> r4 变更（2026-12-13）：§2"测试方法"列改为 **验证编号 ｜ 执行方式**（命令或人工验收），任务 T002 改为 N1–N3，T029 改为 ADR 迁移（ADR 草稿已作为 A2 前置交付置于本包 `adr/`）；文档类任务的命令在 T019 完成后执行。

<!-- approval-scope:begin stage=A3 -->

## 2. 任务定义总表

| Task ID | 需求 | 设计章节 | 目标 | 依赖 | 修改范围（仅此范围） | 交付物 | 验收条件 | 测试方法（验证编号 ｜ 执行方式） |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `T001` | FR-STD-001 | §2.1 | 定义 `approvals.json` schema（v1：hash_mode/gates_required/commit_sha/simulated 默认拒绝）+ 示例文件 | — | `changes/**` 模板、`scaffold/` | schema 说明 + `approvals.example.json` | 校验器可解析示例；未知 schema 被拒；simulated 默认拒绝 | VER-STD-001 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-approval.ps1 -Case schema` |
| `T002` | FR-STD-002,003 | §2.2,§2.5 | 实现 N1–N3 规范化（仅 BOM+换行）、scope 提取（忽略 fenced block）、多 target 组合哈希、失效传播 | T001 | `scripts/lib/standard-lib.ps1` | `Get-NormalizedText`、`Get-ApprovalScope`、`Get-CombinedSha256`、传播逻辑 | 双版本哈希一致；标记缺陷判 INVALID；组合哈希含路径 | VER-STD-002,003,004,066,076,077 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-lib.ps1` |
| `T003` | FR-STD-004,005 | §2.4 | 实现 `check-approval.ps1`（四态、A5 三项核对、changes[] A4 核验、路径安全、simulated 默认拒绝） | T002 | `scripts/check-approval.ps1`、`tests/standard/test-approval.ps1` | 脚本 + 退出码 + 信任边界输出 | AC-STD-001..006、012 全过；负向 071..075/078/079 全过 | VER-STD-005,006,007,068,069,071,072,073,074,075,078,079 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-approval.ps1` |
| `T004` | FR-STD-005 | §2.4 | 信任边界写入 README/Agent Rules/集成文档 | T003 | `README.md`、`agent-rules/decision-boundaries.md`、`integrations/piagent.md` | 三处一致声明 | 三处可检索同一声明 | VER-STD-008 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（在 T019 后执行） |
| `T005` | FR-STD-010,011 | §3.1 | README/AGENTS 生命周期与 A0–A5 定义 | T004 | `README.md`、`AGENTS.md` | 新时序表 | AC-STD-010 可检 | VER-STD-009 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T006` | FR-STD-010,011,012 | §3.1,§3.3 | `workflows/` 6 篇流程与审批点对齐 | T005 | `workflows/*.md`（6 篇） | 对齐后流程 | 无旧 A4/G5 冲突表述 | VER-STD-009,010 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T007` | FR-STD-011,012 | §3.3 | `quality-gates/` 6 篇门禁职责边界对齐 | T005 | `quality-gates/*.md`（6 篇） | 对齐后门禁 | 门禁职责边界表一致 | VER-STD-010 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T008` | FR-STD-012,010 | §3.2 | `changes/` 归档前置与 `prompts/` 10 篇对齐 | T005 | `changes/archive-guide.md`、`changes/proposal-template.md`、`prompts/*.md`（10 篇） | 归档只要求 A4；Prompt A4/A5 | 归档/G5 互不引用 | VER-STD-010 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T009` | FR-STD-010 | §3.2 | `constitution/` 与 `knowledge/`、`decisions/` 模板引用对齐 | T005 | `constitution/constitution-template.md`、`knowledge/README.md`、`decisions/README.md` | 对齐后模板 | 引用同一时序 | VER-STD-009 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T010` | FR-STD-010,012 | §3 | 全仓库交叉引用一致性清扫 | T006,T007,T008,T009 | 全部受影响文档 | 无冲突残留 | `validate-standard.ps1` 绿 + 冲突清单为空 | VER-STD-048 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1` |
| `T011` | FR-STD-020,023 | §4.1,§4.2,§4.3 | 路径映射表 + prompt-manifest + 标准清单扩展 | T005 | `docs/PATH-MAP.md`、`scaffold/prompt-manifest.json`、`scaffold/` 元数据模板 | 映射与 manifest | manifest 可解析、映射与 init 一致（组合行为由 T027 覆盖） | VER-STD-020,022 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T012` | FR-STD-021,022 | §4.5 | minimal 自包含骨架（AGENTS-lite + G1-lite/G2-lite + 4 模板 + 2 Prompt） | T011 | `scaffold/minimal/*` | minimal 骨架 | AC-STD-021；无悬空引用 | VER-STD-024 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-profiles.ps1` |
| `T013` | FR-STD-030,031,032 | §5 | 阶段权限矩阵 + 原型授权 + 语义未决规则，四处一致引用 | T005 | `agent-rules/stage-permissions.md`（新）、`agent-rules/*`、`prompts/*`、`scaffold/pi-skill/SKILL.md` | 矩阵与一致引用 | AC-STD-030..032 | VER-STD-011,012,013 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T014` | FR-STD-040,041 | §6.1,§6.2 | `specs/task-template.md` 状态机 + G2 门禁对齐 | T005 | `specs/task-template.md`、`quality-gates/task-completion.md` | 状态表与合法转换集 | AC-STD-040,043 | VER-STD-014,015 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1`（T019 后） |
| `T015` | FR-STD-002,060,061 | §8.1,§10.2 | 实现 `scripts/lib/standard-lib.ps1`（哈希/组合/路径/JSON/进程/表格/退出码） | T002 | `scripts/lib/standard-lib.ps1`、`tests/standard/test-lib.ps1` | 共用库 | 双版本单元测试通过 | VER-STD-004,066,076,077 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-lib.ps1` |
| `T016` | FR-STD-060,061 | §8.1,§8.2 | 实现 `validate-project.ps1`（11 类中的项目级项） | T011,T015 | `scripts/validate-project.ps1`、`tests/standard/test-validate-project.ps1` | 脚本 | 正向 + 负向（ID/追踪/漂移） | VER-STD-040,041,042,043,047 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-validate-project.ps1` |
| `T017` | FR-STD-060,061 | §8.1,§8.2 | 实现 `validate-change.ps1`（DAG/状态/Delta/追踪） | T014,T015 | `scripts/validate-change.ps1`、`tests/standard/test-validate-change.ps1` | 脚本 | 环/非法状态/Delta 错误均捕获 | VER-STD-044,045,046 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-validate-change.ps1` |
| `T018` | FR-STD-042,043,044 | §6.3,§6.4 | `-VerifyTask` 授予 + 证据 + 关键任务拒绝 + 恢复幂等 + 超时/有界采集 | T017 | `scripts/validate-change.ps1`、`tests/standard/test-verify-task.ps1` | 授予与拒绝路径 | AC-STD-041,042,044,045；证据 8 字段齐全 | VER-STD-016,017,018,019,070 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-verify-task.ps1` |
| `T019` | FR-STD-060,062 | §8.1,§8.2 | `validate-standard.ps1` 接入新脚本、新文件清单、语义审查声明 | T016,T017,T018 | `scripts/validate-standard.ps1` | 更新后校验器 | 标准仓库校验绿 + 声明行存在 | VER-STD-048,060 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1` |
| `T020` | FR-STD-063,064 | §8.3 | `ci-validate.ps1` + `.github/workflows/validate-standard.yml` | T019 | `scripts/ci-validate.ps1`、`.github/workflows/validate-standard.yml` | workflow | 触发/四类测试/双环境/最小权限 | VER-STD-063,064,067 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/ci-validate.ps1 -PowerShellHost powershell`（pwsh 环境由 CI 另一 job 执行；064/067 为 workflow 静态断言，由 ci-validate 内置） |
| `T021` | FR-STD-070,071 | §9 | 初始化：路径合法性、重解析点防护、标准预检、版本一致 | T011 | `scripts/init-project.ps1` | 防护与预检 | AC-STD-070；负向测试过 | VER-STD-050,051,052,057 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-init.ps1 -Category path` |
| `T022` | FR-STD-072 | §9 | 初始化：JSON 序列化、ReportPath 保护、ProjectId 统一 | T021 | `scripts/init-project.ps1` | 输入安全 | AC-STD-071 | VER-STD-053,054,056 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-init.ps1 -Category input` |
| `T023` | FR-STD-073 | §9 | 初始化：重复执行幂等、档位差异报告、失败阶段报告 | T021,T022 | `scripts/init-project.ps1`、`tests/standard/test-init.ps1` | 幂等与差异报告 | AC-STD-072；Unicode/空格路径过 | VER-STD-055,058,059 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-init.ps1 -Category repeat` |
| `T024` | FR-STD-050 | §7.1 | 示例审批全量标注 simulated + A4/A5 对齐 + ARCHIVE 警示 | T005 | `examples/sample-project/**`（审批与归档文档） | 示例审批记录 | 每条 simulated + 警示 | VER-STD-060 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/check-approval.ps1 -ChangeDir examples/sample-project/changes/archive/2026-12-12-heat1d-solver -AllowSimulated` |
| `T025` | FR-STD-051 | §7.2,§7.3 | 示例边界测试（CSV 覆盖、nx=3）+ CSV/宪法版本策略一致 | T024 | `examples/sample-project/tests/`、`knowledge/interfaces/csv-export.md`、示例 `constitution.md` | 新用例 + 条款对齐 | 全量测试过（含新用例） | VER-STD-061 ｜ `cd examples/sample-project && python3 -m unittest discover -s tests -v` |
| `T026` | FR-STD-052,053 | §7.4 | 干净检出重跑（运行/测试/算例/性能新测）+ 修订记录追加 | T025 | `examples/sample-project/quality/reports/REVISION-v1.1.0-replay.md` | 本次实测证据 | 命令与输出为本次执行；历史文件未改 | VER-STD-062 ｜ `git worktree add <tmp> HEAD && cd <tmp>/examples/sample-project && python3 -m unittest discover -s tests -v && python3 -c "import time,sys;sys.path.insert(0,'src');import heat1d;t=time.perf_counter();heat1d.solve(nx=1001,t_end=0.05);print(f'{time.perf_counter()-t:.4f}s')"` |
| `T027` | FR-STD-021,022,023,024 | §4 | 三档 × Pi 开关 × 移动/离线 行为测试 | T012,T023 | `tests/standard/test-profiles.ps1` | 6 组合 + 移动离线测试 | AC-STD-020,022 | VER-STD-021,023,025,026,027,028,029 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File tests/standard/test-profiles.ps1` |
| `T028` | FR-STD-080 | §16 | VERSION/CHANGELOG/迁移/影响清单/SOURCES | T010 | `VERSION`、`CHANGELOG.md`、`MIGRATION-1.0.0-to-1.1.0.md`、`docs/IMPACT-1.1.0.md`、`SOURCES.md` | 五要素文档 | AC-STD-080 | VER-STD-064 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -File scripts/validate-standard.ps1` |
| `T029` | FR-STD-080 | §3.3 | A2 批准后把本包 `adr/` 三份 ADR 草稿迁入 `decisions/` 并置 `Accepted`（ADR 起草已是 A2 前置交付，不在本任务内新写） | T005 | `decisions/ADR-0003-*.md`、`ADR-0004-*.md`、`ADR-0005-*.md`、`decisions/index.md` | 3 份 ADR 落位 + 索引更新 | 迁移后 `decisions/` 与 `adr/` 内容一致、状态 Accepted | — ｜ 人工验收：A2 前核对 `adr/` 草稿齐全；迁入后由项目负责人核对索引与状态 Accepted |
| `T030` | NFR-STD-004 | §12 | 全量校验性能测量（本次实测） | T020 | `quality/reports/PERF-v1.1.0.md` | 计时数据 | ≤180 s 或如实说明 | VER-STD-065 ｜ `powershell -NoProfile -ExecutionPolicy Bypass -Command "Measure-Command { & '.\scripts\validate-standard.ps1' \| Out-Host }"` |
| `T031` | FR-STD-090 | — | 推送分支 + 创建指向 main 的 PR（不合并） | T026,T028,T030 | Git 远程（仅分支） | 分支 + PR 链接 | PR 存在、main 未改、未合并 | — ｜ 人工验收：核对 PR 页面 state=open、merged=false、base=main，且 main SHA 未变（AC-STD-090） |

<!-- approval-scope:end stage=A3 -->

## 3. 任务状态（执行状态，A3 哈希范围之外）

> 状态值与转换见 `specs/task-template.md` §3（修订后）；`Verified` 只能由 `gate:verify-task`（附证据）或 `human:<name>` 授予。

| Task ID | 状态 | 更新时间 | Verified 依据 | 备注 |
| --- | --- | --- | --- | --- |
| T001–T031 | `Todo` | — | — | A1/A2/A3 未签署，不实施 |

## 4. 任务详情（定义区，A3 哈希范围之内）

<!-- approval-scope:begin stage=A3 -->

### 4.1 关键任务表（Q-003 决定：**在 A3 批准时确定，Agent 不得自行增删**）

**判定标准（提交 A3 确认）**：

1. 影响审批/校验机制本身（判定逻辑错误会放过违规）；
2. 影响公共脚本接口或退出码语义（破坏 CI 与调用方契约）；
3. 影响初始化写入安全（越界/覆盖风险）；
4. 影响交付动作（推送/PR/版本）；
5. 影响示例证据真实性。

**提议关键任务清单（待 A3 批准/调整；r3 补分类依据，任务书 §三.4）**：

| Task ID | 判定标准（引自上） | 分类依据（为什么它落在该标准内） | 人工验收方式 |
| --- | --- | --- | --- |
| `T003` | 标准 1 | `check-approval.ps1` 是审批有效性的唯一判定器；判定逻辑错误会把违规审批放行为"有效" | 负责人逐条执行正负用例（AC-001..006）并签字 |
| `T017` | 标准 1 | `validate-change.ps1` 负责状态转换/DAG/Delta 判定；误判会放行非法状态与环依赖 | 负责人执行负向用例清单（VER-044..046） |
| `T018` | 标准 1 | `-VerifyTask` 是 `Verified` 的授予入口；误授予会污染下游依赖解除 | 负责人核对证据 8 字段与三条拒绝路径 |
| `T019` | 标准 2 | `validate-standard.ps1` 是对外校验入口，其退出码被 CI 与流程依赖；改动破坏契约会使门禁形同虚设 | 负责人运行标准仓库全量校验并核对退出码语义 |
| `T021` | 标准 3 | 初始化路径防护与标准预检；缺陷会造成越界写入或用错版本模板 | 负责人执行危险路径用例（VER-050..052,057） |
| `T022` | 标准 3 | `ReportPath` 默认失败保护；缺陷会静默覆盖用户已有报告 | 负责人核对冲突失败与 `-ForceReport` 两条路径 |
| `T026` | 标准 5 | 示例证据真实性产出者；缺陷会使"本次实测"变成引用旧数据 | 负责人核对重跑记录、输出时间戳与历史文件未被修改 |
| `T031` | 标准 4 | 推送/PR 是实际交付动作，误操作（强推/改 main/自合并）不可逆 | 负责人确认 PR 链接、base 指向 main、未合并、main 未改 |

> 非关键任务可由 `validate-change.ps1 -VerifyTask` 授予 `Verified`；关键任务只能 `human:<name>`。
> 本表属 A3 定义区：修改本表 = 任务定义变更 = A3 失效。

### 4.2 任务详情

#### T003 实现 `check-approval.ps1`

| 项 | 内容 |
| --- | --- |
| 对应需求 | `FR-STD-004`、`FR-STD-005`、`AC-STD-001..005` |
| 设计章节 | `design.md §2.4`、`§2.5` |
| 前置依赖 | T001、T002 |
| 修改范围 | `scripts/check-approval.ps1`、`tests/standard/test-approval.ps1` |
| 目标 | 四态判定（VALID/STALE/MISSING/INVALID）+ 退出码（0/1/2）+ 信任边界输出 + 原因链展示 |
| 交付物 | 脚本、正负测试、`approvals.example.json` 引用 |
| 验收条件 | AC-STD-001..005；approver 为 Agent 名被拒；未知 schema 被拒；标记缺陷判 INVALID |
| 测试方法 | `powershell -File tests/standard/test-approval.ps1`（PS 5.1 与 7+ 各跑一次） |

#### T018 `-VerifyTask` 授予与恢复

| 项 | 内容 |
| --- | --- |
| 对应需求 | `FR-STD-042`、`FR-STD-043`、`FR-STD-044`、`AC-STD-041,042,044` |
| 设计章节 | `design.md §6.3`、`§6.4`、`§8.1` |
| 前置依赖 | T017（依赖其状态判定基础） |
| 修改范围 | `scripts/validate-change.ps1`、`tests/standard/test-verify-task.ps1` |
| 目标 | 真实执行已批准命令、证据 8 字段齐全、关键任务拒绝、下游阻塞、恢复与 `-RedoTask` |
| 交付物 | 授予路径、拒绝路径、证据解析、恢复提示 |
| 验收条件 | AC-STD-041,042,044；命令与定义区不一致时拒绝（退出码 2）；`verified_by=agent` 判 INVALID |
| 测试方法 | `powershell -File tests/standard/test-verify-task.ps1`（双版本）；含"真实执行失败命令 → 保持 Done"负向用例 |

#### T021 初始化路径与预检

| 项 | 内容 |
| --- | --- |
| 对应需求 | `FR-STD-070`、`FR-STD-071`、`AC-STD-070` |
| 设计章节 | `design.md §9`、`§9.0` |
| 前置依赖 | T011（依赖 manifest） |
| 修改范围 | `scripts/init-project.ps1`、`tests/standard/test-init.ps1` |
| 目标 | 非法路径/盘符根/仓库内部/已存在文件拒绝；Junction/Symlink 越界防护（默认拒绝）；写前标准预检（manifest 哈希）；版本不一致拒绝 |
| 交付物 | 防护与预检函数 + 测试 |
| 验收条件 | AC-STD-070；模板缺失不写盘；版本不一致退出非 0 |
| 测试方法 | `powershell -File tests/standard/test-init.ps1 -Category path`（双版本） |

> 其余任务详情在实施时按同格式展开；A3 批准时以本节已列关键任务与 §2 表为准，新增任务需重新走 A3。

<!-- approval-scope:end stage=A3 -->

## 5. 执行日志（状态区，A3 哈希范围之外）

| 时间 | 任务 | 动作 | 结果 | 备注 |
| --- | --- | --- | --- | --- |
| 2026-12-12 | — | r1 变更包起草 | — | 等待审批 |
| 2026-12-13 | — | r2 修订（拆分/FR 自查/S 展开/设计补充） | — | 等待审查与 A1/A2/A3 |
| 2026-12-13 | — | r3 修订（哈希规则修正、A5 绑定、-VerifyTask 执行安全、S 决定、关键任务分类依据） | — | 等待最终审查与 A1/A2/A3 |
| 2026-12-13 | — | r4 修订（哈希规范统一、Delta 重核、测试方法列命令化、ADR 先行、依赖结构统一、VER 口径修复） | — | 等待最终审查与 A1/A2/A3 |

## 6. 决策日志（状态区）

| 时间 | 问题 | 决定 | 依据 | 需审批 |
| --- | --- | --- | --- | --- |
| 2026-12-13 | Q-001..Q-004、Q-005 | 按审查指示采纳（见 `clarification.md` 第一部分） | 2026-12-13 审查指示 | A1 确认 |
| 2026-12-13 | 任务拆分 | T004→T005..T010；T010→T016..T019；T013→T021..T023（编号按阶段重排） | 审查 §二.3 | A3 确认 |
| 2026-12-13 | 关键任务清单 | 提议 8 项（§4.1），待 A3 定稿 | Q-003 决定 | A3 确认 |
| 2026-12-13 | r3 三决定 | 规范化仅 BOM+换行、标记删除→INVALID（Q-002 修正）；A5 绑定 Commit+清单+文件哈希（Q-006）；-VerifyTask 安全执行（Q-007）；S-001..006 采纳 | 2026-12-13 第三轮审查 | A1 确认 |
| 2026-12-13 | r4 五细化 | 阶段 hash_mode 规则（A0/A5=file，A1–A4=scope）；fence 忽略；多 target 组合算法；target 路径安全；gates_required 独立字段；simulated 默认拒绝；ADR 先行于 A2 | 2026-12-13 第四轮审查 | A1/A2 确认 |

## 7. 阻塞与升级（状态区）

| 时间 | 阻塞原因 | 影响 | 等待 |
| --- | --- | --- | --- |
| 2026-12-12 | A1/A2/A3 未签署 | 31 个任务全部 `Todo` | 项目负责人 + ChatGPT 独立审查 |

## 8. 完成统计（状态区）

| 项 | 值 |
| --- | --- |
| 任务总数 | 31 |
| Verified | 0 |
| Blocked | 0（属 `Todo`，等待审批） |

## 9. 审批

任务定义的审批记录在 `approvals.json`（A3 阶段，当前未批准）。本文件不手工维护签字表。
