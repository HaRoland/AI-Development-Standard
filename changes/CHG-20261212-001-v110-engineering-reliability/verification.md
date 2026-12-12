# 验证记录：V1.1.0 工程可靠性改进

> 变更：`CHG-20261212-001-v110-engineering-reliability`
> 状态：**计划阶段（r2，2026-12-13）**。本文件只记录已执行的命令与结果；未执行项一律写 `未执行`。
> r2 更新：追踪矩阵扩展至全部 FR(37)/NFR(6)/EDGE(15)，任务编号对齐 31 任务拆分，新增 `VER-STD-067`。
> r3 更新（2026-12-13）：新增 `VER-STD-068`（标记删除→INVALID）、`VER-STD-069`（A5 三项绑定）、`VER-STD-070`（-VerifyTask 执行约束）；EDGE 15→17；全部仍为 `未执行`。
> r4 更新（2026-12-13）：展开 `025..029` 区间为 5 条独立记录；新增 `VER-STD-071`–`079`（manifest 负向、simulated 默认拒绝、fence 忽略、组合哈希、路径安全、A5 变更核验）；确立编号政策（见 §2.1）；矩阵区间引用全部展开为显式编号；**全部仍为 `未执行`**。

---

## 1. 环境（执行时填写）

| 项 | 内容 |
| --- | --- |
| 操作系统 | `[执行时填写]` |
| PowerShell | 5.1 / 7+（双版本） |
| Python | `[执行时填写]` |
| Git | `[执行时填写]` |
| 代码版本 | 分支 `feature/v1.1.0-engineering-reliability`，基线 `e5b1f6f` |

## 2. 验证用例清单（计划）

