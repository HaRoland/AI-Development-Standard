# 示例项目：Heat1D Sample

本目录是 `AI-Development-Standard` 的**完整示例**：一个真实可运行的一维热传导求解器，
以及它从项目初始化、需求、设计、任务、审批、实现、验证、两次增量变更到归档的全过程记录。

- 代码可运行、测试可执行（25 个用例，全部通过，结果记录在验证文档中）。
- 所有文档都是"已填写"的状态，而不是空模板。
- 两次变更均已归档，能力基线已合并。

> 注意：本目录是**标准仓库内部**的示例，由 `init-project.ps1 -AllowNestedTarget` 生成，
> 不要把 `-AllowNestedTarget` 用于真实项目。

---

## 1. 如何验证示例

```bash
cd examples/sample-project

# 运行测试（25 个用例）
python3 -m unittest discover -s tests -v

# 运行 CLI
PYTHONPATH=src python3 -m heat1d

# 导出 CSV（v0.2.0）
PYTHONPATH=src python3 -m heat1d --nx 11 --csv /tmp/heat.csv
```

预期输出（2026-12-12 实测）：

```text
nx=101 length=1.0 alpha=0.001 t_end=0.05
dt=2.500000e-02 nsteps=2 ratio=0.250000
u_max=0.9995066212
l2_error=1.434358e-08
```

## 2. 跟随一次完整流程

| 阶段 | 看什么 | 对应标准 |
| --- | --- | --- |
| 0 初始化 | `init-report.md`、`.ai-standard.json`、`quality/reports/G0-initialization.md` | `workflows/new-project.md` W1、G0 |
| 1 项目定义 | `constitution.md`、`knowledge/project-overview.md` | W2、A0 |
| 2 需求 | `changes/archive/2026-12-12-heat1d-solver/requirements.md`、`clarification.md` | W3、A1、G1 |
| 3 技术设计 | 同目录 `design.md`（含数学附录）、`decisions/ADR-0001-ftcs-explicit-scheme.md` | W4、A2 |
| 4 任务拆解 | 同目录 `tasks.md`（7 任务 + 执行/决策日志）、`checklist.md` | W5、A3 |
| 5 实现 | `src/heat1d/solver.py`、`src/heat1d/cli.py` | `prompts/implementation.md`、G2 |
| 6 验证 | 同目录 `verification.md`（真实命令与输出、追踪矩阵） | G3、G4 |
| 7 验收发布 | `quality/reports/G5-0.1.0-release.md` | G5、A4 |
| 8 增量变更 | `changes/archive/2026-12-12-csv-export/`（Delta ADDED + 兼容性验证） | `workflows/feature-development.md` |
| 9 归档合并 | `specs/baseline/heat/spec.md`（12 条需求）、`specs/index.md` | `changes/archive-guide.md` |
| 10 知识库 | `knowledge/architecture.md`、`modules/heat1d.md`、`interfaces/*.md`、`technical-debt.md` | `knowledge/README.md` |

## 3. 目录结构

```text
sample-project/
├── AGENTS.md                     # Agent 入口（已填写命令与规则）
├── constitution.md               # 项目宪法（已填写）
├── VERSION / CHANGELOG.md        # 0.2.0
├── init-report.md                # 初始化报告（脚本真实产出）
├── .ai-standard.json             # 标准来源与生成清单
├── knowledge/                    # 概览/架构/模块/接口/依赖/技术债
├── specs/
│   ├── index.md                  # 能力清单 + 需求总表
│   └── baseline/heat/spec.md     # 当前能力基线（12 条需求）
├── changes/
│   └── archive/
│       ├── 2026-12-12-heat1d-solver/   # 变更 001（含全部产物 + ARCHIVE.md）
│       └── 2026-12-12-csv-export/      # 变更 002（含 Delta + ARCHIVE.md）
├── decisions/                    # ADR-0001/0002 + 索引
├── quality/
│   ├── gates/                    # 6 道门禁（标准副本）
│   └── reports/                  # G0–G5 执行记录
├── templates/                    # 模板副本（来自标准仓库）
├── agent-rules/                  # 规则副本
├── src/heat1d/                   # 实现（4 文件）
└── tests/                        # 单元 + CLI 测试（25 用例）
```

## 4. 这个示例演示了哪些机制

| 机制 | 具体证据 |
| --- | --- |
| 需求与设计分离 | `requirements.md` 无实现细节；算法与数学附录只在 `design.md` §12 |
| 人工审批点 | 每份变更的 `proposal.md` §9 审批表（A0–A4，含姓名与日期） |
| 任务可追踪 | `tasks.md` 每任务含需求/设计章节/修改范围/验收/测试方法 |
| 真实验证 | `verification.md` 粘贴真实命令与输出（21/25 用例、L2 数值、耗时） |
| 门禁执行 | `quality/reports/` 中 G0–G5 逐项结论 |
| Delta Spec | 变更 002 用 `## ADDED Requirements` 两段；基线合并后为 12 条需求 |
| 归档历史 | 两个 `archive/` 目录 + `ARCHIVE.md` + `specs/index.md` 变更历史 |
| 决策记录 | ADR-0001（FTCS，含否决 Crank–Nicolson 的理由）、ADR-0002（仅标准库） |
| 技术债 | `technical-debt.md` 4 条（性能、空间收敛证据、平台验证、步数上限） |
| 失败与升级 | `tasks.md` §5/§6：dt 重算缺陷 → 阻塞 → 提交方案 → A2 补充批准 |
| 诚实的未覆盖项 | `verification.md` §7（原生 Windows 未验证、覆盖行为未单独断言） |

## 5. 示例中"故意保留"的不完美

这些不是遗漏，而是为了展示标准如何处理真实情况：

1. **只有正弦模态验证**：空间误差为 0，无法证明任意初值的收敛性 → `DEBT-002`。
2. **未在原生 Windows 运行**：环境限制 → `DEBT-003`，且验证文档明确写"未执行"。
3. **CSV 覆盖行为**：依赖标准库语义，未单独断言 → 接口文档写明覆盖语义。
4. **无 linter/覆盖率工具**：为保持零依赖，未启用 ruff/coverage；需要时按 `dependencies.md` 审批流程引入。

## 6. 复用建议

- 想做 C++/Qt 项目：把 `profiles/cpp-project.md`、`profiles/qt-desktop.md` 的规则并入本项目宪法，
  把本示例的算例作为数值对照基线。
- 想快速起一个小工具：用 `-Profile minimal` 初始化，只保留 `requirements/design/tasks/verification` 四件套。
- 想接入 Pi：初始化时加 `-WithPiAdapter`，然后在 Pi 中 `/trust` + `/reload`，
  用 `/implementation CHG-...` 等命令推进。
