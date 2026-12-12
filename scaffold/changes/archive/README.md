# 归档目录（changes/archive/）

> 只增不删。每个已归档变更一个目录：`YYYY-MM-DD-<slug>/`。

## 目录结构

```text
archive/
└── 2026-12-15-csv-export/
    ├── ARCHIVE.md          # 归档记录（模板见下）
    ├── proposal.md
    ├── requirements.md
    ├── design.md
    ├── tasks.md
    ├── verification.md
    └── specs/<capability>/spec.md
```

## ARCHIVE.md 模板

```markdown
# 归档记录

| 项 | 内容 |
| --- | --- |
| 变更 ID | CHG-YYYYMMDD-NNN-<slug> |
| 类型 | feature / bugfix / refactor / technical-route |
| 立项日期 | YYYY-MM-DD |
| 归档日期 | YYYY-MM-DD |
| 验证结论 | 全部通过 / 有条件通过 |
| 交付版本 | vX.Y.Z |
| 合并到基线 | specs/baseline/<capability>/spec.md |
| 关联 ADR | ADR-#### / 无 |
| 新增技术债 | DEBT-### / 无 |
| 归档人 | [待填写] |

## 结果摘要

3–5 句话：做了什么、达到什么指标、留下什么。
```

## 规则

1. 归档 = 合并 Delta → 更新索引/知识库/ADR/债务/CHANGELOG → 移动目录 → 写 ARCHIVE.md。
2. 归档后重跑全量测试，确认文档合并未引入不一致。
3. 归档目录不修改（除补充 ARCHIVE.md 说明）。
