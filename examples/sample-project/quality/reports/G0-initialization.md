# G0 初始化门禁记录

| 项 | 内容 |
| --- | --- |
| 执行人 | Piagent |
| 日期 | 2026-12-12 |
| 项目 | Heat1D Sample（HEAT） |
| 标准 | AI-Development-Standard 1.0.0（standard 档） |
| 结论 | 通过 |

## 检查项

| # | 检查项 | 结论 | 证据 |
| --- | --- | --- | --- |
| 1.1 | `AGENTS.md` 存在且 ≤ 150 行 | 通过 | 91 行；含 10 条铁律与读取顺序 |
| 1.2 | `constitution.md` 第 1–4、8–10 章已填写 | 通过 | §1–§11 已按示例项目填写 |
| 1.3 | `knowledge/` 含概览与架构 | 通过 | `project-overview.md`、`architecture.md` |
| 1.4 | `specs/index.md` 与 `specs/baseline/` 存在 | 通过 | 初始化产物 |
| 1.5 | `changes/` 与 `changes/archive/` 存在 | 通过 | 初始化产物 |
| 1.6 | `decisions/index.md` 存在 | 通过 | 已登记 ADR-0001/0002 |
| 1.7 | `quality/gates/` 已就位 | 通过 | 6 个门禁文件 + README |
| 1.8 | `.ai-standard.json` 存在 | 通过 | 记录标准版本 1.0.0 与来源路径 |
| 1.9 | `VERSION` 与 `CHANGELOG.md` | 通过 | `0.1.0` |
| 1.10 | `.gitignore` 覆盖产物/环境/密钥 | 通过 | 初始化内容 |

## 可执行性

| # | 检查项 | 结论 | 说明 |
| --- | --- | --- | --- |
| 2.1 | 构建命令 | 通过 | 无构建（解释执行）；记录于 `architecture.md` §6 |
| 2.2 | 测试命令 | 通过 | `python3 -m unittest discover -s tests -v`（此时尚无测试，注明"待 T001 后建立"） |
| 2.3 | 运行时版本记录 | 通过 | Python 3.11+（实测 3.14.4） |
| 2.4 | 复现步骤 | 通过 | `AGENTS.md` §7 与 `architecture.md` §6 |

## 治理

| # | 检查项 | 结论 |
| --- | --- | --- |
| 3.1 | 决策权与 Agent 边界 | 通过（`constitution.md` §8） |
| 3.2 | A0–A4 与审批人 | 通过（`constitution.md` §9） |
| 3.3 | G0–G5 可访问 | 通过 |
| 3.4 | `[待填写]` 已登记 | 通过（见 `tasks.md` 初始 TODO 与 `CHANGELOG.md`） |

## 初始化报告

见项目根 `init-report.md`（由 `init-project.ps1` 生成，记录 43 个复制条目 + `.ai-standard.json`，共 44 个创建项）。

## 结论

通过。允许进入需求分析（A0 已签署）。
