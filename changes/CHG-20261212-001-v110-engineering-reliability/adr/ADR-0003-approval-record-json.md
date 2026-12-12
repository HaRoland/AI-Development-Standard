# ADR-0003：审批记录采用 JSON（approval-record/v1）与内容哈希绑定

> 状态：`Proposed`（随 `design.md §2.1` 提交 A2 审查；A2 批准后由 T029 迁入 `decisions/` 置 `Accepted`）
> 草稿位置：本变更包 `adr/`（A2 前置交付物）｜ 日期：2026-12-13

<!-- approval-scope:begin stage=A2 -->

## 1. 背景

V1.0.0 的审批只是 `proposal.md` 中的三列表格（审批人/结论/日期），无法证明"批准的内容"是哪一版，
也无法机械检测"批准后又被修改"。独立审查要求审批记录结构化、可绑定内容、可检查失效。

## 2. 备选方案

| 方案 | 做法 | 优点 | 缺点 | 结论 |
| --- | --- | --- | --- | --- |
| A | `approvals.json`（schema `approval-record/v1`）+ SHA-256 内容绑定 | 零依赖（`ConvertFrom-Json`）、确定性、双 PS 版本一致、可脚本校验 | 人写 JSON 需谨慎（以 example + 校验错误提示缓解） | **选定** |
| B | YAML front-matter | 人写友好 | PS 无内置 YAML → 引依赖或手写解析 | 否决 |
| C | Git 签名/GPG | 强身份 | 需装工具与密钥；仍不表达阶段依赖 | 否决（可由项目叠加） |
| D | Markdown 表格 | 单文件 | 解析脆弱 | 否决 |

## 3. 决策

采用方案 A：`approvals.json` 为审批唯一权威记录，字段含 stage/approver/approved_at/target/content_version/
content_sha256/hash_mode/depends_on/gates_required/simulated/notes，A5 另含 `commit_sha`；schema 版本显式，
未知版本拒绝执行；同一阶段重批准时旧记录移入 `history[]`。

## 4. 决策依据

1. 审批必须可被脚本检查（缺失/哈希不匹配/下游过期），否则"已批准"只是声称；
2. 零第三方依赖是本标准的硬约束（NFR-STD-001）；
3. JSON 是 PowerShell 5.1/7+ 唯一共享的内置可解析格式。

## 5. 影响范围

| 影响对象 | 影响 | 破坏兼容 |
| --- | --- | --- |
| `changes/proposal-template.md` §9 | 手工表降级为说明，权威记录迁至 `approvals.json` | 是（v1.0 迁移） |
| 模板与生成项目 | 新增 `approvals.json` 与 `approvals.example.json` | 是（迁移文档覆盖） |
| 门禁 G1 | 改为调用 `check-approval.ps1` | 行为变更 |
| 信任边界 | 哈希≠身份，必须四处声明 | 新增约束 |

## 6. 后果与风险

- 正向：审批可验证、可传播、可审计。
- 负向：哈希不证明批准人身份（无签名机制）；人手写 JSON 可能出错。
- 缓解：校验错误带字段级提示；信任边界如实声明；Agent 禁写审批。

## 7. 回退方式

保留 v1.0 表格式记录为只读历史；新记录不回退。若 JSON 被证明不适用，升 schema `v2` 并写迁移说明。

## 8. 验证

`VER-STD-001,002,003,004,005,006,007,008,068,069,071,072,073,074,075,078,079`（正负向，双 PowerShell 版本）。

<!-- approval-scope:end stage=A2 -->
