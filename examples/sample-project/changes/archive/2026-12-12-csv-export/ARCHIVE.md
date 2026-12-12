# 归档记录

| 项 | 内容 |
| --- | --- |
| 变更 ID | `CHG-20261212-002-csv-export` |
| 类型 | feature |
| 立项日期 | 2026-12-12 |
| 归档日期 | 2026-12-12 |
| 验证结论 | 全部通过 |
| 交付版本 | v0.2.0 |
| 合并到基线 | `specs/baseline/heat/spec.md`（新增 FR-HEAT-005、FR-HEAT-006） |
| 关联 ADR | 无 |
| 新增技术债 | 无 |
| 归档人 | Piagent |

## 结果摘要

为 CLI 增加 `--csv PATH`：输出表头 `x,u` 与逐节点数据（科学计数 8 位有效数字），
写入失败返回退出码 4 并输出诊断。新增 4 个测试，全量 25 个用例通过；
既有摘要输出、退出码 0/2/3、求解数值均无变化。

## 归档时执行的操作

1. Delta（2 条 ADDED）追加到 `specs/baseline/heat/spec.md`；
2. 新增 `knowledge/interfaces/csv-export.md`；更新模块文档与接口文档；
3. 更新 `specs/index.md`（12 条需求）；
4. 更新 `CHANGELOG.md`（v0.2.0）与 `VERSION`；
5. 本目录移动至 `changes/archive/`；
6. 重跑全量测试（25 通过）。
