# 归档记录

| 项 | 内容 |
| --- | --- |
| 变更 ID | `CHG-20261212-001-heat1d-solver` |
| 类型 | feature |
| 立项日期 | 2026-12-12 |
| 归档日期 | 2026-12-12 |
| 验证结论 | 全部通过 |
| 交付版本 | v0.1.0 |
| 合并到基线 | `specs/baseline/heat/spec.md` |
| 关联 ADR | `ADR-0001`、`ADR-0002` |
| 新增技术债 | `DEBT-001`、`DEBT-002`、`DEBT-003`、`DEBT-004` |
| 归档人 | Piagent |

## 结果摘要

实现了一维瞬态热传导 FTCS 求解器，包含稳定性保护、Dirichlet 边界处理、
命令行摘要输出与解析解误差度量。正弦模态算例 L2 误差 1.43e-08（目标 ≤ 1e-3），
nx=1001 单次耗时 0.0052 s（目标 ≤ 2 s）。21 个测试全部通过。

过程中发现并修正一处设计缺陷（给定 dt 时按 t_end 重算会绕过稳定性检查），
已通过 A2 补充审批并同步设计文档。空间收敛阶验证留作 `DEBT-002`。

## 归档时执行的操作

1. Delta（`specs/heat/spec.md` 的 8 条 ADDED）→ 合并为 `specs/baseline/heat/spec.md`；
2. 更新 `specs/index.md`（能力清单、需求总表、变更看板）；
3. 更新 `knowledge/`（overview、architecture、modules、interfaces、dependencies、technical-debt）；
4. 更新 `decisions/index.md`（ADR-0001/0002 为 Accepted）；
5. 更新 `CHANGELOG.md`（v0.1.0）；
6. 本目录移动至 `changes/archive/`；
7. 重跑全量测试（21 通过）确认合并后无不一致。