| VER ID | 覆盖需求 | 层级 | 用例/步骤 | 期望 | 实际 | 结论 |
| --- | --- | --- | --- | --- | --- | --- |
| `VER-STD-001` | FR-STD-001 | 单元 | 示例 `approvals.json` 可被 schema 校验 | 结构有效 | 未执行 | 未执行 |
| `VER-STD-002` | FR-STD-002 | 单元 | 修改设计 → A2 哈希不匹配、A3 stale | 四态正确 | 未执行 | 未执行 |
| `VER-STD-003` | FR-STD-003 | 单元 | 只改任务状态/日志 → A3 仍 VALID | 通过 | 未执行 | 未执行 |
| `VER-STD-004` | FR-STD-003 | 单元 | 多区域标记拼接哈希稳定 | 确定性 | 未执行 | 未执行 |
| `VER-STD-005` | FR-STD-004 | 行为 | `check-approval.ps1` 正常变更 → 退出 0 | 0 | 未执行 | 未执行 |
| `VER-STD-006` | FR-STD-004 | 行为 | 缺失审批 → 退出 1 + 指出阶段 | 1 | 未执行 | 未执行 |
| `VER-STD-007` | FR-STD-004 | 行为 | 结构非法（缺 stage）→ 退出 1/2 | 非 0 | 未执行 | 未执行 |
| `VER-STD-008` | FR-STD-005 | 行为 | 输出含信任边界行；approver=Agent 被拒 | 通过 | 未执行 | 未执行 |
| `VER-STD-009` | FR-STD-010 | 单元 | 生命周期清单一致性（A4≠G5 等） | 无冲突 | 未执行 | 未执行 |
| `VER-STD-010` | FR-STD-012 | 单元 | 归档前置不含 G5/A5；G5 不要求未归档 | 通过 | 未执行 | 未执行 |
| `VER-STD-011` | FR-STD-030 | 单元 | 权限矩阵在 4 处文件引用一致 | 一致 | 未执行 | 未执行 |
| `VER-STD-012` | FR-STD-031 | 行为 | `prototype/` 被正式代码引用 → 校验报错 | 报错 | 未执行 | 未执行 |
| `VER-STD-013` | FR-STD-032 | 行为 | Prompt 规则含"语义未决不默认实现" | 存在 | 未执行 | 未执行 |
| `VER-STD-014` | FR-STD-040 | 单元 | 合法/非法转换集合判定 | 正确 | 未执行 | 未执行 |
| `VER-STD-015` | FR-STD-041 | 行为 | G2 与状态机描述无矛盾 | 一致 | 未执行 | 未执行 |
| `VER-STD-016` | FR-STD-041 | 行为 | Agent 自授 Verified 被脚本拒绝 | 拒绝 | 未执行 | 未执行 |
| `VER-STD-017` | FR-STD-041 | 行为 | `-VerifyTask` 非关键任务成功 → 状态 Verified | 通过 | 未执行 | 未执行 |
| `VER-STD-018` | FR-STD-041 | 行为 | `-VerifyTask` 关键任务拒绝自动授予 | 拒绝 | 未执行 | 未执行 |
| `VER-STD-019` | FR-STD-042..043 | 行为 | 中断恢复 + 已完成任务不重做 | 跳过并报告 | 未执行 | 未执行 |
| `VER-STD-020` | FR-STD-020,021, AC-STD-020,024 | 行为 | standard+Pi 初始化 → 引用全解析；PATH-MAP 与实际产物逐条一致 | 退出 0 | 未执行 | 未执行 |
| `VER-STD-021` | FR-STD-021 | 行为 | 6 组合初始化 + `validate-project` | 全绿 | 未执行 | 未执行 |
| `VER-STD-022` | FR-STD-023 | 单元 | `.ai-standard.json` 含 commit/hashes | 含 | 未执行 | 未执行 |
| `VER-STD-023` | FR-STD-024 | 行为 | 移动目录 + 断网校验 | 通过 | 未执行 | 未执行 |
| `VER-STD-024` | FR-STD-022 | 行为 | minimal AGENTS 每个引用都存在 | 通过 | 未执行 | 未执行 |
| `VER-STD-025` | FR-STD-021,022 | 行为 | minimal（无 Pi）初始化 + `validate-project` 退出 0 | 通过 | 未执行 | 未执行 |
| `VER-STD-026` | FR-STD-021 | 行为 | standard（无 Pi）：`.pi/` 不存在、10 个 Prompt 不复制 | 通过 | 未执行 | 未执行 |
| `VER-STD-027` | FR-STD-021 | 行为 | full（无 Pi）：workflows/profiles/integrations 齐全 | 通过 | 未执行 | 未执行 |
| `VER-STD-028` | FR-STD-021 | 行为 | `-WithPiAdapter`：`.pi/prompts` 10 个 + skill 存在 | 通过 | 未执行 | 未执行 |
| `VER-STD-029` | FR-STD-022 | 行为 | prompt-manifest 裁剪：minimal 仅 2 Prompt；缺依赖跳过并标 N/A | 通过 | 未执行 | 未执行 |
| `VER-STD-030` | FR-STD-061 | 兼容 | v1.0 快照 `-AllowLegacy` 只报告 | 通过 | 未执行 | 未执行 |
| `VER-STD-031` | FR-STD-061 | 兼容 | `validate-project` 对旧项目不写文件 | 无写入 | 未执行 | 未执行 |
| `VER-STD-040` | FR-STD-061 | 负向 | 需求 ID 重复 | 捕获 | 未执行 | 未执行 |
| `VER-STD-041` | FR-STD-061 | 负向 | FR 无 AC / AC 无 FR | 捕获 | 未执行 | 未执行 |
| `VER-STD-042` | FR-STD-061 | 负向 | 任务引用不存在的 FR | 捕获 | 未执行 | 未执行 |
| `VER-STD-043` | FR-STD-061 | 负向 | VER 无对应 FR/任务 | 捕获 | 未执行 | 未执行 |
| `VER-STD-044` | FR-STD-061 | 负向 | 任务依赖成环（含自环） | 捕获 + 环路径 | 未执行 | 未执行 |
| `VER-STD-045` | FR-STD-061 | 负向 | 状态非法跳转 Todo→Verified | 捕获 | 未执行 | 未执行 |
| `VER-STD-046` | FR-STD-061 | 负向 | Delta 缺 ADDED 段 / ID 与 requirements 不一致 | 捕获 | 未执行 | 未执行 |
| `VER-STD-047` | FR-STD-062 | 行为 | 输出含"语义审查由 G1/G4 负责"声明 | 存在 | 未执行 | 未执行 |
| `VER-STD-048` | FR-STD-060 | 行为 | `validate-standard.ps1` 全绿（含新文件清单） | 0 | 未执行 | 未执行 |
| `VER-STD-050` | FR-STD-070 | 负向 | 目标为文件/盘符根/仓库内部 | 拒绝 | 未执行 | 未执行 |
| `VER-STD-051` | FR-STD-070 | 负向 | Junction 指向外部 | 默认拒绝 | 未执行 | 未执行 |
| `VER-STD-052` | FR-STD-071 | 负向 | 模板缺失 → 预检失败不写盘 | 通过 | 未执行 | 未执行 |
| `VER-STD-053` | FR-STD-071 | 负向 | ReportPath 已存在 → 失败；`-ForceReport` 覆盖 | 通过 | 未执行 | 未执行 |
| `VER-STD-054` | FR-STD-071 | 单元 | 自动与显式 ProjectId 规则一致 | 一致 | 未执行 | 未执行 |
| `VER-STD-055` | FR-STD-072 | 行为 | 换档位二次初始化：不删文件 + 差异报告 | 通过 | 未执行 | 未执行 |
| `VER-STD-056` | FR-STD-071 | 单元 | JSON 由序列化器生成（结构可解析） | 通过 | 未执行 | 未执行 |
| `VER-STD-057` | FR-STD-073 | 负向 | 标准版本不一致 → 拒绝 | 拒绝 | 未执行 | 未执行 |
| `VER-STD-058` | FR-STD-070 | 行为 | Unicode/空格路径初始化 | 通过 | 未执行 | 未执行 |
| `VER-STD-059` | FR-STD-072 | 行为 | 初始化失败报告含阶段/路径/原因 | 通过 | 未执行 | 未执行 |
| `VER-STD-060` | FR-STD-050 | 行为 | 示例审批全部 simulated + 警示 | 通过 | 未执行 | 未执行 |
| `VER-STD-061` | FR-STD-051 | 行为 | 示例全量测试（含新增边界） | 全过 | 未执行 | 未执行 |
| `VER-STD-062` | FR-STD-052 | 行为 | 干净检出重跑 + 性能新测 | 记录为本次 | 未执行 | 未执行 |
| `VER-STD-063` | FR-STD-063 | CI | Actions 双版本 job 绿 | 绿 | 未执行 | 未执行 |
| `VER-STD-064` | FR-STD-080 | 单元 | VERSION/CHANGELOG/迁移/影响/SOURCES 五要素 | 齐 | 未执行 | 未执行 |
| `VER-STD-065` | NFR-STD-004 | 性能 | 全量校验计时 ≤180 s | 达标或说明 | 未执行 | 未执行 |
| `VER-STD-066` | NFR-STD-002 | 行为 | PS 5.1 与 7+ 双版本跑全部脚本测试 | 全过 | 未执行 | 未执行 |
| `VER-STD-067` | FR-STD-064 | 单元 | workflow 静态断言：仅 `contents: read`、无 secrets、无 artifact 上传、无推送 | 全部满足 | 未执行 | 未执行 |
| `VER-STD-068` | FR-STD-002, EDGE-STD-016 | 负向 | 记录 `hash_mode=scope`，删除/清空标记 → 判 `INVALID`；`hash_mode=file` 仍走整文件比对 | INVALID 不回退 | 未执行 | 未执行 |
| `VER-STD-069` | FR-STD-011, AC-STD-012 | 行为 | A5 记录 + release-manifest：记录 Commit / 清单 Commit / 重算交付哈希 / git HEAD 四者一致；篡改任一 → INVALID | 一致才通过 | 未执行 | 未执行 |
| `VER-STD-070` | FR-STD-042, AC-STD-045, EDGE-STD-017 | 负向 | 非白名单命令拒绝(2)；超时杀进程(3, timeout)；输出超限截断(truncated)；证据仍含全量哈希 | 三路径正确 | 未执行 | 未执行 |
| `VER-STD-071` | FR-STD-011, AC-STD-012, EDGE-STD-019 | 负向 | release-manifest 交付路径越界（`..`/盘符/绝对）→ INVALID | 拒绝 | 未执行 | 未执行 |
| `VER-STD-072` | FR-STD-011, AC-STD-012, EDGE-STD-019 | 负向 | manifest `version` 与仓库 `VERSION` 不一致 → INVALID | 拒绝 | 未执行 | 未执行 |
| `VER-STD-073` | FR-STD-011, AC-STD-012, EDGE-STD-019 | 负向 | manifest 重复交付路径 → INVALID | 拒绝 | 未执行 | 未执行 |
| `VER-STD-074` | FR-STD-011, AC-STD-012, EDGE-STD-019 | 负向 | manifest 交付文件缺失 → INVALID | 拒绝 | 未执行 | 未执行 |
| `VER-STD-075` | FR-STD-001,004 | 负向 | simulated=true 默认判 SIMULATED（退出 1）；仅 `-AllowSimulated` 演练放行 | 默认拒绝 | 未执行 | 未执行 |
| `VER-STD-076` | FR-STD-002 | 单元 | fenced code block 内示例标记被忽略，不参与 scope 配对 | 忽略正确 | 未执行 | 未执行 |
| `VER-STD-077` | FR-STD-002 | 单元 | 多 target 组合哈希：同集合同序稳定；换路径/换文件 → 哈希变 | 路径绑定 | 未执行 | 未执行 |
| `VER-STD-078` | FR-STD-002, EDGE-STD-018 | 负向 | target 路径 `..`/盘符/UNC/绝对/符号链接越界 → INVALID | 拒绝 | 未执行 | 未执行 |
| `VER-STD-079` | FR-STD-011, AC-STD-012 | 负向 | manifest.changes[] 中某变更缺 A4 或未归档 → A5 INVALID | 拒绝 | 未执行 | 未执行 |

