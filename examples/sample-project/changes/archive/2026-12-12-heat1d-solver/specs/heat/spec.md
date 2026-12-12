# Delta Spec：heat（本次变更）

> 路径：`changes/CHG-20261212-001-heat1d-solver/specs/heat/spec.md`
> 变更：`CHG-20261212-001-heat1d-solver` ｜ 基线：不存在（新能力）

## Purpose

提供一维瞬态热传导的数值求解能力：给定网格与物性参数，得到终止时刻的温度分布，
并能用解析解与稳定性条件判定结果是否可信。

---

## ADDED Requirements

### Requirement: 求解一维瞬态热传导（FR-HEAT-001）

系统 **MUST** 依据节点数、区域长度、热扩散系数与终止时间，求解一维热传导方程，
并返回各节点位置与温度、实际时间步长、步数、稳定性比值与实际终止时刻。

#### Scenario: 默认参数求解（AC-HEAT-001）

- **GIVEN** 节点数 101、长度 1.0、扩散系数 1e-3、终止时间 0.05
- **WHEN** 调用求解
- **THEN** 返回 101 个节点温度
- **AND** 稳定性比值不超过 0.5
- **AND** 所有温度值均为有限值

### Requirement: 稳定性保护（FR-HEAT-002）

当时间步长使稳定性比值超过 0.5 时，系统 **MUST** 拒绝求解，并提供包含比值、
步长与空间步长的错误信息；系统 **MUST** 能给出满足稳定条件的最大步长。

#### Scenario: 超出稳定极限（AC-HEAT-002）

- **GIVEN** 空间步长 0.01、扩散系数 1e-3、时间步长 0.06（比值 0.6）
- **WHEN** 调用求解
- **THEN** 抛出不稳定错误
- **AND** 错误信息包含 `r=0.600000` 与上限 0.5

#### Scenario: 自动步长（AC-HEAT-001）

- **GIVEN** 安全系数 0.9
- **WHEN** 不指定时间步长
- **THEN** 实际稳定性比值不大于 0.5 且大于 0

### Requirement: 命令行摘要输出（FR-HEAT-003）

系统 **MUST** 提供命令行入口，输出参数、时间步长、步数、稳定性比值、峰值温度
与对解析解的 L2 误差；参数非法时 **MUST** 以非零退出码结束并向 stderr 输出诊断。

#### Scenario: 默认运行（AC-HEAT-003）

- **GIVEN** 无参数
- **WHEN** 运行命令行
- **THEN** stdout 含 `nx=`、`dt=`、`nsteps=`、`u_max=`、`l2_error=`
- **AND** 退出码为 0

#### Scenario: 参数非法

- **GIVEN** 节点数 2
- **WHEN** 运行命令行
- **THEN** 退出码为 2
- **AND** stderr 含"参数错误"

### Requirement: 边界与初始分布（FR-HEAT-004）

系统 **MUST** 对零值 Dirichlet 边界保持首末节点温度为 0，
并 **MUST** 接受长度与节点数一致的自定义初始分布，长度不符时拒绝。

#### Scenario: 边界保持为零（AC-HEAT-005）

- **GIVEN** 任意有限初始分布
- **WHEN** 求解
- **THEN** 首末节点温度精确等于 0.0

#### Scenario: 初始分布长度不符

- **GIVEN** 节点数 10、初始分布长度 5
- **WHEN** 调用求解
- **THEN** 抛出参数错误

---

### Requirement: 精度（NFR-HEAT-001）

正弦模态算例（节点数 101、终止时间 0.05）的 L2 误差 **MUST** 不大于 1e-3。

#### Scenario: 与解析解比较（AC-HEAT-004）

- **GIVEN** 正弦初始分布与零值边界
- **WHEN** 在终止时刻与解析解比较
- **THEN** L2 误差 ≤ 1e-3

### Requirement: 性能（NFR-HEAT-002）

节点数 1001、终止时间 0.05 的单次求解 **MUST** 在 2 秒内完成（同机单次测量）。

#### Scenario: 性能基准

- **GIVEN** 节点数 1001、终止时间 0.05
- **WHEN** 单次求解
- **THEN** 耗时 ≤ 2 秒

### Requirement: 确定性与错误可见性（NFR-HEAT-003 / NFR-HEAT-004）

相同输入的结果 **MUST** 逐值一致；非法参数与非有限结果 **MUST** 被显式拒绝，
不得静默返回部分结果。

#### Scenario: 可复现

- **GIVEN** 相同参数
- **WHEN** 连续求解两次
- **THEN** 两次温度元组完全相等

#### Scenario: 非有限值

- **GIVEN** 初始分布含非有限值
- **WHEN** 求解
- **THEN** 抛出不稳定错误（不得返回含 NaN 的结果）

---

## 变更影响摘要

| 类型 | 数量 | 需求 ID |
| --- | --- | --- |
| ADDED | 8 | FR-HEAT-001..004、NFR-HEAT-001..004 |
| MODIFIED | 0 | — |
| REMOVED | 0 | — |

## 与既有能力的交叉影响

| 其他能力 | 影响 | 是否需同步变更 |
| --- | --- | --- |
| 无（首次交付） | — | 否 |

## 归档前检查

- [x] 每条 Requirement 有 ID 与至少一个 Scenario
- [x] 无 MODIFIED / REMOVED 段落（新能力）
- [x] 同一 ID 只出现一次
- [x] 与 `requirements.md` 的 ID 一致
- [x] 已评审并批准（A1/A2）
