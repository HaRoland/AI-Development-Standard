# 变更目录（changes/）

> 进行中的变更放这里；已完成的移入 `archive/`。
> 模板来自标准仓库 `templates/`（proposal / requirements / clarification / design / data-model / task / verification / delta-spec）。

## 结构

```text
changes/
└── CHG-YYYYMMDD-NNN-<slug>/
    ├── proposal.md
    ├── requirements.md
    ├── clarification.md
    ├── design.md
    ├── data-model.md
    ├── checklist.md
    ├── tasks.md
    ├── verification.md
    └── specs/<capability>/spec.md      # Delta Spec
```

## 命名

- 变更：`CHG-YYYYMMDD-NNN-<slug>`（立项日期 + 当日序号 + 小写短名）
- 归档：`archive/YYYY-MM-DD-<slug>`（归档日期）

## 最小产物集

| 类型 | 必需 |
| --- | --- |
| feature | proposal + requirements + design + tasks + verification + delta spec |
| bugfix | proposal + tasks + verification（行为变化时加 delta spec） |
| refactor | proposal + design + tasks + verification（含行为基线） |
| technical-route | proposal + design + ADR + tasks + verification |

## 规则

1. 一个变更一个目标；不相关的事另立变更。
2. 不得直接修改 `specs/baseline/`。
3. 变更必须自包含，不依赖其他未归档变更。
4. 未归档变更不得被描述为"已完成"。
5. 归档前必须通过 G2/G3/G4 并有 A4 签署。
