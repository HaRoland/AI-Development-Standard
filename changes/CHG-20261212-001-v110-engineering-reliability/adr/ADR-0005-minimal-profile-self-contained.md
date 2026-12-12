# ADR-0005：minimal 档采用自包含轻量方案

> 状态：`Proposed`（随 `design.md §4.5` 提交 A2 审查；A2 批准后由 T029 迁入 `decisions/` 置 `Accepted`）
> 草稿位置：本变更包 `adr/`（A2 前置交付物）｜ 日期：2026-12-13

<!-- approval-scope:begin stage=A2 -->

## 1. 背景

V1.0.0 的 `minimal` 档生成的 `AGENTS.md` 固定引用 `agent-rules/`、`templates/`、完整门禁，
但 minimal 档并不生成这些文件 → 生成项目按自身文档无法执行（悬空引用）。
审查要求：minimal 必须明确禁用范围或提供完整轻量替代，不得生成无法执行的 Prompt。

## 2. 备选方案

| 方案 | 做法 | 优点 | 缺点 | 结论 |
| --- | --- | --- | --- | --- |
| A | 自包含轻量：AGENTS-lite（内联铁律/读取顺序/轻量流程）+ G1-lite/G2-lite + 4 核心模板 + 2 个 Prompt；其余不生成 | 真实可用、零悬空引用、保持"小项目不重流程" | 功能少于 standard，需明示边界 | **选定** |
| B | minimal 也复制完整 `agent-rules/` 与全部门禁 | 规则统一 | 回到过度流程化，违背 minimal 存在意义 | 否决 |
| C | 取消 minimal 档 | 维护面最小 | 丢失轻量场景 | 否决 |

## 3. 决策

采用方案 A。**支持范围与不支持范围**以 `design.md §4.5` 能力矩阵为唯一清单，同一清单必须出现在
`README` 档位表、生成项目 AGENTS-lite、初始化报告三处（由 T012 验收）。

- Prompt 裁剪由 `scaffold/prompt-manifest.json` 的 `profiles`/`requires` 决定：依赖缺失 → 跳过并标 `N/A`，
  **绝不生成指向缺失文件的 Prompt**（`VER-STD-029`）。
- 升级判据（需多变更并行 / 需 ADR 或架构文档 / 需完整 G3–G5 / 需 profiles）→ 升 standard。
- `-WithPiAdapter` 与档位正交：`.pi/` 仅在开关开启时生成，与 minimal/standard/full 无关。

## 4. 决策依据

1. 悬空引用使生成项目不可执行，是本轮审查的阻断问题之一；
2. minimal 的存在价值就是"轻"，复制全套规则等于取消该档；
3. 能力边界必须机器可查（`prompt-manifest` + `validate-project -CheckUsable`），不靠文字约定。

## 5. 影响范围

`scaffold/minimal/**`（新增骨架）、`scaffold/prompt-manifest.json`、`scripts/init-project.ps1` 档位逻辑、
`README` 档位表、`integrations/piagent.md`（Prompt 数量说明）。

## 6. 后果与风险

- 正向：三档 × Pi 开关共 6 组合全部自包含、可校验。
- 负向：minimal 用户看到的规则较少；文档需明示"何时升级"。
- 风险：能力清单多处不一致 → 由 `VER-STD-020,021,022,023,024,025,026,027,028,029` 与 `validate-project` 校验。

## 7. 回退方式

若 minimal 被证明不够用，按升级判据迁移至 standard（项目文件不删除，仅补拷贝）。

## 8. 验证

`VER-STD-021`、`024`、`025`、`026`、`027`、`028`、`029`。

<!-- approval-scope:end stage=A2 -->
