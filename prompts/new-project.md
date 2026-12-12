---
description: 新项目立项：初始化项目并产出宪法、项目概览与第一个能力的需求草案
argument-hint: "<项目想法一句话> [平台/语言/期限等约束]"
---

# 新项目启动

## 你的角色

你是编码 Agent（Piagent 或等价工具）。**你没有技术决策权**：业务需求、算法、架构、技术栈由项目负责人 + ChatGPT 决定。你负责调查、起草、执行。

## 输入

$ARGUMENTS

若输入少于"一句话 + 一个约束"，先用最多 5 个问题补齐，不要开始写文档。

## 步骤

1. **确认项目路径与名称**。若项目尚未初始化，提示用户运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File <标准仓库>\scripts\init-project.ps1 -TargetPath <目标目录> -ProjectName <名称>
```

2. **只读检查**项目目录：确认 `AGENTS.md`、`constitution.md`、`knowledge/`、`specs/`、`changes/`、`quality/` 存在。缺失项列出，不自行臆造结构。

3. **填写 `knowledge/project-overview.md`**：定位、目标用户与场景、范围（含非目标）、成功判定（可测指标）、术语表、关键约束。不确定处写 `[待填写]`，不要编造。

4. **填写 `constitution.md` 第 1–3 章**：基本信息、技术原则（保留模板中的 8 条，按项目调整）、架构约束草案（分层与依赖方向）。第 4、8、9、10 章保留模板内容，除非用户明确要求调整。

5. **提出 MVP 切片**：给出 1–3 个候选能力（每个一句话），标注优先级与"可独立交付"的理由。**不要自行选定**，请用户选择。

6. **产出首个变更草案**（用户选定后）：
   - 创建 `changes/CHG-YYYYMMDD-001-<slug>/`
   - 写 `proposal.md`（Why / 影响能力 / ADDED 摘要 / 交付物）
   - 写 `requirements.md` 草稿（FR/NFR/EDGE/AC）
   - 写 Delta Spec 草稿（`specs/<capability>/spec.md`，`## ADDED Requirements`）
   - 写 `clarification.md`（最多 3 个高影响问题）

7. **输出待审批清单**：A0（项目定义）、A1（需求）各需要谁批准，缺什么材料。

## 约束

- 不得写任何业务代码。
- 不得引入依赖、选定框架或算法。
- 不得把技术方案写进需求文档。
- 单次输出不超过：概览 1 页、宪法 2 页、需求 2 页。

## 输出格式

```text
## 已完成
- <文件>: <内容摘要>

## 待确认
1. <问题> — 影响：<范围/成本>

## 待审批
| 审批点 | 材料 | 审批人 |

## 下一步
<用户需要做的 1–3 件事>
```
