# 验证记录：Heat1D 求解器

> 变更：`CHG-20261212-001-heat1d-solver` ｜ 结论：**全部通过**
> 执行人：Piagent ｜ 日期：2026-12-12 ｜ 代码版本：v0.1.0（示例仓库无 git 提交，按文件快照）

## 1. 验证环境

| 项 | 内容 |
| --- | --- |
| 操作系统 | Linux (WSL2)，x86_64 |
| 运行时 | Python 3.14.4 |
| 依赖 | 仅标准库 |
| 构建类型 | 解释执行，无编译 |
| 命令根目录 | `examples/sample-project` |

## 2. 验证用例清单

| VER ID | 覆盖需求 | 层级 | 用例 | 期望 | 实际 | 结论 |
| --- | --- | --- | --- | --- | --- | --- |
| `VER-HEAT-001` | FR-HEAT-001 / AC-HEAT-001 | 单元 | `TestDecayAgainstAnalytic.test_sine_mode_decay_matches_analytic` | 返回 101 值、有限 | 通过 | 通过 |
| `VER-HEAT-002` | FR-HEAT-002 / EDGE-HEAT-002 / AC-HEAT-002 | 单元 | `TestStabilityGuard.*`（3 个） | r>0.5 抛 `UnstableSchemeError`；r=0.5 接受 | 通过 | 通过 |
| `VER-HEAT-003` | FR-HEAT-004 / AC-HEAT-005 | 单元 | `TestBoundaryAndInitialConditions.*`（2 个） | 边界恒为 0 | 通过 | 通过 |
| `VER-HEAT-004` | EDGE-HEAT-001 / EDGE-HEAT-004 / NFR-HEAT-004 | 单元 | `TestParameterValidation.*`（6 个） | 非法参数抛 `InvalidParameterError` | 通过 | 通过 |
| `VER-HEAT-005` | NFR-HEAT-001 / NFR-HEAT-003 / EDGE-HEAT-003 | 单元 | `TestNumerics.*`（4 个） | 误差定义正确、结果可复现、非有限值被拒绝 | 通过 | 通过 |
| `VER-HEAT-006` | FR-HEAT-003 / AC-HEAT-003 | 集成 | `TestCli.*`（3 个） | 输出 5 字段、退出码 0/2、`--version` | 通过 | 通过 |
| `VER-HEAT-007` | NFR-HEAT-002 | 性能 | 见 §5 | nx=1001 ≤ 2 s | 0.0052 s | 通过 |

用例总数 21，全部通过（见 §3 原始输出）。

## 3. 命令与原始输出

### 3.1 全量测试

```text
$ python3 -m unittest discover -s tests -v
test_default_run_prints_summary (test_cli.TestCli.test_default_run_prints_summary) ... ok
test_invalid_parameter_exit_code (test_cli.TestCli.test_invalid_parameter_exit_code) ... ok
test_safety_one_is_accepted_at_limit (test_cli.TestCli.test_safety_one_is_accepted_at_limit) ... ok
test_version_flag (test_cli.TestCli.test_version_flag) ... ok
test_boundaries_are_zero (test_solver.TestBoundaryAndInitialConditions.test_boundaries_are_zero) ... ok
test_uniform_initial_profile_relaxes_to_zero (...) ... ok
test_center_value_matches_analytic_at_center (...) ... ok
test_sine_mode_decay_matches_analytic (...) ... ok
test_l2_error_known_value (...) ... ok
test_l2_error_zero_for_identical_series (...) ... ok
test_solution_is_reproducible (...) ... ok
test_non_finite_initial_is_reported (...) ... ok
test_dt_greater_than_t_end_rejected (...) ... ok
test_initial_length_mismatch (...) ... ok
test_invalid_safety (...) ... ok
test_non_positive_alpha (...) ... ok
test_non_positive_t_end (...) ... ok
test_nx_too_small (...) ... ok
test_auto_step_is_stable (...) ... ok
test_max_stable_dt_gives_ratio_half (...) ... ok
test_ratio_above_limit_raises (...) ... ok

----------------------------------------------------------------------
Ran 21 tests in 0.003s

OK
```

### 3.2 CLI

