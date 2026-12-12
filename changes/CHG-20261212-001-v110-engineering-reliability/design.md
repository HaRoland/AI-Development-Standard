# 技术设计：V1.1.0 工程可靠性改进

> 变更：`CHG-20261212-001-v110-engineering-reliability` ｜ 前置：`requirements.md`（A1 待批）
> 状态：`Draft` ｜ 决策人：项目负责人 + ChatGPT ｜ 起草：Piagent ｜ 日期：2026-12-12

---

<!-- approval-scope:begin stage=A2 -->

## 1. 设计目标与约束

| 项 | 内容 |
| --- | --- |
| 对应需求 | `FR-STD-001..090`、`NFR-STD-001..006` |
| 目标 | 让审批、生命周期、档位、状态机、校验全部**可机械验证**；文档零冲突 |
| 约束 | 零第三方依赖；PS 5.1 与 7+ 双兼容；保留 V1.0.0 历史；不改治理原则 |
| 明确不做 | 数字签名/SSO、非 Windows CI、新 profile、重写历史 |

## 2. 方案比较（修订一：审批）

| 方案 | 做法 | 优点 | 缺点 | 结论 |
| --- | --- | --- | --- | --- |
| A | JSON 记录 + 标记范围 + SHA-256 | 内置解析、确定性、范围可控 | 人写 JSON 需谨慎 | **选定** |
| B | YAML | 人写友好 | 无内置解析，需依赖或手写 | 否决 |
| C | Git 签名 | 强身份 | 需 GPG/SSH 配置，仍不表达阶段依赖 | 否决（可叠加） |
| D | Markdown 表格 | 单文件 | 解析脆弱 | 否决 |

### 2.1 `approvals.json` 结构（schema `approval-record/v1`）

```json
{
  "schema": "approval-record/v1",
  "change_id": "CHG-20261212-001-v110-engineering-reliability",
  "baseline_commit": "e5b1f6f753917b6f305d4018fe6a1ab328255525",
  "approvals": [
    {
      "stage": "A1",
      "approver": "项目负责人",
      "approved_at": "2026-12-13T10:00:00+08:00",
      "target": ["changes/<ID>/requirements.md", "changes/<ID>/specs/<cap>/spec.md"],
      "content_version": "req-2026-12-13-r1",
      "content_sha256": "…64 hex…",
      "hash_mode": "scope",
      "depends_on": [],
      "simulated": false,
      "notes": "",
      "commit_sha": null
    }
  ],
  "history": []
}
```

字段语义：

| 字段 | 必填 | 规则 |
| --- | --- | --- |
| `stage` | 是 | 枚举 `A0/A1/A2/A3/A4/A5`，**只增不改** |
| `approver` | 是 | 人工姓名；**禁止**写 `Piagent`/`Agent`/`Codex` 等（脚本校验拒绝） |
| `approved_at` | 是 | ISO 8601 带时区（S-003 已决）；无时区 → 结构错误 |
| `target` | 是 | 被批准对象路径（相对仓库根），必须存在 |
| `content_version` | 是 | 人工可读版本标识（如 `req-2026-12-13-r1`） |
| `content_sha256` | 是 | 哈希范围规范化后 SHA-256；64 位小写 hex |
| `hash_mode` | 是 | `"scope"`（批准时文件含 approval-scope 标记）或 `"file"`（批准时即整文件模式）。**批准后不得改写**；改写视为篡改 → `INVALID` |
| `depends_on` | 是 | **审批阶段依赖**（审批对审批）：依赖阶段字符串数组（见 §2.3/§3.3），由 `check-approval.ps1` 做传播 |
| `gates_required` | 是（A4/A5 必填，其余 `[]`） | **门禁证据依赖**（审批对门禁，与 `depends_on` 是两种不同数据结构）：如 A4=`["G2","G3","G4"]`、A5=`["G5"]`；校验时按命名约定查 `quality/reports/G<n>-*.md` 且须含"通过"结论 |
| `simulated` | 是 | `true` = 示例/演练；**默认拒绝**——`check-approval.ps1` 判为 `SIMULATED`（视同未批准，退出码 1）；只有显式 `-AllowSimulated`（演练模式）才接受，**真实门禁（G1/G4/G5）与审批流程禁止使用该开关** |
| `notes` | 否 | `simulated=true` 时必填 |
| `commit_sha` | A5 必填，其余阶段 `null` | A5 **必须绑定最终代码 Commit SHA**（40 位小写 hex）；非 A5 阶段出现非空值 → 结构错误 |

**A5 交付绑定（r3 新增，任务书 §三.2）**：A5 记录除 `commit_sha` 外，`target` **必须**包含发布清单 `quality/reports/release-manifest-<version>.json`，清单内含：版本号、Commit SHA、交付物路径与每个交付文件的 SHA-256。`content_sha256` 对清单计算。`check-approval.ps1` 对 A5 额外执行三项核对：①清单 Commit == 记录 `commit_sha`；②按清单重算交付文件哈希并比对；③git 可用时 `commit_sha` == `git rev-parse HEAD`。任一不符 → A5 `INVALID`。

#### release-manifest Schema（`release-manifest/v1`，r4 §五.3）

```json
{
  "schema": "release-manifest/v1",
  "version": "1.1.0",
  "commit_sha": "40 位小写 hex",
  "created_at": "ISO 8601 含时区",
  "changes": [
    { "change_id": "CHG-...", "archived_path": "changes/archive/YYYY-MM-DD-<slug>/" }
  ],
  "deliverables": [
    { "path": "相对仓库根、正斜杠路径", "sha256": "64 位小写 hex", "bytes": 12345 }
  ]
}
```

清单规则（r4 §五）：

1. **交付文件哈希 = 原始字节 SHA-256**（不做 BOM/换行规范化）——与审批内容哈希（§2.5 规范化后）**故意不同**：前者管交付物字节一致性，后者管批准内容语义一致性。
2. `path` 必须相对、正斜杠、无 `..`、无盘符/UNC；解析（含跟随符号链接）后仍在仓库根内；重复 path → `INVALID`；文件缺失 → `INVALID`；`version` 与仓库 `VERSION` 不一致 → `INVALID`（负向测试 `VER-STD-071,072,073,074`）。
3. `changes[]` 每项必须：归档目录存在、其内 `approvals.json` 存在、A4 记录 **VALID 且 `simulated=false`**；任一不满足 → A5 `INVALID`（`VER-STD-079`）。
4. 演练模式边界：`simulated=true` 记录只能在示例/培训中配合 `-AllowSimulated` 使用；发布清单生成与 G5/A5 自动化路径**不接受** simulated 记录（`VER-STD-075`）。

**Schema 版本策略（Q-001 决定）**：

- `schema` 必填，当前 `approval-record/v1`；
- `check-approval.ps1` 遇到未知 schema 版本 → 拒绝执行并提示升级，**不静默降级**；
- 破坏性字段变更必须升 `v2` 并写入迁移文档；可选字段新增可保留在 `v1`；
- 校验器对 `schema` 非法（缺失/非字符串/未知值）判定 `INVALID`。

**追加语义**：同一阶段重新批准时，旧记录移入 `history[]`（含 `superseded_at`、`superseded_reason`），`approvals[]` 只保留当前有效记录。这样"批准后修改 → 重新批准"有审计链。

### 2.2 哈希范围标记

```text
<!-- approval-scope:begin stage=A1 -->
…需求正文（FR/NFR/AC/EDGE）…
<!-- approval-scope:end stage=A1 -->
```

