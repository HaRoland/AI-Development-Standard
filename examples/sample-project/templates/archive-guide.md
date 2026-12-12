# 变更归档指南

> 归档 = 把"提案中的变化"变成"系统的现状"，同时保留完整历史。
> 归档是**唯一**修改 `specs/baseline/` 的合法途径。

---

## 1. 归档前置条件（必须全部满足）

| # | 条件 | 证据位置 |
| --- | --- | --- |
| 1 | A1/A2/A3 已批准，A4 已签署 | `proposal.md` §9 |
| 2 | 所有任务状态为 `Verified`（或有批准的 `Cancelled`） | `tasks.md` |
| 3 | G2/G3/G4 门禁全部通过 | `verification.md` |
| 4 | 真实测试输出已记录（含命令与结果） | `verification.md` §3 |
| 5 | 知识库已同步（架构/模块/接口/依赖） | `knowledge/` |
| 6 | ADR 状态已更新（如有） | `decisions/` |
| 7 | 技术债清单已更新（新增/偿还） | `knowledge/technical-debt.md` |
| 8 | `CHANGELOG.md` 已记录本次变更 | 项目根 |

任一项不满足 → 不归档，回到对应步骤。

## 2. 合并 Delta 到基线（核心步骤）

对 `changes/<CHG-ID>/specs/<capability>/spec.md` 中的每个段落：

| Delta 段落 | 对基线 `specs/baseline/<capability>/spec.md` 的动作 |
| --- | --- |
| `## ADDED Requirements` | 追加到基线（保持 ID 与顺序稳定） |
| `## MODIFIED Requirements` | 用新版本**整体替换**基线中同 ID 的 Requirement（含其全部 Scenario） |
| `## REMOVED Requirements` | 删除基线中同 ID 的 Requirement |
| `## Purpose` | 基线不存在该能力时，作为其 Purpose；已存在则忽略 |

规则：

1. 只合并**已批准且已验证**的内容。
2. 基线中不得出现两个相同 ID 的 Requirement。
3. 合并后删除 Delta 文件中的内容？**不删除**：归档目录保留原 Delta，作为历史证据。
4. 合并完成后，基线文件必须能独立阅读（不依赖归档目录）。
5. 合并后更新 `specs/index.md`：能力 → 需求数 → 最后一次变更 → 验证状态。

## 3. 归档操作步骤

```text
1. 合并 Delta → specs/baseline/
2. 更新 specs/index.md（能力清单 + 追踪矩阵）
3. 更新 knowledge/（architecture / modules / interfaces / dependencies）
4. 更新 decisions/（ADR 状态、index）
5. 更新 knowledge/technical-debt.md
6. 更新 CHANGELOG.md（Added / Changed / Removed / Fixed）
7. 将 changes/<CHG-ID>/ 移动到 changes/archive/YYYY-MM-DD-<slug>/
8. 在 archive 目录内添加 ARCHIVE.md（见下）
9. 确认 changes/ 下不再有进行中的同名变更
10. 运行项目全量测试（防止合并后基线/文档与代码不一致）
```

> 第 7 步的日期用**归档日期**（不是立项日期），便于按时间排序。

## 4. 归档标记文件（ARCHIVE.md）

在归档目录内创建 `ARCHIVE.md`：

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

3–5 句话：做了什么、达到了什么指标、留下了什么。
```

## 5. 常见错误

| 错误 | 后果 | 正确做法 |
| --- | --- | --- |
| 直接改基线，跳过变更流程 | 无法追溯"为什么改" | 必须先有变更，再归档合并 |
| 归档时顺手改需求 | 基线失真 | 需求变更必须重新走 A1 |
| 归档但没更新知识库 | 文档与代码脱节（G4 失败） | 按 §3 清单逐项更新 |
| 归档前删掉 Delta 文件 | 丢失历史证据 | 保留在归档目录 |
| 把未验证的任务标为完成 | 假交付 | 未执行就写 `未执行`，如实归档为部分完成 |
| 删除归档目录 | 历史断裂 | 归档目录只增不删 |

## 6. 回滚（归档后发现问题）

1. 不回滚历史：保留现状，新建一次 `bugfix` 或 `refactor` 变更。
2. 若基线合并有误（如误删需求），新变更中用 `ADDED` 恢复，并在 `ARCHIVE.md` 中注明原因。
3. 若涉及破坏性变更且已对外发布，必须发布修复版本并记录在 `CHANGELOG.md`。