```text
$ PYTHONPATH=src python3 -m heat1d
nx=101 length=1.0 alpha=0.001 t_end=0.05
dt=2.500000e-02 nsteps=2 ratio=0.250000
u_max=0.9995066212
l2_error=1.434358e-08
```

### 3.3 非法参数

```text
$ PYTHONPATH=src python3 -m heat1d --nx 2
参数错误: nx 必须 >= 3（至少一个内部节点）
$ echo $?
2
```

## 4. 回归验证

| 项 | 内容 |
| --- | --- |
| 全量测试 | 21 通过 / 0 失败 / 0 跳过 |
| 既有功能回归 | 不适用（首次交付） |
| 兼容性 | 无既有接口 |
| 结论 | 无回归 |

## 5. 性能与精度

| 指标 | 目标 | 实测 | 环境/规模 | 结论 |
| --- | --- | --- | --- | --- |
| L2 误差（算例 A） | ≤ 1e-3 | 1.434358e-08 | nx=101, t=0.05 | 通过（优于目标 5 个数量级） |
| 耗时 | ≤ 2 s | 0.0052 s | nx=1001, t=0.05, nsteps=112, r=0.446429 | 通过 |
| 峰值温度 | ≈ exp(-απ²t)=0.99951 | 0.9995066212 | nx=101 | 通过 |
| 确定性 | 逐值一致 | 两次运行 `u` 元组相等 | nx=31 | 通过 |

### 5.1 误差说明（诚实记录）

误差远小于 1e-3，原因是：正弦模态是离散 Laplace 算子的特征函数，空间离散误差为 0，
误差主要来自时间积分（O(dt²)）。因此本算例验证的是**时间推进与边界处理的正确性**，
并不能证明任意初值下的空间收敛性。该限制已记录在 §7。

### 5.2 网格细化观察（非验收项）

| nx | L2 误差 | nsteps | 说明 |
| --- | --- | --- | --- |
| 51 | 2.870e-08 | 1 | dt=0.045 时仅 1 步，时间误差偏大 |
| 101 | 1.434e-08 | 2 | — |
| 201 | 1.004e-08 | 5 | — |
| 401 | 2.988e-09 | 18 | 误差随 dt 减小而下降，符合预期 |

## 6. 追踪矩阵

| 需求 | 设计章节 | 任务 | 验证用例 | 状态 |
| --- | --- | --- | --- | --- |
| `FR-HEAT-001` | §3.1、§6 | T001、T002 | `VER-HEAT-001` | Verified |
| `FR-HEAT-002` | §12.5、§8 | T003 | `VER-HEAT-002` | Verified |
| `FR-HEAT-003` | §3.2、§11 | T006 | `VER-HEAT-006` | Verified |
| `FR-HEAT-004` | §5、§8 | T004 | `VER-HEAT-003`、`VER-HEAT-004` | Verified |
| `NFR-HEAT-001` | §12.6 | T005 | `VER-HEAT-005` | Verified |
| `NFR-HEAT-002` | §9 | T007 | `VER-HEAT-007` | Verified |
| `NFR-HEAT-003` | §4 | T002 | `VER-HEAT-005` | Verified |
| `NFR-HEAT-004` | §8 | T004 | `VER-HEAT-004` | Verified |
| `EDGE-HEAT-001` | §8 | T004 | `VER-HEAT-004` | Verified |
| `EDGE-HEAT-002` | §12.5 | T003 | `VER-HEAT-002` | Verified |
| `EDGE-HEAT-003` | §8 | T002 | `VER-HEAT-005` | Verified |
| `EDGE-HEAT-004` | §6 | T004 | `VER-HEAT-004` | Verified |

无孤儿任务、无孤儿验证用例。

## 7. 未覆盖项与已知限制

| 项 | 原因 | 影响 | 后续处理 |
| --- | --- | --- | --- |
| 空间收敛阶未验证 | 正弦模态空间误差为 0 | 不适用于非光滑初值 | 后续变更引入制造解（MMS） |
| 未在原生 Windows 运行 | 示例在 WSL2 下验证 | 纯标准库，预期一致 | 首次在 Windows 运行后补记 |

## 8. 结论

| 项 | 内容 |
| --- | --- |
| 验证结论 | 全部通过 |
| 验证人 | Piagent（执行）／示例负责人（确认） |
| 日期 | 2026-12-12 |