### 2.1 编号政策（r4 §六.3/§六.4）

- **实际存在的 VER 编号集合（共 70 个，唯一事实来源为上表行）**：
  `001`–`031`、`040`–`048`、`050`–`079`。
- **保留未用编号（不复用、不重排）**：`032`–`039`、`049`。
- 任何文档 **MUST NOT** 用连续区间简写代替实际集合（如把 001 至 070 写成区间），**MUST NOT** 引用集合外编号；
  引用多个 VER 时逐个列出（如 `VER-STD-040,041,042`）。
- 新增验证只追加下一个可用编号（先查保留区，`032–039` 与 `049` 永不启用）。
- 上表现有 70 行、70 个唯一编号（r4 由 57 行展开：拆分 `025..029` 为 5 行 + 新增 `071`–`079` 共 9 行）。

## 3. 命令与原始输出（执行时粘贴）

```text
未执行。
```

## 4. 回归验证

| 项 | 内容 |
| --- | --- |
| V1.0.0 已有能力回归 | 未执行（计划：`validate-standard.ps1` 全绿即为回归） |
| 示例工程回归 | 未执行（计划：25+ 用例 + 新增边界用例） |

<!-- approval-scope:begin stage=A4 -->

## 5. 追踪矩阵（r4：FR 37 / NFR 6 / EDGE 19 / VER 70 全覆盖；无孤儿）