- 无标记时的处理**取决于记录的 `hash_mode`**（r3 修订，Q-002 修正）：
  - 记录为 `hash_mode="file"` → 对 `target` 整文件哈希比对；若属 §2.2 阶段规则的 file 阶段（A0/A5）输出信息行 `file-mode (by design)`；若属 v1.0 迁移记录（旧记录无 `hash_mode` 字段）输出 `legacy` 提示并给迁移指引；
  - 记录为 `hash_mode="scope"` 而当前文件**无任何标记或标记被破坏** → **`INVALID`，绝不降级为 legacy**（任务书 §三.1：删除/破坏标记即篡改）。
- **多区域**：同一阶段允许多对标记（如 `tasks.md` 的 §2 与 §4）；哈希对象为按出现顺序拼接的区域内容（每区域规范化后，以单个 `\n` 连接）。

**阶段 `hash_mode` 使用规则（r4 §一.4，确定性，不依赖调用方选择）**：

| 阶段 | hash_mode | 理由 |
| --- | --- | --- |
| A0 立项 | `file` | 宪法/概览为整份文档批准，不设标记区 |
| A1 需求 | `scope` | `requirements.md` 与 Delta Spec 内含 `approval-scope:stage=A1` 标记 |
| A2 设计 | `scope` | `design.md` 设计区与 ADR 草稿内含 `stage=A2` 标记 |
| A3 任务 | `scope` | `tasks.md` §2/§4 定义区标记 |
| A4 变更验收 | `scope` | `verification.md` 结论区与追踪矩阵标记 |
| A5 版本发布 | `file` | `release-manifest` 为机器生成 JSON，无标记；整文件哈希 |

规则：同一记录的全部 `target` **必须同属一种 hash_mode**（混用 → 结构错误）；记录的 `hash_mode` 与阶段规则不符 → `INVALID`。

**Fenced code block 规则（r4 §一.5）**：scope 解析**忽略 Markdown fenced code block（``` 或 ~~~ 围栏）内的内容**——文档中的标记示例（如本文件 §2.2 的示例）不构成 scope；围栏内 begin/end 不参与配对计数；跨围栏的标记视为结构错误（`INVALID`）。

**多 target 确定性组合算法（r4 §一.6）**：

```text
1) 对每个 target：按该记录 hash_mode 计算单文件哈希 H_i
   （scope：规范化后的标记区域拼接；file：规范化后的整文件）
2) target 按规范化相对路径排序（正斜杠、ordinal 升序，同序则字节序）
3) 流 = 对每个 target 依次追加： UTF8(path_i) + 0x0A + UTF8(hex(H_i)) + 0x0A
4) content_sha256 = SHA256(流)（小写 hex）
```
路径入流 → 换路径/换文件名必变；逐文件哈希入流 → 文件边界无歧义（`VER-STD-077`）。

**target 路径安全（r4 §一.7，违反 → `INVALID`）**：

1. 相对路径、正斜杠；禁止 `..`、盘符、UNC、空段、前导 `/`；
2. 解析后（含跟随符号链接）必须落在记录所属根内（变更记录→变更目录；A0/A5→项目根）；
3. 路径上任一重解析点（Symlink/Junction）指向根外 → `INVALID`；目标必须是常规文件（目录 → `INVALID`）；
4. 越界/符号链接负向测试：`VER-STD-078`。

**标记缺陷判定表（Q-002 决定：重复/格式错误 → `INVALID`，不回退）**：

| 情形 | 判定 |
| --- | --- |
| 成对、stage 一致、非空内容、位于允许文件 | 取区域规范化后哈希 |
| begin/end 数量不配对 | `INVALID` |
| 同对 begin/end 的 `stage` 属性不一致 | `INVALID` |
| 标记嵌套（同 stage 或跨 stage） | `INVALID` |
| 标记内容为空（begin 紧挨 end） | `INVALID` |
| 标记属性格式非法（缺 `stage=` 或 stage 不在 A0–A5） | `INVALID` |
| 记录 `hash_mode="scope"` 而文件无标记（**标记被删除**） | **`INVALID`（不回退 legacy）** |
| 记录 `hash_mode="scope"` 而标记内容被清空/截断 | **`INVALID`** |
| 记录 `hash_mode="file"` 且文件无标记 | 整文件哈希比对 + `legacy` 提示（仅此情形） |
| 无审批记录 | `MISSING`（非 INVALID） |

> 设计意图：`INVALID` = 记录/范围不可信，必须修复；`legacy` **只**适用于批准时即整文件模式的记录。**删除或破坏已批准范围的标记一律视为篡改，不得降级。**
- **规范化（r3 修订，任务书 §三.1）：仅规范化 UTF-8 BOM 与换行符**（CRLF/CR → LF）；**不删除行尾空白、不裁剪末尾换行、不改动其他任何字符**——所有有意义的原始字节进哈希。
- 规则：`A1` 覆盖需求；`A2` 覆盖设计（含数据模型/ADR）；`A3` **只**覆盖 `tasks.md` 中"任务定义"区（§2 总表 + §4 定义区），不覆盖 §3 状态、§5 日志、§6 决策、§7 阻塞；`A4` 覆盖 `verification.md` 结论区 + 追踪矩阵；`A5` 覆盖发布清单（含 Commit SHA 与交付文件哈希，见 §2.1）。

### 2.3 阶段依赖图

```text
A0 ──► A1 ──► A2 ──► A3 ──► G1 ──► 实现/G2 ──► G3 ──► G4 ──► A4 ──► 归档 ──► 版本冻结/构建/封装 ──► G5 ──► A5 ──► Release
         │      │      │
         └──────┴──────┴── 任一失效 → 下游全部标记 stale
```

`depends_on` 取值（与 §3.3 表**同一定义，已统一**）：`A1:[A0]`、`A2:[A1]`、`A3:[A1,A2]`、`A4:[A1,A2,A3]`、`A5:[]`（A5 不依赖审批阶段；其门禁依赖走 `gates_required:["G5"]`，所含变更的 A4 校验走 §2.1 清单规则 `changes[]`）。

> 本变更包（标准仓库自身）无项目 A0：其 A1 记录 `depends_on=[]` 并在 `notes` 注明"无 A0（标准仓库变更）"；项目变更一律 `A1:[A0]`。**审批阶段依赖存 `depends_on`，门禁证据依赖存 `gates_required`，两者是不同字段、不同校验逻辑（§3.3）。**

**失效传播**：若 `A1` 哈希不匹配，则 `A2/A3/A4` 一律 `stale`；`A5` 若 `depends_on` 含 `A4` 且任一变更 A4 失效 → `stale`。脚本对每个阶段输出四态：`VALID / STALE / MISSING / INVALID`。

### 2.4 `check-approval.ps1` 设计

```text
check-approval.ps1 -ChangeDir <path> [-Json] [-AllowSimulated]
  1) 读 approvals.json（不存在 → MISSING，退出码 2）
  2) 结构校验：schema、枚举、日期（含时区）、hash_mode、hex、approver 禁用词、
     simulated 时 notes 必填、A5 的 commit_sha（40 位 hex，其余阶段必须为 null）
  3) 按 hash_mode 计算哈希范围（scope→标记区域；file→整文件）并与记录比对；
     scope 模式但无/坏标记 → INVALID（不降级 legacy）；
     A5 另做交付绑定三项核对（§2.1）
  4) 传播失效，输出表格 + 退出码
  5) 附带输出"信任边界"单行提示（哈希≠身份）
