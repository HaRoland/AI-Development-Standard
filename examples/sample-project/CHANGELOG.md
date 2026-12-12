# 更新日志 — Heat1D Sample

格式：版本 + 日期 + 分类（Added / Changed / Fixed / Removed / Docs），每条带需求 ID。

---

## [0.2.0] - 2026-12-12

### Added

- `--csv PATH`：导出节点坐标与温度为 CSV（表头 `x,u`，科学计数 8 位有效数字）（`FR-HEAT-005`）。
- 写入失败返回退出码 4 并输出诊断（`FR-HEAT-006`）。
- `knowledge/interfaces/csv-export.md`：CSV 格式契约。

### Changed

- `VERSION` 与 `heat1d.__version__` 更新为 0.2.0。
- 全量测试 21 → 25（新增 4 个 CSV 用例）。

### Docs

- `specs/baseline/heat/spec.md` 合并 FR-HEAT-005/006。
- `specs/index.md` 更新为 12 条需求（6 FR + 6 NFR）。
- 变更归档至 `changes/archive/2026-12-12-csv-export/`。

### 兼容性

- 不带 `--csv` 时行为不变；退出码 0/2/3 含义不变。

---

## [0.1.0] - 2026-12-12

### Added

- 一维瞬态热传导 FTCS 求解（`FR-HEAT-001`）。
- 稳定性保护：`max_stable_dt`、`stability_ratio`、越界拒绝（`FR-HEAT-002`）。
- 命令行摘要输出（`FR-HEAT-003`）。
- Dirichlet 边界与自定义初始分布（`FR-HEAT-004`）。
- 解析解与 L2 误差工具（`NFR-HEAT-001`）。
- 21 个测试；性能实测 nx=1001 → 0.0052 s。
- ADR-0001（FTCS）、ADR-0002（仅标准库）。

### Docs

- 项目宪法、知识库、能力基线、门禁记录、归档变更。

### 已知限制

- 仅零值 Dirichlet 边界；
- 正弦模态验证不覆盖任意初值的空间收敛性（`DEBT-002`）；
- 未在原生 Windows 验证（`DEBT-003`）。