### 5.1 FR → 设计 → 任务 → 验证

| 需求 | 设计章节 | 任务 | 验证用例 | 状态 |
| --- | --- | --- | --- | --- |
| FR-STD-001 | §2.1 | T001 | VER-STD-001,007,075 | Pending |
| FR-STD-002 | §2.2,§2.3,§2.5 | T002,T015 | VER-STD-002,004,066,068,076,077,078 | Pending |
| FR-STD-003 | §2.2 | T002,T014 | VER-STD-003 | Pending |
| FR-STD-004 | §2.4 | T003 | VER-STD-005,006,075 | Pending |
| FR-STD-005 | §2.4 | T003,T004 | VER-STD-008 | Pending |
| FR-STD-010 | §3.1,§3.2 | T005,T006,T007,T008,T009,T010 | VER-STD-009 | Pending |
| FR-STD-011 | §2.1,§3.1,§3.3 | T005,T006,T007,T028 | VER-STD-010,069,071,072,073,074,079 | Pending |
| FR-STD-012 | §3.2,§3.3 | T006,T007,T008,T010 | VER-STD-009,010 | Pending |
| FR-STD-020 | §4.1 | T011 | VER-STD-020,024 | Pending |
| FR-STD-021 | §4.1,§4.5 | T011,T012,T027 | VER-STD-020,021,025,026,027,028 | Pending |
| FR-STD-022 | §4.5 | T012,T027 | VER-STD-021,024,025,029 | Pending |
| FR-STD-023 | §4.3 | T011,T021 | VER-STD-022 | Pending |
| FR-STD-024 | §4.4 | T027 | VER-STD-023 | Pending |
| FR-STD-030 | §5.1 | T013 | VER-STD-011 | Pending |
| FR-STD-031 | §5.2 | T013 | VER-STD-012 | Pending |
| FR-STD-032 | §5.3 | T013 | VER-STD-013 | Pending |
| FR-STD-040 | §6.1 | T014,T017 | VER-STD-014,045 | Pending |
| FR-STD-041 | §6.2 | T014 | VER-STD-015 | Pending |
| FR-STD-042 | §6.3 | T018 | VER-STD-016,017,018,070 | Pending |
| FR-STD-043 | §6.1,§6.3 | T017,T018 | VER-STD-019 | Pending |
| FR-STD-044 | §6.4 | T018 | VER-STD-019 | Pending |
| FR-STD-050 | §7.1 | T024 | VER-STD-060 | Pending |
| FR-STD-051 | §7.2,§7.3 | T025 | VER-STD-061 | Pending |
| FR-STD-052 | §7.4 | T026 | VER-STD-062 | Pending |
| FR-STD-053 | §7.4 | T026 | VER-STD-062 | Pending |
| FR-STD-060 | §8.1 | T015,T016,T017,T019 | VER-STD-048,066 | Pending |
| FR-STD-061 | §8.2 | T016,T017 | VER-STD-030,031,040,041,042,043,044,045,046,047 | Pending |
| FR-STD-062 | §8.2 | T019 | VER-STD-047 | Pending |
| FR-STD-063 | §8.3 | T020 | VER-STD-063 | Pending |
| FR-STD-064 | §8.3,§14 | T020 | VER-STD-067 | Pending |
| FR-STD-070 | §9 | T021 | VER-STD-050,051,058 | Pending |
| FR-STD-071 | §9 | T021 | VER-STD-052,057 | Pending |
| FR-STD-072 | §9 | T022 | VER-STD-053,054,056 | Pending |
| FR-STD-073 | §9 | T023 | VER-STD-055,059 | Pending |
| FR-STD-080 | §16 | T028,T029 | VER-STD-064 | Pending |
| FR-STD-081 | §16 | T028,T031 | VER-STD-064 | Pending |
| FR-STD-090 | §16 | T031 | 人工确认（PR 链接/未合并） | Pending |

