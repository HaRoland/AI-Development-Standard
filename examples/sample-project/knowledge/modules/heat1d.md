# 模块说明：`heat1d`

> 代码位置：`src/heat1d/`
> 最后核对：2026-12-12 ｜ 核对人：Piagent

## 1. 职责

- **做什么**：一维瞬态热传导的数值求解、稳定性判定、解析解对比与 L2 误差度量。
- **不做什么**：不解析命令行（`cli.py`）、不做文件导出格式决策（`cli.py` 与接口文档）、不做 GUI。
- **所属层**：计算核心（`solver.py`）；`cli.py` 属接口层。

## 2. 公共入口

| 类型 | 名称 | 说明 | 接口文档 |
| --- | --- | --- | --- |
| 函数 | `solve` | 求解并返回 `Solution` | `../interfaces/solver.md` |
| 函数 | `max_stable_dt` | 稳定步长上限 | 同上 |
| 函数 | `stability_ratio` | 计算 r | 同上 |
| 函数 | `analytic_solution` | 正弦模态解析解 | 同上 |
| 函数 | `l2_error` | 离散 L2 误差 | 同上 |
| 类 | `Solution` | 不可变结果对象 | `../interfaces/solver.md` |
| 异常 | `InvalidParameterError` | 参数越界 | 同上 |
| 异常 | `UnstableSchemeError` | 不稳定/发散 | 同上 |
| CLI | `python -m heat1d` | 摘要输出 / CSV 导出 | `../interfaces/solver.md` §4 |

## 3. 内部结构

| 文件 | 职责 | 关键类型 |
| --- | --- | --- |
| `solver.py` | 参数校验、网格、时间推进、误差工具 | `Solution`、两个异常 |
| `cli.py` | argparse、输出、退出码 | `main`、`build_parser` |
| `__init__.py` | 导出公共 API 与 `__version__` | — |
| `__main__.py` | `python -m heat1d` | — |

## 4. 依赖

| 依赖对象 | 类型 | 用途 | 是否允许新增 |
| --- | --- | --- | --- |
| `math` | 标准库 | `sin`、`exp`、`pi`、`isfinite`、`fsum` | 是 |
| `dataclasses` | 标准库 | `Solution` | 是 |
| `argparse` | 标准库 | CLI | 是 |
| 第三方库 | — | — | **否**（需 `ADR` + 审批） |

## 5. 数据与状态

| 数据 | 生命周期 | 存储位置 | 并发 |
| --- | --- | --- | --- |
| 网格 `x` | 单次调用 | `Solution.x` | 无共享 |
| 温度 `u` | 单次调用 | `Solution.u` | 无共享 |
| 模块常量 `STABILITY_LIMIT` | 进程 | 模块级只读 | 安全 |

## 6. 错误与异常

| 场景 | 处理 | 类型 | 调用方应对 |
| --- | --- | --- | --- |
| 参数越界/类型不符 | 抛错，消息含合法范围 | `InvalidParameterError` | 修正参数；CLI 返回 2 |
| r > 0.5 | 抛错，含 r/dt/dx | `UnstableSchemeError` | 减小 dt 或用自动步长；CLI 返回 3 |
| 结果非有限 | 抛错 | `UnstableSchemeError` | 检查初值/参数 |

## 7. 配置项

无配置文件。所有参数通过 `solve()` 或 CLI 传入，默认值见 `cli.build_parser`。

## 8. 测试

| 测试文件 | 覆盖内容 | 覆盖的 VER |
| --- | --- | --- |
| `tests/test_solver.py` | 解析解、稳定性、边界、参数、数值工具、非有限值 | `VER-HEAT-001..005` |
| `tests/test_cli.py` | 输出字段、退出码、版本 | `VER-HEAT-006` |

运行：

```text
python3 -m unittest discover -s tests -v
```

## 9. 性能特征

| 场景 | 复杂度/耗时 | 测量条件 | 备注 |
| --- | --- | --- | --- |
| nx=1001, t_end=0.05 | 0.0052 s | WSL2、Python 3.14.4、nsteps=112 | 目标 ≤ 2 s |

## 10. 已知限制与技术债

| 限制/债务 | 影响 | 关联 DEBT |
| --- | --- | --- |
| 纯 Python 循环，无向量化 | 大规模慢 | `DEBT-001` |
| 无步数上限 | 极小 dt 可能长跑 | `DEBT-004` |
| 仅验证正弦模态 | 空间收敛阶证据不足 | `DEBT-002` |

## 11. 变更记录

| 日期 | 变更 | 变更 ID | 备注 |
| --- | --- | --- | --- |
| 2026-12-12 | 初始实现 | CHG-20261212-001 | FTCS + 稳定性保护 |
| 2026-12-12 | 增加 CSV 导出 | CHG-20261212-002 | 仅 `cli.py` 与测试变化 |
