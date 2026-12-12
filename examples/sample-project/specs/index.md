# 能力基线与追踪索引：Heat1D Sample

> 最后更新：2026-12-12
> 事实来源：`specs/baseline/<capability>/spec.md` 是系统**当前**能力的唯一事实来源。

---

## 1. 能力清单

| 能力代码 | 名称 | 基线文件 | 需求数 | 最后一次变更 | 状态 |
| --- | --- | --- | --- | --- | --- |
| `HEAT` | 一维热传导求解 | `baseline/heat/spec.md` | 12 | `CHG-20261212-002-csv-export` | Active |

## 2. 需求总表（追踪矩阵主表）

| 需求 ID | 简要描述 | 状态 | 设计 | 任务 | 验证 |
| --- | --- | --- | --- | --- | --- |
| `FR-HEAT-001` | 求解一维瞬态热传导 | Verified | 001 §3.1、§6 | 001/T001–T002 | `VER-HEAT-001` |
| `FR-HEAT-002` | 稳定性保护 | Verified | 001 §12.5 | 001/T003 | `VER-HEAT-002` |
| `FR-HEAT-003` | 命令行摘要输出 | Verified | 001 §11 | 001/T006 | `VER-HEAT-006` |
| `FR-HEAT-004` | 边界与初始分布 | Verified | 001 §5、§8 | 001/T004 | `VER-HEAT-003`、`004` |
| `FR-HEAT-005` | CSV 导出 | Verified | 002 §3、§6 | 002/T001 | `VER-HEAT-008` |
| `FR-HEAT-006` | 写入失败退出码 4 | Verified | 002 §7 | 002/T002 | `VER-HEAT-008` |
| `NFR-HEAT-001` | L2 误差 ≤ 1e-3 | Verified | 001 §12.6 | 001/T005 | `VER-HEAT-001` |
| `NFR-HEAT-002` | nx=1001 ≤ 2 s | Verified | 001 §9 | 001/T007 | `VER-HEAT-007` |
| `NFR-HEAT-003` | 确定性 | Verified | 001 §4 | 001/T002 | `VER-HEAT-005` |
| `NFR-HEAT-004` | 错误可见性 | Verified | 001 §8 | 001/T004 | `VER-HEAT-004` |
| `NFR-HEAT-005` | 既有 CLI 行为不变 | Verified | 002 §9 | 002/T003 | `VER-HEAT-006` |
| `NFR-HEAT-006` | UTF-8/LF | Verified | 002 §6 | 002/T001 | `VER-HEAT-008` |

> 设计/任务列中的 `001`/`002` 指归档变更 `2026-12-12-heat1d-solver` / `2026-12-12-csv-export`。

## 3. 进行中的变更

| 变更 | 状态 | 当前门禁 | 负责人 | 更新日期 |
| --- | --- | --- | --- | --- |
| （无） | — | — | — | 2026-12-12 |

## 4. 已退役能力

| 能力 | 退役日期 | 原因 | 归档变更 |
| --- | --- | --- | --- |
| （无） | — | — | — |

## 5. 变更历史

| 变更 | 类型 | 归档日期 | 版本 | 归档目录 |
| --- | --- | --- | --- | --- |
| `CHG-20261212-001-heat1d-solver` | feature | 2026-12-12 | v0.1.0 | `changes/archive/2026-12-12-heat1d-solver/` |
| `CHG-20261212-002-csv-export` | feature | 2026-12-12 | v0.2.0 | `changes/archive/2026-12-12-csv-export/` |

## 6. 维护规则

1. 新能力：Delta 写 `## Purpose` + ADDED，归档时创建基线文件。
2. 修改能力：Delta 用 `## MODIFIED Requirements`（含变更前/后），归档时整体替换。
3. 删除能力：Delta 用 `## REMOVED Requirements`；需求清零则标记 `Retired`。
4. 需求 ID 只增不改号；废弃用 `Deprecated`。
5. 每次归档后更新本文件第 1/2/3/5 节。
