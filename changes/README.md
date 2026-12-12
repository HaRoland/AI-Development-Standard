# 变更管理（changes/）目录规则

> `changes/` 保存**进行中**的变更；`changes/archive/` 保存**已完成**的变更。
> 基线 Spec 在 `specs/baseline/`，只能通过归档合并修改。

---

## 1. 目录布局

```text
changes/
├── CHG-20261212-001-heat1d-solver/      # 进行中
│   ├── proposal.md
│   ├── requirements.md
│   ├── clarification.md
│   ├── design.md
│   ├── data-model.md
│   ├── tasks.md
│   ├── verification.md
│   └── specs/
│       └── heat/
│           └── spec.md                  # Delta Spec
└── archive/
    ├── 2026-12-12-heat1d-solver/
    │   ├── ARCHIVE.md
    │   └── （原变更全部文件）
    └── 2026-12-15-csv-export/
        └── ...
```

## 2. 命名

```text
CHG-YYYYMMDD-NNN-<slug>
```

- `YYYYMMDD`：立项日期；
- `NNN`：当日序号，从 `001` 起；
- `<slug>`：小写英文短横线，3–5 个词。

归档目录名：`YYYY-MM-DD-<slug>`（归档日期 + 去序号短名）。

## 3. 变更类型与最小产物集

| 类型 | 说明 | 最小产物 |
| --- | --- | --- |
| `feature` | 新能力或能力增强 | proposal + requirements + design + tasks + verification + delta spec |
| `bugfix` | 修复缺陷 | proposal + tasks + verification（+ delta spec，若行为变化） |
| `refactor` | 不改外部行为 | proposal + design + tasks + verification（含行为基线证据） |
| `technical-route` | 算法/架构/依赖路线变更 | proposal（含量化证据）+ design + ADR + tasks + verification |

小项目可裁剪 `clarification.md` / `data-model.md`，但需求、设计、任务、验证四件不可省。

## 4. 并行变更

- 允许多个变更同时进行，但**不得同时修改同一能力的同一条需求**。
- 若两条变更修改同一需求，后立项者必须等待前者归档，或在提案中说明合并策略。
- 每个变更必须自包含：不依赖另一个未归档变更的文件内容。

## 5. 状态与看板

`proposal.md` 头部的状态字段即变更状态。建议在 `specs/index.md` 或项目 README 维护一张看板：

| 变更 | 状态 | 当前门禁 | 负责人 | 更新日期 |
| --- | --- | --- | --- | --- |
| `CHG-...` | `InProgress` | G2 | `[待填写]` | `YYYY-MM-DD` |

## 6. 禁止事项

- 在 `changes/` 下直接改 `specs/baseline/`；
- 变更未归档就被下次变更引用为"已完成"；
- 删除未归档的变更目录（应标记 `Rejected` 并保留）；
- 一个变更同时承担多个不相关目标。
