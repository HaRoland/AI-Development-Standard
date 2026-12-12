# 架构决策记录索引（decisions/）

> 只记录"重要且不易回退"的决策。模板：`templates/adr-template.md`。

## 索引

| ADR | 标题 | 状态 | 日期 | 影响范围 |
| --- | --- | --- | --- | --- |
| `ADR-0001` | 采用 FTCS 显式格式求解一维热传导 | `Accepted` | 2026-12-12 | `src/heat1d/solver.py`、`Solution.ratio` |
| `ADR-0002` | 仅使用 Python 标准库 | `Accepted` | 2026-12-12 | 依赖清单、性能边界 |

## 编号

- 格式：`ADR-NNNN-<slug>.md`，从 `0001` 起，只增不复用。
- 撤销：保留原文并标记 `Superseded by ADR-00xx`；不删除文件。

## 必须写 ADR 的情况

算法/模型/求解器选择、架构与分层、公共接口约定、依赖引入或替换、持久化格式、性能目标与测量方法、并发模型、安全策略。

## 状态流转

```text
Proposed → Accepted → (Superseded | Deprecated)
Proposed → Rejected
```

## 规则

1. 背景写事实（数据、路径、现象），不写观点。
2. 至少两个备选（含"保持现状/自己实现"）。
3. 写清影响范围与回退方式。
4. 批准后才改为 `Accepted`。