退出码：0 全部有效 ｜ 1 存在 MISSING/STALE/INVALID ｜ 2 文件缺失/不可解析
```

**信任边界声明（必须出现在脚本输出与三处文档）**：

```text
注意：SHA-256 只证明"当前内容与批准时一致"，不证明批准人身份，不防伪造。
     Agent 不得写入或修改审批记录。无外部强制机制（分支保护/签名/服务端校验）。
```

### 2.5 哈希规范化规范（跨 Windows PowerShell 5.1 与 7+；Q-005 决定 + r3 修订）

**目标**：同一内容在 PS 5.1、PS 7+、不同 `core.autocrlf` 配置下产生**逐字节一致**的 SHA-256。

**红线（r3 修订，任务书 §三.1）**：规范化**仅限 UTF-8 BOM 与换行符**；不得全局删除行尾空白、不得裁剪末尾换行、不得改动其他任何字符。所有有意义的原始字符必须进哈希。

#### 规范化步骤（N1–N3，顺序固定）

| 步骤 | 动作 | 说明 |
| --- | --- | --- |
| N1 | 原始字节读入（`File.ReadAllBytes`），按 UTF-8 严格解码（容忍 BOM 并剥除） | 解码失败 → `INVALID`，不静默替换字符；**除 BOM 外不改字符** |
| N2 | 换行符统一：`\r\n` → `\n`，孤立 `\r` → `\n` | **仅此一项文本规范化**；行尾空白、末尾换行、缩进、不可见字符一律原样保留 |
| N3 | 取 UTF-8（无 BOM）字节，`SHA256.Create().ComputeHash()`，输出小写 hex | 哈希计算 |

> 代价声明：因不裁剪行尾空白，行尾空白的增删**会**使哈希变化（审批失效）——这是预期行为：内容变了就是变了。跨行尾空白差异的一致性不再由规范化保证，而由规范本身要求（仓库内容一致性由 `validate-standard.ps1` 另行检查）。

#### 跨版本实现硬规则

1. **禁止**用 `Get-Content` 读哈希输入（PS 5.1 默认 ANSI、PS 7 默认 UTF8，编码不一致）；统一走字节流。
2. **禁止**用 `Get-FileHash`（对原始字节、不做 BOM/换行规范化）；统一用 .NET `System.Security.Cryptography.SHA256`。
3. 日期/数字格式化统一 `CultureInfo.InvariantCulture`；hex 固定小写。
4. `approvals.json` **本身不参与哈希**（只读字段），两版本 JSON 序列化转义差异不影响审批判定。
5. 双版本一致性由测试断言：同一固定输入（含行尾空白、BOM、CRLF 混用样本）在 PS 5.1 与 PS 7+ 计算，结果必须相等（`VER-STD-004`）。
6. 范围提取（§2.2）在 N1–N2 之后进行，保证标记边界在不同换行配置下稳定。

## 3. 生命周期统一（修订二）

### 3.1 唯一时序（所有文件必须引用同一表述）

| 序 | 节点 | 类型 | 产出证据 |
| --- | --- | --- | --- |
| 1 | A0 立项与宪法批准 | 审批 | `approvals.json` A0 |
| 2 | A1 需求批准 | 审批 | A1 + Delta 草稿 |
| 3 | A2 技术设计批准 | 审批 | A2 + ADR |
| 4 | A3 任务定义批准 | 审批 | A3（定义区哈希） |
| 5 | G1 编码前检查 | 门禁 | `quality/reports/G1-*.md` |
| 6 | 代码实现 + G2 任务验证 | 门禁 | 任务状态 + G2 记录 |
| 7 | G3 集成与回归 | 门禁 | G3 报告 |
| 8 | G4 Spec 一致性 | 门禁 | G4 报告 |
| 9 | A4 变更验收 | 审批 | A4 + 追踪矩阵结论 |
| 10 | Delta 合并与归档 | 动作 | `specs/baseline` 更新 + `ARCHIVE.md` |
| 11 | 版本冻结/构建/测试/封装 | 动作 | 交付物清单 + 哈希 |
| 12 | G5 发布门禁 | 门禁 | G5 报告（基于冻结版本） |
| 13 | A5 版本发布审批 | 审批 | A5 |
| 14 | Release | 动作 | tag + CHANGELOG |

### 3.2 关键改动点

| 文件 | 旧 | 新 |
| --- | --- | --- |
| `README.md` §4.6 | A4="G3/G4/G5 全绿" | A4 变更验收（G3/G4），A5 版本发布（G5 之后） |
| `changes/archive-guide.md` §1 | 归档要求 A4 且引用 G5 | 归档只要求 A4 + G2/G3/G4 |
| `quality-gates/release-acceptance.md` | 要求"变更未归档"检查 | 明确 G5 只针对冻结版本，变更必须已归档 |
| `workflows/feature-development.md` §5 | A4 对应 G5 | A4 对应 G3/G4，发布走 `release.md` 的 A5 |
| `workflows/release.md` | 无 A5 | 增加 A5 节点与记录 |
| `prompts/release.md` | 无 A5 | 增加 A5 检查与 `approvals.json` 写入指引 |
| `changes/proposal-template.md` §9 | 手工表 | 指向 `approvals.json` |

### 3.3 审批依赖、失效传播与门禁职责边界（审查意见 §二.6）

#### A0–A5 审批依赖关系

| 阶段 | 内容哈希范围 | `depends_on` | 签署人 | 前置门禁 |
| --- | --- | --- | --- | --- |
| A0 立项 | `constitution.md` + `knowledge/project-overview.md` | `[]` | 项目负责人 | G0 |
| A1 需求 | `requirements.md` 需求区 + Delta Spec | `[A0]` | 项目负责人（ChatGPT 论证入 notes） | — |
| A2 设计 | `design.md` 设计区 + **本包 `adr/` 下 ADR 草稿（A2 签署前完成）** | `[A1]` | 项目负责人 + ChatGPT | — |
| A3 任务 | `tasks.md` 定义区（含关键任务表） | `[A1, A2]` | 项目负责人 | — |
| A4 变更验收 | `verification.md` 结论区 + 追踪矩阵 | `[A1, A2, A3]` | 项目负责人 | G2/G3/G4 全绿 |
| A5 版本发布 | 发布清单 `release-manifest-<version>.json`（版本 + Commit SHA + 交付文件哈希） | `[]`（门禁依赖走 `gates_required:["G5"]`）+ `commit_sha` 必填 | 项目负责人 | G5 通过；`changes[]` 中每项变更 A4 VALID 且已归档；三项绑定核对通过 |

**A2 审批对象修正（r4 §四.2/§四.3）**：

1. **本次变更无独立数据模型文件**：审批 schema 定义在 `design.md §2.1`，A2 目标**不含** `data-model.md`（若后续变更引入独立数据模型，再加入其 target）。
2. **ADR 先行**：`ADR-0003/0004/0005` 草稿作为 **A2 的设计交付物**，存于本变更包 `adr/` 目录，在 A2 签署前完成并随 `design.md` 一并审查；实施任务 T029 只负责把已批准草稿**迁入** `decisions/` 并置 `Accepted`——不得出现"A2 批准后再补 ADR 又反过来作为 A2 对象"的循环。
3. A1 目标 = `requirements.md`（A1 scope 标记区）+ `specs/standard/spec.md`（A1 scope 标记区）；A4 目标 = `verification.md` 的 A4 标记区（结论 + 追踪矩阵）；A5 目标 = 发布清单（file 模式）。各阶段标记与 hash_mode 见 §2.2 规则表。

**审批依赖 vs 门禁依赖（r4 §四.5，两种数据结构）**：

| 结构 | 字段 | 关系 | 校验逻辑 |
| --- | --- | --- | --- |
| 审批阶段依赖 | `depends_on: string[]`（如 `["A1","A2"]`） | 审批→审批 DAG | 哈希/结构失效后按 DAG 向下传播 `STALE` |
| 门禁证据依赖 | `gates_required: string[]`（如 `["G3","G4"]`） | 审批→门禁证据 | 只查对应 `quality/reports/G<n>-*.md` 是否存在且结论为通过；门禁报告失效**不**自动传播 `STALE`，而是使该审批判定为未满足前置（`MISSING`） |

二者不得混用：`depends_on` 里不得写门禁 ID，`gates_required` 里不得写审批阶段。

#### 失效传播规则（`check-approval.ps1` 实现）

1. **阶段内失效**：哈希不匹配 → 该阶段 `STALE`；结构错误/标记缺陷 → `INVALID`；无记录 → `MISSING`。
2. **向下传播**：阶段 X 失效 → 所有 `depends_on` 含 X 的阶段直接标 `STALE`（**不再重新计算哈希**，只标状态并列出原因链）。
3. **链式展示**：输出必须给出原因链，如 `A3 STALE ← A2 哈希不匹配`。
4. **A5 特殊规则**：A5 依赖 G5 + 所含变更的 A4；任一 A4 `STALE/MISSING/INVALID` → A5 `STALE`。
5. **重新批准**：旧记录移入 `history[]`（`superseded_at`/`superseded_reason`），新记录进入 `approvals[]`；传播基于当前记录。
6. **不向下失效的情形**：状态表/日志/执行证据更新（不属任何阶段哈希范围）不触发传播。

#### 门禁职责边界（G0–G5 各查什么、不查什么、谁签）

| 门禁 | 负责检查 | **不负责**（避免与审批重叠） | 产出 | 人工签署 |
| --- | --- | --- | --- | --- |
| G0 初始化 | 结构/引用/命令可用 | 不判断需求合理性 | `quality/reports/G0-*` | A0 |
| G1 编码前 | 审批有效性（调 `check-approval.ps1`）+ 需求/设计/任务完整性 + 机械一致性 | 不做语义/方案合理性裁决（那是 A1/A2/A3 签署人的事） | `G1-*` | A1/A2/A3 签署时 |
| G2 任务完成 | 单任务：编译/测试/范围/记录（`Done` 前置） | 不授予 `Verified`（授予见 §6.3） | `G2-*` | — （门禁结论） |
| G3 集成回归 | 全量测试/回归/接口一致/性能 | 不判断 Spec 语义一致性（留给 G4） | `G3-*` | — |
| G4 Spec 一致性 | 需求↔代码↔追踪矩阵机械比对 + 语义抽查 | 不重新审批需求（发现差异 → 回 A1/A2） | `G4-*` | — |
| G5 发布 | 冻结版本的全量重跑、交付物、文档、版本 | 不验收单个变更（那是 A4）、不重新 A4 | `G5-*` | A5 |

**边界原则**：门禁产出**证据**，审批产生**授权**；门禁通过不等于审批通过，审批不得跳过门禁证据。

## 4. 生成项目路径与档位（修订三）

### 4.1 映射表（初始化脚本与校验脚本共用，写入 `docs/PATH-MAP.md` 并内嵌于脚本数据）

| 标准仓库 | 标准档 | full 档 | minimal 档 |
| --- | --- | --- | --- |
| `constitution/constitution-template.md` | `constitution.md` | 同 | 同 |
| `knowledge/*-template.md` | 模板在 `templates/`，实例在 `knowledge/` | 同 | `knowledge/project-overview.md` 实例 |
| `specs/*-template.md` | `templates/*-template.md` | 同 | `templates/`（仅 requirements/design/task/verification 4 个） |
| `changes/{proposal,delta-spec}-template.md` | `templates/` | 同 | 同 |
| `changes/archive-guide.md` | `templates/archive-guide.md` | 同 | `templates/archive-guide.md` |
| `decisions/adr-template.md` | `templates/adr-template.md` | 同 | 不复制（`decisions/` 不生成） |
| `agent-rules/*.md` | `agent-rules/` | `agent-rules/` | **不复制**（内联进 AGENTS） |
| `quality-gates/*.md` | `quality/gates/` | 同 | `quality/gates/g1-lite.md`、`g2-lite.md` |
| `workflows/*.md` | 不复制 | `workflows/` | 不复制（AGENTS 内联"轻量流程"） |
| `prompts/*.md` | `.pi/prompts/`（仅 `-WithPiAdapter`） | 同 + `prompts/` 副本 | 仅 2 个（需求、实现） |
| `profiles/*.md` | 不复制 | `profiles/` | 不复制 |
| `scaffold/pi-skill/SKILL.md` | `.pi/skills/ai-sdd/SKILL.md` | 同 | 同（但仅当 `-WithPiAdapter`） |

### 4.2 Prompt 能力清单 `scaffold/prompt-manifest.json`

```json
{
  "schema": "prompt-manifest/v1",
  "prompts": [
    { "name": "requirements-analysis", "profiles": ["minimal","standard","full"], "requires": ["templates/requirements-template.md"] },
    { "name": "implementation",        "profiles": ["minimal","standard","full"], "requires": ["templates/task-template.md", "quality/gates/"] },
    { "name": "release",               "profiles": ["standard","full"],           "requires": ["quality/gates/release-acceptance.md"] },
    { "name": "verification",          "profiles": ["minimal","standard","full"], "requires": ["templates/verification-template.md"] }
  ]
}
```

- `init-project.ps1` 按 `-Profile` 过滤后复制；`requires` 中任一缺失 → 跳过该 Prompt 并在报告中列为"不适用"。
- `validate-project.ps1` 反向校验：项目内每个 Prompt 的 frontmatter `requires` 必须满足。

### 4.3 标准清单与漂移

`.ai-standard.json` 扩展：

```json
{
  "standard_version": "1.1.0",
  "standard_commit": "<sha 或 unknown>",
  "profile": "standard",
  "pi_adapter": false,
  "prompt_profile": "standard",
  "file_hashes": { "AGENTS.md": "sha256…", "constitution.md": "sha256…" },
  "generated_files": [ … ]
}
```

`validate-project.ps1`：受管文件哈希与清单比对 → `MATCH / DRIFTED / MISSING / EXTRA`，仅报告不修改。

### 4.4 离线/移动

- 生成项目**不引用**标准仓库绝对路径（脚本只在 `standard_root` 字段记录来源，供追溯）。
- 项目内所有校验脚本复制到 `scripts/`（standard/full）或内联为 `validate-project.ps1`（minimal 也复制，因为它是自包含的）。
- 测试：初始化 → 整目录移动 → 断网运行 `validate-project.ps1` 与示例测试。

### 4.5 三档能力边界（Q-004 决定：支持范围与不支持范围必须明示）

> 同一清单必须出现在：本设计、`README.md` 档位表、生成项目的 `AGENTS.md`/`AGENTS-lite`、初始化报告。

| 能力 | minimal | standard | full | 受 `-WithPiAdapter` 影响 |
| --- | --- | --- | --- | --- |
| `AGENTS.md` 入口（自包含、无悬空引用） | ✅ AGENTS-lite | ✅ | ✅ | 否 |
| `constitution.md` 项目宪法 | ✅ | ✅ | ✅ | 否 |
| `knowledge/project-overview.md` | ✅ | ✅ | ✅ | 否 |
| `specs/index.md` + `specs/baseline/` | ✅ | ✅ | ✅ | 否 |
| `changes/` + `templates/`（proposal/delta/archive-guide） | ✅ | ✅ | ✅ | 否 |
| 核心模板 requirements/design/task/verification | ✅（仅 4 个） | ✅（12 个） | ✅（12 个） | 否 |
| `decisions/` + ADR 模板 | ❌ | ✅ | ✅ | 否 |
| `knowledge/` 实例（architecture/dependencies/debt/modules/interfaces） | ❌ | ✅ | ✅ | 否 |
| `agent-rules/`（6 篇） | ❌（内联进 AGENTS-lite） | ✅ | ✅ | 否 |
| 门禁 | ✅ G1-lite/G2-lite | ✅ G0–G5 全量 | ✅ G0–G5 全量 | 否 |
| `workflows/` 6 篇 | ❌（AGENTS-lite 内联轻量流程） | ❌ | ✅ | 否 |
| `profiles/` 4 篇 | ❌ | ❌ | ✅ | 否 |
| `integrations/` | ❌ | ❌ | ✅ | 否 |
| Prompt（`.pi/prompts/`） | ✅ 仅 2 个（requirements-analysis、implementation） | ✅ 10 个 | ✅ 10 个 | **是**（无此开关则不生成 `.pi/`） |
| Pi Skill（`.pi/skills/ai-sdd/`） | ✅ | ✅ | ✅ | **是** |
| 项目内校验脚本（`validate-project.ps1` 等） | ✅ | ✅ | ✅ | 否 |
| `.ai-standard.json` 标准清单 | ✅ | ✅ | ✅ | 否 |

**minimal 明确不支持**：ADR/知识库分层、完整门禁 G3–G5、工作流文档、技术栈 profile、集成说明、10 个完整 Prompt。
**升级到 standard 的判据**：多变更并行、需要 ADR 或架构文档、需要 G3–G5 完整门禁、需要 profiles。
**Prompt 裁剪规则**：`prompt-manifest.json` 中 `profiles` 字段决定复制范围；`requires` 依赖缺失时跳过并在报告中列 `N/A`，**绝不生成指向缺失文件的 Prompt**。

## 5. 阶段权限（修订四）

### 5.1 权限矩阵（新文件 `agent-rules/stage-permissions.md`，其他文件只引用不复述）

| 阶段动作 | 需要 A1 | 需要 A2 | 需要 A3 | G1 | 允许产物 |
| --- | --- | --- | --- | --- | --- |
| 只读代码调查 | 否 | 否 | 否 | 否 | 调查报告（只读） |
| 需求澄清 | 否 | 否 | 否 | 否 | `clarification.md` 草稿 |
| 技术研究/方案对比 | 否 | 否 | 否 | 否 | 方案对比草稿（**不实施**） |
| 文档起草（需求/设计/任务草案） | 否 | 否 | 否 | 否 | Draft 状态文档 |
| **正式业务代码修改** | **是** | **是** | **是** | **是** | 代码 + 测试 |
| 原型/实验 | 授权 | 授权 | 授权 | 否（单独记录） | 独立目录/分支原型 |
| 高影响变更（接口/依赖/算法/架构） | 是 | 是 | 是 | 是 | 需先停止申请 |
| 归档/发布 | A4/A5 | — | — | G3/G4/G5 | 基线更新 / tag |

### 5.2 原型授权记录（`changes/<ID>/prototype-authorization.md`，或 `approvals.json` 的 `stage:"PROTO"` 扩展——**不引入新阶段**，用独立文件 + `notes`）

原型要求：

1. 明确范围（允许碰的目录）、时限、隔离位置（`prototype/<slug>/` 或独立分支）；
2. **禁止**被正式模块 import；**禁止**合入主线；**禁止**作为交付物；
3. 结束时要么删除、要么升级为正式变更（走 A1–A3）；
4. `validate-project.ps1` 检测 `prototype/` 下文件被正式代码引用 → 报错。

### 5.3 语义未决不默认实现（`FR-STD-032`）

- Prompt `implementation.md` 增加规则：若 Spec 未定义异常行为/默认值/边界语义，**停止**并写入 `clarification.md`，不写实现。
- `checklist-template.md` 增加一行：无 `[待确认]` 且语义未决已闭环。
- `ai-sdd` Skill 第二步改为**分阶段门禁**（只读不受阻）。

## 6. 任务状态机（修订五）

### 6.1 状态与转换

```text
Todo ──start──► InProgress ──complete──► Done ──verify──► Verified
 │                  │                      │
 │               block│                  fail│
 │                  ▼                      ▼
 │               Blocked ──resolve──► InProgress    (不通过 → 回 Done 或 InProgress，记录原因)
 │
 └──cancel──► Cancelled ◄──cancel── (任意非 Verified 状态)
```

| 状态 | 进入条件 | 退出条件 | 执行角色 | 异常处理 |
| --- | --- | --- | --- | --- |
| `Todo` | A3 通过、依赖未就绪或未开始 | 依赖全部 `Verified` 且开始执行 | Agent | 依赖缺失保持 Todo |
| `InProgress` | 依赖 `Verified`、已声明改动范围 | 实现完成、自测通过（`Done`）或阻塞 | Agent | 超时无进展 → `Blocked` |
| `Blocked` | 依赖未 `Verified`、审批缺失、环境缺失、超 15 分钟无进展 | 阻塞原因解除 | Agent 报告，负责人解阻 | 记录原因与等待方 |
| `Done` | 实现完成 + 自测通过 + 范围符合 | 通过 G2 验证 | Agent | G2 失败 → 回 `InProgress` |
| `Verified` | G2（自动化预批准门禁）或人工验收 | — | 门禁脚本/负责人；**Agent 不得自授** | 关键任务必须人工 |
| `Cancelled` | 负责人批准取消 | — | 负责人 | 需 `notes` 说明 |

**合法转换集合**（校验器用）：

```text
Todo→InProgress, Todo→Cancelled
InProgress→Blocked, InProgress→Done, InProgress→Cancelled
Blocked→InProgress, Blocked→Cancelled
Done→InProgress (G2 失败回退), Done→Verified, Done→Cancelled
Verified→ (终态，除负责人显式回退 Done)
Cancelled→ (终态)
```

### 6.2 消除 G2 矛盾

- 旧：G2 是"`InProgress` 改为 `Done` 之前"的检查，但记录区又要求"任务完成时"。
- 新：**G2 = `Done` 的进入条件**：实现 + 自测通过 → 过 G2 → 才写 `Done`；G2 报告是 `Done` 的证据。
- `Verified` 在 G2 之后由 `-VerifyTask`（自动化，非关键）或人工授予；未 `Verified` 时下游仍 `Blocked`。

### 6.3 `Verified` 授予与关键任务（Q-003 决定）

**普通任务（非关键）**：

```text
validate-change.ps1 -ChangeDir <dir> -VerifyTask T013 -TestCommand "<该任务在 tasks.md 定义区已批准的测试方法命令>" -Apply
```

执行流程与硬约束：

1. **命令必须来自定义区**：`-TestCommand` 必须与 `tasks.md` 任务定义中"测试方法"列一致（属 A3 哈希范围）；不一致 → 拒绝（退出码 2），防止 Agent 现编命令。
2. **真实执行**：必须实际运行命令（禁止只写记录）；捕获退出码、耗时、stdout/stderr 末 20 行、完整输出的 SHA-256、主机名、时间（ISO 8601 含时区）。
3. **证据留存**：写入 `tasks.md` §5 日志的 `VERIFY EVIDENCE` 块；§3 状态行记 `verified_by=gate:verify-task`、`verified_at`、证据引用。
4. **失败不降级**：退出码非 0 → 保持 `Done`，报告失败证据（退出码 3），**禁止**通过改断言/跳过用例使其通过。
5. **安全执行方式（r3 §三.3 + r4 §三.5 跨版本实现契约）**：
   - **统一入口**：`System.Diagnostics.ProcessStartInfo`，`UseShellExecute=$false`，`RedirectStandardOutput/Error=$true`；
   - **禁止** `Invoke-Expression`/`iex`、`cmd /c` 字符串拼接、`& $cmdString` 等任何 shell 二次解析/表达式求值路径；
   - 禁止在命令后追加重定向、`&&`、`|` 等组合（白名单精确匹配已阻断，双重保险）；
   - **跨版本参数传递契约**：命令串先按固定分词器拆为 argv（引号规则写死，两版本同一实现）；PS 7+ 用 `ProcessStartInfo.ArgumentList`（逐项转义，不经 shell）；PS 5.1（.NET Framework 无 `ArgumentList`）用 `ProcessStartInfo.Arguments`，按 Windows `CommandLineToArgvW` 规则对每项加引号/转义（含空格、`"`、尾反斜杠），**两版本对同一 argv 产生等效命令行**，由 `VER-STD-066` 双版本断言；
   - `FileName` 必须是无元字符的可执行路径（或 `powershell.exe`/`python` 等白名单解释器），不得含 shell 元字符。
6. **白名单精确匹配（r4 §三.7）**：`-TestCommand` 与任务定义区"测试方法"中的命令**逐字精确对应**——比较规范化 = N1–N2 + `Trim()` + 连续空白折叠为单空格（仅用于比较，不进内容哈希）；不一致、拼接、追加、替换 → 拒绝（退出码 2）。定义区命令是 A3 哈希范围的一部分，**从机制上禁止用未约束的动态命令绕过 A3**。
7. **超时与进程树终止（r4 §三.6）**：`-TimeoutSec` 默认 600，范围 (0, 3600]；超时 → 终止**整个进程树**：PS 7+ 用 `Process.Kill(entireProcessTree: $true)`；PS 5.1 无树杀 API，用固定参数 `taskkill /PID <pid> /T /F`（PID 为整数、无用户输入拼接）；终止后判失败（退出码 3，证据标 `timeout`，仍记录已采集输出与耗时）。
8. **输出处理（r4 §三.6）**：stdout/stderr 两个独立有界读取器持续排空（避免管道死锁）：
   - **存储有界**：每流只保留末 20 行且总字节 ≤ 1 MB，超出标 `truncated`（继续排空但不存储）；
   - **全量哈希**：边排空边对完整字节流做增量 SHA-256（`TransformBlock`），证据记 `output_sha256`（与存储长度无关）；
   - **死锁防护**：父子进程必须同时读两流；读取在超时判定后仍要排空至 EOF 或进程退出；
   - 工作目录固定为项目根（解析后必须仍在根内，否则拒绝）；不修改继承的环境变量，不读取 `.env`。

**关键任务（人工验收）**：

- 关键任务判定标准与清单在 **A3 批准时**写入 `tasks.md` §4.1 关键任务表（定义区，受 A3 哈希保护）；
- Agent **不得**自行增删关键标记；`-VerifyTask` 对关键任务拒绝授予，只接受 `verified_by=human:<姓名>`（由负责人手工更新状态表）；
- 关键任务的判定维度（A3 时确认）：影响公共接口/数据格式、影响核心算法正确性、影响交付打包、涉及审批/校验脚本本身。

**反自授**：`validate-change.ps1` 校验 `verified_by` 必须为 `gate:verify-task`（附证据块）或 `human:<name>`；出现 `agent`/`piagent`/`codex` 等值 → 判 `INVALID`（对应 `AC-STD-044`）。

### 6.4 恢复与幂等（`FR-STD-044`）

- 持久化：`tasks.md` §3 状态表（含 `updated_at`、`verified_by`）+ §5 日志最后 3 条事件。
- 恢复：读状态表 → `Verified/Done` 的任务跳过并输出"已存在结果，未重做"；`InProgress` → 读日志判断"最后动作"并提示继续。
- 幂等：`-RedoTask T###` 显式才重做；否则 `validate-change.ps1 -CheckIdempotence` 报"任务已完成，重复执行将被跳过"。

## 7. 示例工程（修订六）

1. **审批标注**：示例 `approvals.json` 全部 `"simulated": true`，`notes` 写"示例演示，非真实审批"；`ARCHIVE.md` 顶部加警示块。
2. **边界测试补充**：CSV 覆盖已存在文件（写两次，断言内容被替换）、`nx=3` 最小网格（表头+3 行、边界 0、可求解）、`nx=2` 仍拒绝。
3. **宪法与 CSV 版本一致性**：宪法 §6 改为"数据文件带版本字段，或在接口文档中固定格式版本（CSV 用 `csv-export/v1` 记录于 `knowledge/interfaces/csv-export.md` 并在文件首行注释可选）"；接口文档增加版本策略表。
4. **干净重跑证据**：`git worktree`/新 clone 到临时目录 → 运行全量测试 + 参考算例 + 性能命令，结果写入 `quality/reports/REVISION-v1.1.0-replay.md`；**不修改**历史 `verification.md`。
5. **性能**：新跑一条 `python -m timeit` 或脚本测 `nx=1001`，记录命令与本次数值。

## 8. 自动化门禁（修订七）

### 8.1 三个脚本

| 脚本 | 职责 | 退出码 |
| --- | --- | --- |
| `validate-project.ps1` | 结构、引用路径、必需模板、版本一致性、审批存在性、ID 唯一性、追踪完整性、受管文件漂移、Prompt 依赖 | 0 通过 / 1 有错误 / 2 用法错误 |
| `validate-change.ps1` | 变更内：FR↔AC↔VER↔T 引用、任务依赖 DAG/环、状态转换合法性、Delta 结构、审批绑定 | 同上；`-VerifyTask` 时 3=测试未通过 |
| `check-approval.ps1` | 审批记录 | 0 有效 / 1 有失效 / 2 缺失不可解析 |

**`-VerifyTask` 证据规格（Q-003）**：见 §6.3；证据块字段固定为 `command`、`exit_code`、`duration_ms`、`stdout_tail`（末 20 行）、`output_sha256`、`executed_at`、`executed_by`、`host`，缺任一字段 → 该任务 `Verified` 判 `INVALID`。

共用逻辑抽到 `scripts/lib/standard-lib.ps1`（点号引入），三脚本 + `validate-standard.ps1` + `init-project.ps1` 共用：哈希规范化、路径解析、JSON 读写、表格输出、退出码。**仍为零第三方依赖。**

### 8.2 覆盖清单（对 `FR-STD-061` 逐条映射）

| 要求 | 实现位置 |
| --- | --- |
| 项目结构 | `validate-project.ps1 -CheckStructure`（必需目录/文件清单） |
| 引用路径 | `-CheckLinks`（相对链接、`requires` 依赖） |
| 必需模板 | `-CheckTemplates` |
| 规范版本一致性 | `-CheckVersion`（`VERSION` ↔ `CHANGELOG` ↔ `.ai-standard.json` ↔ `templates/` 头部） |
| 审批与内容一致 | 调用 `check-approval.ps1` |
| 需求 ID 唯一 | `-CheckIds`（FR/NFR/AC/EDGE/VER/T 全局与变更内唯一） |
| 追踪完整性 | `-CheckTrace`（FR→AC→T→VER 无断链、无孤儿） |
| 任务依赖与环 | `validate-change.ps1 -CheckDag`（Kahn 拓扑 + 环路径） |
| 合法状态转换 | `validate-change.ps1 -CheckStates`（对照 §6.1 集合） |
| Delta 结构 | `validate-change.ps1 -CheckDelta`（ADDED/MODIFIED/REMOVED 段、ID 与 requirements 一致） |
| 生成项目可用 | `-CheckUsable`（引用可解析 + Prompt 依赖 + 清单哈希） |

**明确不做**：用关键词匹配判断"方案是否合理"；脚本输出固定声明"语义审查由 G1/G4 人工门禁负责"。

### 8.3 GitHub Actions `.github/workflows/validate-standard.yml`

```yaml
name: validate-standard
on: [push, pull_request]
permissions:
  contents: read
jobs:
  windows-ps51:            # Windows PowerShell 5.1
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - name: standard validation + init behaviour + example tests (PS 5.1)
        shell: powershell
        run: ./scripts/ci-validate.ps1 -PowerShellHost powershell
  windows-ps7:             # PowerShell 7
    runs-on: windows-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      - name: standard validation + init behaviour + example tests (PS 7)
        shell: pwsh
        run: ./scripts/ci-validate.ps1 -PowerShellHost pwsh
```

> 两个显式 job 而非矩阵：表达式写法会被本仓库的占位符校验器误判，且显式 job 更易读。

- `scripts/ci-validate.ps1`：串起 `validate-standard.ps1` → 6 组初始化 → `validate-project.ps1` → 示例全量测试。
- 不使用 secrets；`permissions: contents: read`；不上传 artifact（避免敏感文件外传）；不修改仓库设置。

## 9. 初始化健壮性（修订八）

### 9.0 方案比较（checklist §4.2 要求的备选方案）

| 项 | 方案 A（采用） | 方案 B（否决） | 方案 C（否决） |
| --- | --- | --- | --- |
| 实现方式 | 在现有 `init-project.ps1` 上加固（新增防护/预检/差异报告） | 重写新脚本 `init-project-v2.ps1` 并存 | 新写独立 `validate-init.ps1` 只做检查 |
| 理由 | 已有脚本经过验证（14 项校验含其行为测试），改动可控、迁移面小 | 双脚本并存导致行为分叉、维护双份、旧项目调用混乱 | 检查不解决写入风险；写入与检查必须同一实现才能闭环 |
| 越界写入防护 | 写前 `Resolve-Path` 校验 + 重解析点（Junction/Symlink）检测，默认拒绝，`-AllowReparsePoints` 显式放行 | 信任 `New-Item -Force` | 只事后检查已写入文件 |
| 失败处理 | 分阶段 try/catch + `failed_stage` + 已创建清单 | 单一 catch，静默部分成功 | 只返回非零码 |
| ReportPath 冲突 | 默认失败，`-ForceReport` 显式覆盖并记 `overwritten` | 静默改名（v1.0 行为） | 覆盖不提示 |

**选型结论**：A。B 引入行为分叉（违反单一事实来源）；C 不防写入。

| 项 | 设计 |
| --- | --- |
| 路径合法性 | 拒绝：盘符根、仓库内部（除 `-AllowNestedTarget`）、已存在非目录、非法字符、长度超限 |
| 越界写入 | 解析 `Get-Item` 的 `LinkType`；`Junction/Symlink` 目标在根外 → 默认拒绝；`-AllowReparsePoints` 才继续并警告；每个写入前 `Resolve-Path` 校验仍在根内 |
| 标准仓库预检 | `Assert-StandardIntegrity`：`VERSION` 格式、必需模板清单、（新增）`standard-manifest.json` 中文件哈希匹配 |
| ReportPath | 已存在 → 失败（`-ForceReport` 才覆盖，报告中记 `overwritten: true`） |
| JSON | 统一 `ConvertTo-Json -Depth 8`，禁手写字符串拼接 |
| ProjectId | 自动与显式共用 `Normalize-ProjectId`（大写、`[A-Z0-9]`、首字母、2–8 位），不一致时报错 |
| 重复初始化 | 已有文件跳过 + 报告；档位变化 → `Compare-Profile` 报告新增/缺失/不适用，不删文件 |
| 失败报告 | `try/catch` 分阶段（参数/预检/计划/写入/元数据），报告 `failed_stage`、`path`、`reason`、已完成项；部分写入 → 列出已创建文件供清理 |
| 版本混用 | `.ai-standard.json` 的 `standard_version` 与当前脚本读到的 `VERSION` 不一致 → 拒绝并提示迁移，除非 `-AllowVersionMismatch` |

## 10. 数据结构与接口

### 10.1 新增脚本接口

```powershell
# 审批校验（r4：-AllowSimulated 为演练专用；simulated 默认拒绝）
check-approval.ps1   -ChangeDir <path> [-Json] [-AllowSimulated] [-DrillMode]
#   退出码：0 全部有效 ｜ 1 存在 MISSING/STALE/INVALID/SIMULATED ｜ 2 缺失或不可解析
#   -AllowSimulated：仅演练（示例/培训）接受 simulated 记录；真实门禁禁止使用

validate-project.ps1 -ProjectRoot <path> [-CheckStructure] [-CheckLinks] [-CheckTemplates]
                      [-CheckVersion] [-CheckIds] [-CheckTrace] [-CheckUsable] [-All]
                      [-AllowLegacy] [-Json]      # -AllowLegacy：只报告 v1.0 兼容问题，不修改项目、不豁免审批缺失

validate-change.ps1  -ChangeDir <path> [-CheckDelta] [-CheckDag] [-CheckStates] [-CheckTrace] [-All] [-Json]
                      [-VerifyTask <T###>] [-TestCommand <cmd>] [-TimeoutSec <1..3600>] [-Apply]
                      [-RedoTask <T###>] [-ListTasks]
#   -VerifyTask 需同时提供 -TestCommand（与定义区逐字一致）；-Apply 才写状态；退出码 3=测试未通过
#   -RedoTask：显式重做已 Verified 任务（默认跳过并报告）

init-project.ps1     …新增 [-ForceReport] [-AllowReparsePoints] [-AllowVersionMismatch]
ci-validate.ps1      -PowerShellHost <powershell|pwsh> [-TimeoutSec <sec>]
```

### 10.2 共用库 `scripts/lib/standard-lib.ps1`

| 函数 | 语义 |
| --- | --- |
| `Get-NormalizedText` | **仅**：剥 UTF-8 BOM + 换行符统一（CRLF/CR→LF）；**不删行尾空白、不折末尾换行**（N1–N2，r3/r4 终版） |
| `Get-ContentSha256` | N1–N2 规范化后 SHA-256（小写 hex）；交付文件用 `Get-RawSha256`（原始字节，不规范化） |
| `Get-CombinedSha256` | 多 target 组合：路径排序 → `UTF8(path)+LF+hex(H_i)+LF` 流 → SHA-256（§2.2 算法） |
| `Get-ApprovalScope` | 提取 `approval-scope` 标记区域（忽略 fenced code block 内示例）；按记录 `hash_mode` 决定 scope/整文件；scope 记录无/坏标记 → 抛 `INVALID`（不回退） |
| `Test-TargetPathSafe` | 相对路径/无 `..`/无盘符/解析后在根内/非常规文件/重解析点越界 → 拒绝 |
| `Read-JsonFile` / `Write-JsonFile` | 统一编码（UTF-8 无 BOM）与序列化（`ConvertTo-Json -Depth 8`） |
| `Resolve-SafePath` | 拒绝越界与危险路径 |
| `Resolve-ReparsePoint` | 检测 Junction/Symlink（含目标位置判定） |
| `Invoke-ApprovedCommand` | 白名单精确匹配 + 跨版本参数传递 + 超时树杀 + 有界采集 + 增量全量哈希（§6.3 第 5–8 条） |
| `New-ExitResult` | 统一 `{code, errors, warnings, summary}` |
| `Format-ResultTable` | 表格输出（控制台/JSON 双模式） |

## 11. 异常处理与降级

| 场景 | 处理 |
| --- | --- |
| 脚本参数错误 | 退出码 2 + 用法提示 |
| JSON 损坏 | 退出码 2 + 行号/解析错误摘要 |
| 哈希不可计算（文件缺失） | 该阶段 `MISSING`，不抛异常 |
| CI 中 PowerShell 5.1 缺 `ConvertFrom-Json` 深度问题 | 限制深度 ≤ 8；超出时报错而非静默截断 |
| 初始化中途失败 | 报告阶段 + 已创建清单，退出码 1 |
| 示例测试在 runner 上失败 | CI 红灯；**不**跳过或放宽断言 |

## 12. 性能设计

| 项 | 目标 | 手段 |
| --- | --- | --- |
| 标准仓库全量校验（含 6 次初始化） | ≤ 180 s/版本 | 初始化用最小+标准+full 各 1 次 + Pi 开关 2 次；并行度 1（PS 5.1 限制） |
| 单次 `validate-project` | ≤ 15 s | 只读文件、单遍扫描 |
| 示例测试 | ≤ 10 s | 现有 25+ 用例 |

测量：`Measure-Command` 包裹，输出写入 `quality/reports/`。

## 13. 测试方案

| 层级 | 内容 | 用例（实际编号集合，不使用区间简写） |
| --- | --- | --- |
| 单元（脚本函数） | 哈希规范化、范围提取、组合哈希、路径安全 | `VER-STD-001`、`002`、`003`、`004`、`066`、`076`、`077`、`078` |
| 审批校验行为 | 正常/缺失/结构错/失效传播/标记篡改/A5 绑定/simulated | `VER-STD-005`、`006`、`007`、`008`、`068`、`069`、`071`–`075`、`079` |
| 文档与生命周期 | 时序一致性、门禁边界、权限矩阵、状态机 | `VER-STD-009`、`010`、`011`、`012`、`013`、`014`、`015` |
| VerifyTask 与状态 | 授予/拒绝/恢复/超时/白名单 | `VER-STD-016`–`019`、`070` |
| 行为（正向） | 三档初始化、Pi 开关、移动离线、v1.0 兼容 | `VER-STD-020`–`031` |
| 校验脚本负向 | ID/追踪/环/状态/Delta/漂移/语义声明 | `VER-STD-040`–`048` |
| 初始化负向 | 危险路径/预检/ReportPath/ProjectId/换档/Unicode/失败报告 | `VER-STD-050`–`059` |
| 示例 | 模拟审批/边界测试/干净重跑 | `VER-STD-060`、`061`、`062` |
| CI 与性能 | workflow、双环境、计时 | `VER-STD-063`、`064`、`065`、`067` |

测试组织：`tests/standard/`（PowerShell，自研轻量断言 `Assert-StdEqual` 等，不引 Pester）。

## 14. 安全性 / 健壮性

- 脚本不执行网络请求；不读 `.env`；不打印凭据。
- 路径处理防目录穿越与 reparse point 越界。
- CI `permissions: contents: read`，无 secrets。
- `approvals.json` 校验拒绝 `approver` 为 Agent 名称（防止自批）。

## 15. 依赖关系

无第三方依赖。仅 PowerShell 内置 cmdlet、.NET（`System.Security.Cryptography`、`System.Text`）、Git（可选，读 commit）、Python（示例测试，仅 CI 与本机已存在）。

## 16. 风险

| 风险 | 影响 | 缓解 |
| --- | --- | --- |
| 模板破坏性变更导致旧项目红 | 用户升级即报错 | `-AllowLegacy` + 迁移文档 + 只报告不修改 |
| 人工手写 JSON 易错 | 审批被误判 | 错误信息带字段/行号 + example 文件 + 校验脚本 |
| CI runner 差异 | 假红灯 | 双版本矩阵 + 固定 Python 版本 |
| 哈希范围标记被误删 | `INVALID`（scope 记录），不回退（r4 终版） | 演练/迁移需显式 `-AllowSimulated` 或重建记录，不得静默降级 |
| 状态机文档与校验器不一致 | 规则失效 | 单一来源（`specs/task-template.md` §3 状态表），校验器读同一份规范定义的硬编码集合 + 文档一致性检查 |

<!-- approval-scope:end stage=A2 -->

## 17. 设计变更记录

| 日期 | 变更 | 原因 |
| --- | --- | --- |
| 2026-12-12 | 初稿 | 依 `requirements.md` 草案 |
| 2026-12-13 | r2：§2.1 Schema 版本策略；§2.2 标记缺陷判定表；新增 §2.5 跨 PS 哈希规范化（当时 N1–N5，r3 已收窄为 N1–N3）；新增 §3.3 审批依赖/失效传播/门禁职责边界；新增 §4.5 三档能力边界；新增 §6.3 Verified 授予与关键任务、原 6.3 顺延为 6.4；§8.1 证据规格；新增 §9.0 方案比较 | 第二轮审查（Q-001..Q-005 决定 + 审查意见 §二.1/2/6/7） |
| 2026-12-13 | r3：§2.1 增 `hash_mode`/`commit_sha` 字段与 A5 三项绑定核对；§2.2 删除/破坏标记一律 INVALID（按 hash_mode 区分 legacy）；§2.5 规范化收窄为仅 BOM+换行符（N1–N3，不删行尾空白/末尾换行）；§3.3 A5 行改绑发布清单；§6.3 增安全执行五条（直接启动/白名单精确匹配/超时/输出上限/工作目录） | 第三轮审查决定（§三.1/2/3/4） |
| 2026-12-13 | r4：§2.1 增 `gates_required`、simulated 默认拒绝、release-manifest Schema（原始字节哈希、changes[] A4 核验）；§2.2 增阶段 hash_mode 规则、fence 忽略、多 target 组合算法、target 路径安全；§2.3 与 §3.3 依赖定义统一（A1:[A0]）；§3.3 增 A2 对象修正（无 data-model、ADR 先行）与两种依赖结构；§6.3 增跨版本进程契约（参数传递/树杀/有界采集/增量哈希）；§10.1 补齐真实参数；§10.2 清理旧规范化定义；§13 改为显式编号集合 | 第四轮审查（r4 §一–§七） |

## 18. 审批（A2）

审批记录在 `approvals.json`（当前未批准）。本文件不手工维护签字表。
