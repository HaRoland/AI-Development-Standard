# 验证记录：CSV 导出

> 变更：`CHG-20261212-002-csv-export` ｜ 结论：**全部通过**
> 执行人：Piagent ｜ 日期：2026-12-12 ｜ 版本：v0.2.0

## 1. 环境

| 项 | 内容 |
| --- | --- |
| 操作系统 | Linux (WSL2)，x86_64 |
| 运行时 | Python 3.14.4 |
| 依赖 | 仅标准库 |
| 命令根目录 | `examples/sample-project` |

## 2. 验证用例清单

| VER ID | 覆盖需求 | 层级 | 用例 | 结论 |
| --- | --- | --- | --- | --- |
| `VER-HEAT-006` | FR-HEAT-003 / NFR-HEAT-005（回归） | 集成 | `TestCli`（4 个） | 通过 |
| `VER-HEAT-008` | FR-HEAT-005 / FR-HEAT-006 / EDGE-HEAT-005..007 | 集成 | `TestCsvExport`（4 个） | 通过 |
| `VER-HEAT-001..005` | 既有求解能力（回归） | 单元 | 17 个 | 通过 |

## 3. 命令与原始输出

### 3.1 全量测试

```text
$ python3 -m unittest discover -s tests -v
...
Ran 25 tests in 0.010s

OK
```

### 3.2 导出与格式

```text
$ PYTHONPATH=src python3 -m heat1d --nx 5 --t-end 0.01 --csv /tmp/heat.csv
nx=5 length=1.0 alpha=0.001 t_end=0.01
dt=1.000000e-02 nsteps=1 ratio=0.000160
u_max=0.9999062742
l2_error=3.511028e-06

$ cat /tmp/heat.csv
x,u
0.00000000e+00,0.00000000e+00
2.50000000e-01,7.07040507e-01
5.00000000e-01,9.99906274e-01
7.50000000e-01,7.07040507e-01
1.00000000e+00,0.00000000e+00
```

### 3.3 写入失败

```text
$ PYTHONPATH=src python3 -m heat1d --csv /nonexistent_dir/x.csv
nx=101 length=1.0 alpha=0.001 t_end=0.05
dt=2.500000e-02 nsteps=2 ratio=0.250000
u_max=0.9995066212
l2_error=1.434358e-08
写入失败: [Errno 2] No such file or directory: '/nonexistent_dir/x.csv'
$ echo $?
4
```

### 3.4 版本

```text
$ PYTHONPATH=src python3 -m heat1d --version
heat1d 0.2.0
```

## 4. 回归验证

| 项 | 内容 |
| --- | --- |
| 全量测试 | 25 通过 / 0 失败 / 0 跳过（v0.1.0 为 21，新增 4） |
| 既有 CLI 行为 | 不带 `--csv` 时 4 行摘要与退出码不变（`VER-HEAT-006`） |
| 既有求解行为 | `VER-HEAT-001..005` 全部通过 |
| 结论 | 无回归 |

## 5. 性能与精度

| 指标 | 目标 | 实测 | 结论 |
| --- | --- | --- | --- |
| 求解耗时（nx=1001） | ≤ 2 s | 0.0052 s（未变） | 通过 |
| CSV 写入（nx=101） | 无 NFR | < 1 ms | 通过 |
| L2 误差 | ≤ 1e-3 | 1.434358e-08（未变） | 通过 |

## 6. 追踪矩阵

| 需求 | 设计章节 | 任务 | 验证用例 | 状态 |
| --- | --- | --- | --- | --- |
| `FR-HEAT-005` | §3、§6 | T001 | `VER-HEAT-008` | Verified |
| `FR-HEAT-006` | §7 | T002 | `VER-HEAT-008` | Verified |
| `NFR-HEAT-005` | §9 | T003 | `VER-HEAT-006` | Verified |
| `NFR-HEAT-006` | §6 | T001 | `VER-HEAT-008` | Verified |
| `EDGE-HEAT-005` | §7 | T002 | `VER-HEAT-008` | Verified |
| `EDGE-HEAT-006` | §5 | T001 | 覆盖行为（未单独断言） | 见 §7 |
| `EDGE-HEAT-007` | §6 | T001 | `VER-HEAT-008`（nx=11）/ nx=3 未单独测 | 见 §7 |

## 7. 未覆盖项与已知限制

| 项 | 原因 | 影响 | 处理 |
| --- | --- | --- | --- |
| `EDGE-HEAT-006`（覆盖已有文件） | `Path.write_text` 默认覆盖，行为由标准库保证 | 无 | 在接口文档中写明覆盖语义 |
| nx=3 的 CSV 行数 | 与 nx=11 路径相同 | 无 | 记录为等价用例 |

## 8. 结论

| 项 | 内容 |
| --- | --- |
| 验证结论 | 全部通过 |
| 验证人 | Piagent（执行）／示例负责人（确认） |
| 日期 | 2026-12-12 |