### 5.2 NFR → 设计 → 任务 → 验证

| 需求 | 设计章节 | 任务 | 验证用例 | 状态 |
| --- | --- | --- | --- | --- |
| NFR-STD-001（零第三方依赖） | §15 | T015,T016,T017,T019,T021,T022,T023 | VER-STD-048,060 | Pending |
| NFR-STD-002（PS 5.1 与 7+） | §2.5,§8.3 | T002,T015,T020 | VER-STD-066 | Pending |
| NFR-STD-003（确定性） | §2.5 | T002,T015 | VER-STD-004 | Pending |
| NFR-STD-004（≤180 s） | §12 | T030 | VER-STD-065 | Pending |
| NFR-STD-005（可读性/中英规范） | — | T010 | VER-STD-048 | Pending |
| NFR-STD-006（离线） | §4.4 | T027 | VER-STD-023 | Pending |

### 5.3 EDGE → 设计 → 任务 → 验证

| 边界 | 设计章节 | 任务 | 验证用例 | 状态 |
| --- | --- | --- | --- | --- |
| EDGE-STD-001（审批缺失） | §2.4 | T003 | VER-STD-006 | Pending |
| EDGE-STD-002（批准后改设计） | §2.2,§3.3 | T002,T003 | VER-STD-002 | Pending |
| EDGE-STD-003（状态更新不失效） | §2.2 | T002 | VER-STD-003 | Pending |
| EDGE-STD-004（记录结构非法） | §2.1 | T003 | VER-STD-007 | Pending |
| EDGE-STD-005（任务依赖成环） | §8.2 | T017 | VER-STD-044 | Pending |
| EDGE-STD-006（非法状态跳转） | §6.1 | T014,T017 | VER-STD-045 | Pending |
| EDGE-STD-007（危险目标路径） | §9 | T021 | VER-STD-050 | Pending |
| EDGE-STD-008（Junction/Symlink） | §9 | T021 | VER-STD-051 | Pending |
| EDGE-STD-009（ReportPath 冲突） | §9 | T022 | VER-STD-053 | Pending |
| EDGE-STD-010（Unicode/空格路径） | §9 | T023 | VER-STD-058 | Pending |
| EDGE-STD-011（模板缺失预检） | §9 | T021 | VER-STD-052 | Pending |
| EDGE-STD-012（换档位二次初始化） | §9 | T023 | VER-STD-055 | Pending |
| EDGE-STD-013（移动+离线） | §4.4,§7.4 | T026,T027 | VER-STD-023,062 | Pending |
| EDGE-STD-014（CSV 覆盖已存在文件） | §7.2 | T025 | VER-STD-061 | Pending |
| EDGE-STD-015（nx=3 最小网格） | §7.2 | T025 | VER-STD-061 | Pending |
| EDGE-STD-016（scope 记录但标记被删） | §2.2 | T002,T003 | VER-STD-068 | Pending |
| EDGE-STD-017（-VerifyTask 非白名单/超时/超限） | §6.3 | T018 | VER-STD-070 | Pending |
| EDGE-STD-018（target 路径越界/符号链接） | §2.2 | T002,T003 | VER-STD-078 | Pending |
| EDGE-STD-019（manifest 路径/版本/重复/缺失） | §2.1 | T003 | VER-STD-071,072,073,074 | Pending |

### 5.4 反向检查（无孤儿）

- 孤儿任务：0（31 任务全部挂 FR/NFR；T029→FR-080、T030→NFR-004、T031→FR-081/090）。
- 孤儿验证：0。实际集合 = `001`–`031`、`040`–`048`、`050`–`079`（70 个，逐个见 §2）；每个 VER 至少关联一项 FR/NFR/EDGE（§5.1–§5.3）。
- 无断链：每个 `Pending` 行的四列均非空。

<!-- approval-scope:end stage=A4 -->

## 6. 未覆盖项与已知限制（计划期预登记）

| 项 | 原因 | 影响 | 处理 |
| --- | --- | --- | --- |
| Linux/macOS CI | 未授权扩展范围 | 非 Windows 未验证 | 声明为未验证 |
| 审批身份真实性 | 无签名机制 | 哈希≠身份 | 文档声明（FR-STD-005） |
| 关键任务自动 Verified | 故意不提供 | 需人工 | 设计 §6.1 |

<!-- approval-scope:begin stage=A4 -->

## 7. 结论

**计划阶段，无验证结论。** A4 只能基于 §3 的真实执行输出签署。

<!-- approval-scope:end stage=A4 -->
