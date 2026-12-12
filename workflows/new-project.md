# 工作流：新项目（从 0 到可开发）

> 适用：全新项目，还没有代码或仅有空目录。
> 目标状态：项目具备宪法、知识库骨架、第一份已批准的需求/设计/任务，可以进入编码。
> 预计：小项目 1–2 天走完 W1–W5；复杂项目先只走 P1 里程碑。

---

## 1. 输入资料

| 资料 | 必须 | 说明 |
| --- | --- | --- |
| 项目想法（一段话） | 是 | 业务目标、目标用户 |
| 已知约束（平台/语言/期限） | 是 | 不确定的写"待定" |
| 参考系统/竞品 | 否 | 只读分析 |
| 团队/角色 | 是 | 谁决策、谁审批 |
| 预算/性能预期 | 否 | 影响 NFR |

## 2. 执行角色

| 角色 | 承担 | 职责 |
| --- | --- | --- |
| 项目负责人 | 人 | 决策、审批 A0–A4、验收 |
| 技术论证 | ChatGPT | 需求分析、模型/算法/架构论证 |
| 编码 Agent | Piagent | 起草文档、搭建骨架、执行编码与验证 |

## 3. 步骤

### W1 初始化（10 分钟）

1. 运行初始化脚本：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File D:\COD\AI-Development-Standard\scripts\init-project.ps1 `
  -TargetPath D:\COD\<Project> -ProjectName <Project> -ReportPath D:\COD\<Project>\init-report.md
```

2. 检查 `init-report.md`：创建了哪些文件、跳过了哪些。
3. 在项目根执行 `git init`（若需要版本管理）。
4. **退出检查**：G0 第 1 节全部通过。

### W2 项目定义（半天）

1. Agent 用 `prompts/new-project.md` 采访式提问（不超过 10 个问题）。
2. 填写 `knowledge/project-overview.md`：定位、用户、范围、非目标、成功判定、术语表。
3. 填写 `constitution.md` 第 1–3 章（基本信息、技术原则、架构约束草案）。
4. 项目负责人 + ChatGPT 确认（**A0**）。
5. **产物**：`project-overview.md`、`constitution.md`（v1.0.0）。

### W3 首个能力的需求（1 天）

1. 选择第一个可交付的最小能力（MVP 切片），能力代码如 `CORE`。
2. 立项变更：`changes/CHG-YYYYMMDD-001-<slug>/`。
3. 写 `proposal.md`（为什么做、影响哪些能力、交付物清单）。
4. 写 `requirements.md`：FR/NFR/EDGE/AC，遵循 `specs/requirements-template.md`。
5. 写 `clarification.md`：最多 3 个高影响问题，其余记假设。
6. 写 Delta Spec（新能力用 `## ADDED Requirements` + `Purpose`）。
7. 用 `specs/checklist-template.md` 自检（Agent 只填证据列）。
8. 项目负责人评审 → **A1 批准**。

### W4 技术方案（1 天）

1. 写 `design.md`：方案比较、结构、数据结构、接口、算法流程、异常、性能、测试方案。
2. 数值/算法类补第 12 章"数学附录"；选型写 ADR。
3. 写 `data-model.md`（如涉及数据）。
4. 更新 `knowledge/architecture.md` 与 `interfaces/`（草案）。
5. 项目负责人 + ChatGPT 评审 → **A2 批准**。

### W5 任务拆解（半天）

1. 按 `specs/task-template.md` 拆任务：每任务 10 个必填字段、验收条件、测试方法、修改范围。
2. 建立依赖顺序，标注可并行任务。
3. 建立追踪矩阵（`verification.md` 草稿）。
4. 项目负责人审批 → **A3 批准**。
5. **退出检查**：G1 全部通过。

### W6 首个增量实现（进入 `feature-development.md` 的 W3–W6）

## 4. 产生文件

```text
<project>/
├── AGENTS.md, constitution.md, VERSION, CHANGELOG.md, .ai-standard.json
├── knowledge/project-overview.md, architecture.md, dependencies.md, technical-debt.md
├── knowledge/modules/, knowledge/interfaces/
├── specs/index.md, specs/baseline/README.md
├── changes/CHG-.../{proposal,requirements,clarification,design,data-model,tasks,verification}.md
├── changes/CHG-.../specs/<capability>/spec.md
├── decisions/ADR-0001-*.md
└── quality/reports/G0-initialization.md
```

## 5. 审批节点

| 节点 | 内容 | 谁批 | 未批的后果 |
| --- | --- | --- | --- |
| A0 | 项目定义与宪法 | 项目负责人 | 不得进入需求分析 |
| A1 | 需求（含 Delta Spec） | 项目负责人 | 不得做技术设计 |
| A2 | 技术方案 | 项目负责人 + ChatGPT | 不得拆任务 |
| A3 | 任务拆解 | 项目负责人 | 不得编码 |

## 6. 退出条件

- G0、G1 门禁通过；
- 第一份需求/设计/任务已批准；
- 追踪矩阵无空行；
- 项目根有一条可执行的构建与测试命令；
- `CHANGELOG.md` 有 v0.1.0 记录。

## 7. 失败处理

| 情况 | 处理 |
| --- | --- |
| 项目目标不清 | 停在 W2，不进入 W3；先做"目标一句话"练习 |
| 范围过大 | 切片：只批准一个 P1 能力 |
| 技术栈未定 | 在 W4 前必须定；先写 ADR 比较 2–3 个方案 |
| 无测试环境 | 在 W1 就建立最小测试骨架，否则不得开工 |
