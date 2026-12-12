# Delta Spec：`[能力名称]`（本次变更）

> 路径：`changes/<CHG-ID>/specs/<capability>/spec.md`
> 变更：`CHG-YYYYMMDD-NNN-<slug>` ｜ 基线：`specs/baseline/<capability>/spec.md`
> 状态：`Draft`
>
> **只写变化，不复制基线全文。** 格式与基线一致：Requirement + Scenario，使用 RFC 2119 关键字。
> 归档时按段落类型合并进基线（见 `changes/archive-guide.md`）。

---

## Purpose（仅当本能力是全新的）

`[待填写: 新能力存在的理由，一段话。若能力已存在，删除本节]`

---

## ADDED Requirements

### Requirement: `[需求名称]`（`FR-[CAP]-###`）

系统 **MUST** `[待填写: 行为描述，不含实现]`。

**验收标准**：`AC-[CAP]-###`

#### Scenario: `[场景名]`

- **GIVEN** `[前置状态]`
- **WHEN** `[触发动作]`
- **THEN** `[可观察结果]`
- **AND** `[附加断言]`

#### Scenario: `[边界场景名]`

- **GIVEN** `[边界输入]`
- **WHEN** `[触发动作]`
- **THEN** `[期望行为]`

### Requirement: `[需求名称]`（`NFR-[CAP]-###`）

系统 **MUST** `[待填写: 性能/精度/兼容性要求]`。

#### Scenario: `[度量场景]`

- **GIVEN** `[测量环境与规模]`
- **WHEN** `[运行基准]`
- **THEN** `[指标满足目标值]`

---

## MODIFIED Requirements

### Requirement: `[既有需求名称]`（`FR-[CAP]-###`）

**变更前**：`[待填写: 原行为的准确摘要，便于评审对比]`

**变更后**：系统 **MUST** `[待填写: 新行为]`

**变更原因**：`[待填写: 一句话，与 proposal.md 的 Why 呼应]`

**兼容性**：`[兼容 / 破坏性变更 + 迁移方式]`

#### Scenario: `[场景名]`

- **GIVEN** `[前置状态]`
- **WHEN** `[触发动作]`
- **THEN** `[新结果]`

> 归档时本段**整体替换**基线中同 ID 的 Requirement（含其全部 Scenario）。

---

## REMOVED Requirements

### Requirement: `[被删除需求名称]`（`FR-[CAP]-###`）

**删除理由**：`[待填写: 为什么不再需要]`

**替代方案**：`[无 / 由 FR-[CAP]-### 替代 / 用户改用 X]`

**迁移要求**：`[待填写: 旧用户/旧数据如何过渡]`

> 归档时从基线中删除该 Requirement。若删除后能力无剩余需求，则基线文件随之删除并在 `specs/index.md` 标注能力退役。

---

## 变更影响摘要

| 类型 | 数量 | 需求 ID |
| --- | --- | --- |
| ADDED | `[待填写]` | `FR-[CAP]-###` |
| MODIFIED | `[待填写]` | `FR-[CAP]-###` |
| REMOVED | `[待填写]` | `FR-[CAP]-###` |

## 与既有能力的交叉影响

| 其他能力 | 影响 | 是否需同步变更 |
| --- | --- | --- |
| `[capability]` | `[待填写]` | `[是/否]` |

## 归档前检查

- [ ] 每条 Requirement 有 ID 与至少一个 Scenario
- [ ] MODIFIED 段落包含"变更前/变更后/原因"
- [ ] REMOVED 段落包含理由与迁移方式
- [ ] 同一 ID 在本次 Delta 中只出现一次
- [ ] Delta 中的 ID 与 `requirements.md` 一致
- [ ] 已评审并批准（A1/A2）
