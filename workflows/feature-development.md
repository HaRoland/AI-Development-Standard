# 工作流：新功能开发

> 适用：在已有基线上增加能力或增强现有能力。
> 前置：项目已通过 G0；`specs/baseline/` 有当前能力基线。

---

## 1. 输入资料

| 资料 | 必须 | 说明 |
| --- | --- | --- |
| 功能想法/用户需求 | 是 | 一段话即可 |
| 当前基线 Spec | 是 | 确定影响哪些能力 |
| 架构/模块/接口文档 | 是 | 判断改动落点 |
| 相关 ADR | 否 | 避免与既有决策冲突 |
| 技术债清单 | 否 | 顺手偿还（不扩大范围） |

## 2. 执行角色

| 角色 | 职责 |
| --- | --- |
| 项目负责人 + ChatGPT | 需求确认、方案决策、A1–A4 审批 |
| 编码 Agent | 起草文档、编码、测试、文档同步、提交报告 |
| 技术评审 | 按 `agent-rules/review-rules.md` 检查 |

## 3. 步骤

### F1 立项（15 分钟）

1. 创建目录：`changes/CHG-YYYYMMDD-NNN-<slug>/`（`specs/` 子目录按能力建）。
2. 写 `proposal.md`：Why、影响的能力、ADDED/MODIFIED/REMOVED 摘要、接口影响、兼容性验证方案。
3. 判定类型：`feature`（若只是修缺陷 → `bug-fixing.md`；只改内部结构 → `refactoring.md`）。

### F2 需求（半天）

1. 写 `requirements.md`（按模板）：业务目标、范围（含非目标）、场景、FR/NFR、输入输出、EDGE、AC。
2. 写 Delta Spec：`specs/<capability>/spec.md`，`## ADDED Requirements` / `## MODIFIED Requirements`。
3. 写 `clarification.md`：最多 3 个高影响问题；其余记假设。
4. Agent 用 `specs/checklist-template.md` 填写证据列（不得自己打勾）。
5. **A1 审批**：负责人逐项确认，签署。

### F3 技术设计（半天到 1 天）

1. 写 `design.md`：方案比较（≥2 备选 + 不改变现状）、结构、数据结构、接口、流程、异常、性能、测试方案。
2. 涉及算法/依赖/架构选择 → 写 ADR（`decisions/ADR-NNNN-*.md`）。
3. 写 `data-model.md`（数据相关时）。
4. 更新受影响的 `knowledge/interfaces/*.md` 草案。
5. **A2 审批**。

### F4 任务拆解（2 小时）

1. 按模板写 `tasks.md`，每任务 10 个字段；标注依赖与并行。
2. 生成/更新追踪矩阵（`verification.md` §6）。
3. **A3 审批** → 进入编码。

### F5 编码（按任务）

对每个任务：

1. 声明：目标 / 改动文件 / 验证方式（5 行）。
2. 调查：读调用方、既有实现、相关测试。
3. 实现：最小改动，符合设计。
4. 自测：跑对应 VER + 相关测试。
5. 记录：`tasks.md` 状态与执行日志、`verification.md` 真实结果。
6. 过 **G2**（任务完成门禁）。
7. 遇阻：按 `agent-rules/decision-boundaries.md` 上报，标 `Blocked`。

### F6 集成与一致性（半天）

1. 跑 **G3**：全量测试、回归、接口一致性、性能。
2. 跑 **G4**：需求覆盖、范围反向检查、追踪矩阵、文档一致性、语义抽查。
3. 修正不一致项；重新过 G3/G4。

### F7 评审与验收

1. 按 `agent-rules/review-rules.md` 提交评审（含自审清单）。
2. 处理阻塞项；非阻塞项可合并后修。
3. **A4 审批**：负责人签署验收。

### F8 归档

1. 按 `changes/archive-guide.md`：合并 Delta → 基线、更新索引/知识库/ADR/债务/CHANGELOG。
2. 目录移入 `changes/archive/YYYY-MM-DD-<slug>/`，写 `ARCHIVE.md`。
3. 重跑全量测试确认合并后仍一致。

## 4. 产生文件

| 阶段 | 文件 |
| --- | --- |
| F1 | `changes/<id>/proposal.md` |
| F2 | `requirements.md`、`clarification.md`、`specs/<cap>/spec.md`、`checklist.md` |
| F3 | `design.md`、`data-model.md`、`decisions/ADR-####.md` |
| F4 | `tasks.md`、`verification.md`（矩阵） |
| F5 | 代码 + 测试 + `verification.md` 记录 + 文档同步 |
| F7 | `quality/reports/G2/G3/G4-*.md`、评审记录 |
| F8 | 基线 Spec 更新、`CHANGELOG.md`、`ARCHIVE.md` |

## 5. 审批节点

| 节点 | 内容 | 谁批 | 门禁 |
| --- | --- | --- | --- |
| A1 | 需求与 Delta Spec | 项目负责人 | G1 前半 |
| A2 | 技术方案 | 负责人 + ChatGPT | G1 后半 |
| A3 | 任务拆解 | 项目负责人 | G1 收尾 |
| A4 | 交付验收 | 项目负责人 | G5 |

## 6. 退出条件

- G2/G3/G4/G5 全绿；
- 所有任务 `Verified`；
- Delta 合并、知识库同步、CHANGELOG 更新、变更归档；
- A4 已签署。

## 7. 失败处理

| 情况 | 处理 |
| --- | --- |
| 需求膨胀 | 拆成多个变更；当前变更只保留已批准范围 |
| 设计不可行 | 回 F3 重做方案，不得边写边改设计 |
| 任务超时 | 拆分任务或上报阻塞；不得"先大致实现" |
| 验收不通过 | 保持变更未归档，修复后重跑 G3–G5 |
