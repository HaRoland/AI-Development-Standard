# 决策记录（decisions/）使用规则

> ADR（Architecture Decision Record）解决一个问题：**三个月后还有人知道"为什么这么做"吗？**
> 只记录"重要且不易回退"的决策。日常实现细节不写 ADR。

---

## 1. 什么时候必须写 ADR

| 必须写 | 例子 |
| --- | --- |
| 算法 / 数学模型 / 求解器选择 | 显式差分 vs 隐式；Euler vs RK4 |
| 架构风格与分层边界 | 是否引入插件层；是否拆分服务 |
| 公共接口约定 | 错误处理策略、异步模型 |
| 第三方依赖引入或替换 | 引入 Eigen/Qt/Boost |
| 持久化格式与兼容策略 | 二进制 vs CSV；版本字段设计 |
| 性能目标与测量方法 | 时延口径、基准工具 |
| 线程/并发模型 | 单线程 + 批处理 vs 线程池 |
| 安全/数据保护策略 | 敏感数据处理方式 |

## 2. 编号与命名

```text
decisions/ADR-0001-<slug>.md
```

- 编号四位，从 `0001` 起，**只增不复用**；被撤销的 ADR 保留并标记 `Superseded`。
- `<slug>` 用小写英文短横线：`ADR-0001-explicit-ftcs-scheme`。
- 新 ADR 由 Agent 起草（`Proposed`），由项目负责人 + ChatGPT 批准后改为 `Accepted`。

## 3. 状态流转

```text
Proposed → Accepted → (Superseded by ADR-00xx | Deprecated)
Proposed → Rejected
```

- `Superseded`：保留原文，在头部写 `Superseded by ADR-00xx`；新 ADR 的"背景"中说明为何替代。
- `Rejected`：同样保留（防止重复讨论），写明否决原因。
- 不删除 ADR 文件。

## 4. 索引（项目内维护）

项目根 `decisions/index.md` 保持如下表格，并在每次新增/变更状态时更新：

| ADR | 标题 | 状态 | 日期 | 影响范围 |
| --- | --- | --- | --- | --- |
| `ADR-0001` | `[标题]` | `Accepted` | `YYYY-MM-DD` | `[模块/接口]` |

## 5. 写作要求

1. **背景是事实**，不是观点；带数据、路径、现象。
2. **备选方案至少两个**（含"保持现状/自己实现"）。
3. **依据可检验**：引用测量结果、文献、约束条款。
4. **影响范围要具体**：哪些文件、接口、数据、测试会变。
5. **写出回退方式**：决策错了怎么办。
6. 一页能说清就不要写三页；ADR 不是设计文档，细节放 `design.md`。

## 6. 与其它文档的关系

| 文档 | 关系 |
| --- | --- |
| `knowledge/architecture.md` | 架构类 ADR 的结论必须反映在架构文档中 |
| `knowledge/dependencies.md` | 依赖类 ADR 必须同步依赖清单 |
| `changes/<id>/design.md` | 设计引用 ADR 编号，不重复论证 |
| `constitution.md` 第 4/10 章 | 技术选型与技术路线变更必须走 ADR + 提案 |
