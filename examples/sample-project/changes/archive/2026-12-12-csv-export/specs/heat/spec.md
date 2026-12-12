# Delta Spec：heat（CSV 导出）

> 路径：`changes/CHG-20261212-002-csv-export/specs/heat/spec.md`
> 变更：`CHG-20261212-002-csv-export` ｜ 基线：`specs/baseline/heat/spec.md`

## ADDED Requirements

### Requirement: 导出节点数据到 CSV（FR-HEAT-005）

系统 **MUST** 在指定 `--csv PATH` 时，把节点坐标与温度写入该文件：
首行为表头 `x,u`，随后每行一个节点，顺序与坐标递增一致，数值使用科学计数法。

#### Scenario: 导出全部节点（AC-HEAT-006）

- **GIVEN** 节点数 11 与目标文件路径
- **WHEN** 运行命令行并带 `--csv`
- **THEN** 文件共 12 行（表头 + 11 节点）
- **AND** 首行为 `x,u`
- **AND** 首末行温度均为 `0.00000000e+00`

#### Scenario: 坐标递增（AC-HEAT-007）

- **GIVEN** 节点数 21、长度 2.0
- **WHEN** 读取导出文件第一列
- **THEN** 数值从 0.0 单调递增到 2.0

### Requirement: 写入失败的可诊断行为（FR-HEAT-006）

文件写入失败时，系统 **MUST** 以退出码 4 结束，并向 stderr 输出包含路径与原因的诊断；
已输出到 stdout 的摘要 **MUST** 保持原样（不回滚、不重复）。

#### Scenario: 目录不存在（AC-HEAT-008）

- **GIVEN** 目标目录不存在
- **WHEN** 运行命令行并带 `--csv`
- **THEN** 退出码为 4
- **AND** stderr 含"写入失败"与具体原因

## 变更影响摘要

| 类型 | 数量 | 需求 ID |
| --- | --- | --- |
| ADDED | 2 | FR-HEAT-005、FR-HEAT-006 |
| MODIFIED | 0 | — |
| REMOVED | 0 | — |

## 与既有能力的交叉影响

| 其他能力 | 影响 | 同步变更 |
| --- | --- | --- |
| `heat`（求解/CLI 摘要） | 无行为变化 | 否 |

## 归档前检查

- [x] 每条 Requirement 有 ID 与 Scenario
- [x] 与 `requirements.md` ID 一致
- [x] 无重复 ID
- [x] A1/A2 已批准
