# 更新日志

本文件记录 **AI-Development-Standard 标准仓库自身**的变更。
具体项目的变更记录写在各自项目的 `CHANGELOG.md` 与 `changes/` 中。

格式：Keep a Changelog 风格的简化版；版本号遵循语义化版本。

- **MAJOR**：模板字段/目录结构不兼容变更（已有项目需迁移）
- **MINOR**：新增模板、工作流、门禁、脚本能力（向后兼容）
- **PATCH**：措辞澄清、示例修正、脚本缺陷修复

---

## [1.0.0] - 2026-12-12

首个可投入使用的版本。

### 新增

- `README.md`、`AGENTS.md`：标准总览、目录导航、ID 规则、占位符规则、审批点定义。
- `constitution/constitution-template.md`：项目宪法模板，覆盖技术原则、架构约束、选型审批、代码/接口/测试规范、Agent 边界、质量门禁、技术路线变更机制。
- `knowledge/`：项目概览、架构、模块、接口、依赖、技术债六个知识库模板，以及知识库导航规则（渐进式加载）。
- `specs/`：需求、澄清、检查清单、技术设计、数据模型、任务、验证七个模板；需求与设计强制分离；含数值算法"数学附录"章节。
- `decisions/adr-template.md` + `decisions/README.md`：ADR 格式（背景/备选/依据/决策/影响）与编号规则。
- `changes/`：变更提案、Delta Spec（ADDED/MODIFIED/REMOVED）、归档指南与目录约定。
- `prompts/`：10 个可直接调用的环节提示词，兼容 Pi prompt template（`$ARGUMENTS`）。
- `workflows/`：新项目、存量项目接入、新功能开发、缺陷修复、重构、版本发布六套流程，均含输入、角色、步骤、产物、审批节点、退出条件。
- `agent-rules/`：全局规则、决策边界、编码规则、测试规则、文档规则、评审规则。
- `quality-gates/`：G0 初始化、G1 编码前、G2 任务完成、G3 集成测试、G4 Spec 一致性、G5 发布验收。
- `profiles/`：C++、数值算法、Qt 桌面、Python 四份技术栈补充规范。
- `integrations/`：Spec Kit、Piagent、Codex、Claude Code 适配说明（基于实际文档与已核实能力）。
- `scaffold/` + `scripts/init-project.ps1`：项目脚手架与初始化脚本（DryRun、幂等、不覆盖、三档裁剪、报告）。
- `scripts/validate-standard.ps1`：文件清单、占位符、内部链接、版本一致性、脚本语法与行为（DryRun/幂等）校验。
- `examples/sample-project/`：一维热传导求解器示例，演示初始化 → 需求 → 设计 → 任务 → 审批 → 实现 → 验证 → 两次增量变更归档 → 验收报告全过程，测试可实际运行。
- `SOURCES.md`：上游参考（GitHub Spec Kit、OpenSpec、OpenAI Harness Engineering / cookbook）的版本、Commit、访问日期、借鉴范围与许可证说明。

### 说明

- 未添加 LICENSE：许可证选择需项目负责人决定（见 `SOURCES.md` 第 5 节）。
- 未引入任何第三方运行时依赖；脚本面向 Windows PowerShell 5.1 与 PowerShell 7+。
