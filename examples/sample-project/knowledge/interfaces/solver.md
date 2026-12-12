# 接口说明：`heat1d` 求解 API 与 CLI

> 代码位置：`src/heat1d/solver.py`、`src/heat1d/cli.py`
> 最后核对：2026-12-12 ｜ 核对人：Piagent
> 接口版本：v0.2.0 ｜ 兼容策略：向后兼容（新增可选参数/选项不视为破坏）

## 1. 类型

- [x] 库 API
- [x] 命令行接口
- [x] 文件格式（CSV 导出，见 `csv-export.md`）
- [ ] 网络协议

## 2. 契约摘要

| 项 | 内容 |
| --- | --- |
| 作用 | 求解一维热传导并给出误差度量 |
| 调用方 | CLI、测试、下游脚本 |
| 前置条件 | 参数满足第 3 节约束 |
| 后置条件 | 返回满足 `Solution` 不变量的对象 |
| 副作用 | 无（纯计算；CLI 写 stdout/文件） |
| 线程安全 | 是（无共享可变状态） |
| 复杂度 | 时间 O(nsteps·nx)，空间 O(nx) |

## 3. 签名与参数

```python
solve(
    nx: int = 101,
    length: float = 1.0,
    alpha: float = 1e-3,
    t_end: float = 0.05,
    safety: float = 0.9,
    dt: float | None = None,
    initial: Iterable[float] | None = None,
) -> Solution
```

| 参数 | 类型 | 单位 | 取值范围 | 可空 | 说明 |
| --- | --- | --- | --- | --- | --- |
| `nx` | int | 个 | ≥ 3 | 否 | 节点数 |
| `length` | float | m | > 0 | 否 | 区域长度 |
| `alpha` | float | m²/s | > 0 | 否 | 热扩散系数 |
| `t_end` | float | s | > 0 | 否 | 终止时间 |
| `safety` | float | — | (0, 1] | 否 | 自动步长安全系数 |
| `dt` | float | s | (0, t_end] | 是 | 指定步长；None 表示自动 |
| `initial` | iterable | K（相对） | 长度 = nx，有限值 | 是 | 初始分布；None 为正弦 |

| 返回值 | 类型 | 含义 |
| --- | --- | --- |
| 结果 | `Solution` | `x`、`u`、`dt`、`nsteps`、`ratio`、`t_final` |

其他公共函数：

| 函数 | 签名 | 语义 |
| --- | --- | --- |
| `max_stable_dt` | `(alpha, dx, safety=1.0) -> float` | 返回 0.5·safety·dx²/α |
| `stability_ratio` | `(alpha, dt, dx) -> float` | 返回 α·dt/dx² |
| `analytic_solution` | `(x, t, alpha, length) -> float` | 返回 `exp(-α(π/L)²t)sin(πx/L)` |
| `l2_error` | `(u_num, u_ref, dx) -> float` | 返回离散 L2 范数 |

## 4. CLI 契约

```text
python -m heat1d [--nx N] [--length L] [--alpha A] [--t-end T] [--safety S]
                 [--csv PATH] [--version]
```

| 选项 | 必填 | 默认值 | 说明 |
| --- | --- | --- | --- |
| `--nx` | 否 | 101 | 节点数 |
| `--length` | 否 | 1.0 | 区域长度 |
| `--alpha` | 否 | 1e-3 | 热扩散系数 |
| `--t-end` | 否 | 0.05 | 终止时间 |
| `--safety` | 否 | 0.9 | 步长安全系数 |
| `--csv` | 否 | 无 | 导出节点数据到 CSV（v0.2.0 起） |
| `--version` | 否 | — | 打印版本并退出 |

| 退出码 | 含义 |
| --- | --- |
| `0` | 成功 |
| `2` | 参数错误（`InvalidParameterError`） |
| `3` | 不稳定/发散（`UnstableSchemeError`） |

输出约定：结果摘要与 CSV 写 stdout/文件；诊断信息写 stderr。
stdout 摘要固定 4 行，含 `nx=`、`dt=`、`nsteps=`、`ratio=`、`u_max=`、`l2_error=`。

## 5. 文件格式

见 `csv-export.md`。

## 6. 错误契约

| 条件 | 异常 | 消息要求 | 调用方建议 |
| --- | --- | --- | --- |
| 参数越界 | `InvalidParameterError` | 参数名 + 合法范围 | 修正参数 |
| `dt > t_end` | `InvalidParameterError` | 明确说明不允许 | 减小 dt 或增大 t_end |
| r > 0.5 | `UnstableSchemeError` | 含 `r=`、`dt=`、`dx=`、上限 0.5 | 用自动步长 |
| 结果非有限 | `UnstableSchemeError` | 提示发散 | 检查初值 |

## 7. 数值/精度约定

| 项 | 约定 |
| --- | --- |
| 单位制 | 用户负责一致（α 与长度/时间匹配） |
| 精度 | 双精度浮点 |
| NaN/Inf 输入 | 允许进入计算，但结果非有限时抛 `UnstableSchemeError` |
| 边界值 | `u[0]=u[-1]=0.0`（精确） |
| 确定性 | 相同输入逐值一致 |

## 8. 示例

```text
$ PYTHONPATH=src python3 -m heat1d --nx 51 --t-end 0.02
nx=51 length=1.0 alpha=0.001 t_end=0.02
dt=2.000000e-02 nsteps=1 ratio=0.100000
u_max=0.9801986733
l2_error=...
```

## 9. 兼容性与变更规则

- 兼容变更：新增可选参数/选项、新增字段、错误消息措辞调整。
- 破坏性变更：参数改名/删除、默认值改变导致结果变化、退出码含义变化。
- 破坏性变更流程：变更提案 → Delta Spec（MODIFIED）→ 迁移说明 → G3 兼容性验证。

## 10. 测试映射

| VER | 测试位置 | 断言要点 |
| --- | --- | --- |
| `VER-HEAT-001` | `tests/test_solver.py::TestDecayAgainstAnalytic` | 与解析解对比 |
| `VER-HEAT-002` | `tests/test_solver.py::TestStabilityGuard` | r 边界 |
| `VER-HEAT-003` | `tests/test_solver.py::TestBoundaryAndInitialConditions` | 边界为 0 |
| `VER-HEAT-004` | `tests/test_solver.py::TestParameterValidation` | 非法参数 |
| `VER-HEAT-005` | `tests/test_solver.py::TestNumerics` | 误差/确定性/非有限值 |
| `VER-HEAT-006` | `tests/test_cli.py::TestCli` | 输出与退出码 |
| `VER-HEAT-008` | `tests/test_cli.py::TestCsvExport` | CSV 行数/格式/边界 |
