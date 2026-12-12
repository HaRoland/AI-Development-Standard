# 质量门禁（quality/gates/）

> 本项目内的门禁清单，由初始化脚本从 AI-Development-Standard 复制。
> 这些文件是**检查清单**，不是可选项。每次执行后在 `quality/reports/` 记录结论。

## 门禁一览

| 门禁 | 文件 | 时点 | 审批 |
| --- | --- | --- | --- |
| G0 初始化 | `project-initialization.md` | 项目建立后 | A0 |
| G1 编码前 | `pre-implementation.md` | 每个变更开工前 | A1+A2+A3 |
| G2 任务完成 | `task-completion.md` | 每个任务完成时 | — |
| G3 集成测试 | `integration-testing.md` | 变更验收前 | — |
| G4 Spec 一致性 | `spec-conformance.md` | 交付前 | — |
| G5 发布验收 | `release-acceptance.md` | 发布前 | A4 |

## 使用规则

1. 门禁结论只能来自真实执行：命令 + 输出摘要。
2. 未执行项写 `未执行` + 原因 + 影响 + 批准人。
3. 任何"有条件通过"必须写条件、责任人、期限。
4. 门禁记录写入 `quality/reports/G<n>-<change-or-version>.md`。
5. 不得修改门禁文件来"适配"当前情况——要改规则请修改标准仓库并升级版本。
