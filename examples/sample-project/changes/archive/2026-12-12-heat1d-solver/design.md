# 技术设计：Heat1D 一维热传导求解器

> 变更：`CHG-20261212-001-heat1d-solver` ｜ 前置：`requirements.md`（A1 已批准）
> 状态：`Approved` ｜ 决策人：项目负责人 + ChatGPT ｜ 起草：Piagent

---

## 1. 设计目标与约束

| 项 | 内容 |
| --- | --- |
| 对应需求 | `FR-HEAT-001..004`、`NFR-HEAT-001..004` |
| 设计目标 | 正确、可验证、稳定边界明确、零第三方依赖 |
| 约束 | Python 3.11+；仅标准库；单文件核心 ≤ 300 行 |
| 明确不做 | 隐式格式、非均质、二维、Neumann 边界 |

## 2. 方案比较与选择

| 方案 | 思路 | 优点 | 缺点/风险 | 结论 |
| --- | --- | --- | --- | --- |
| A：FTCS 显式 | 前向 Euler + 中心差分 | 实现简单、每步 O(N)、易验证 | 条件稳定（r ≤ 0.5） | **选定** |
| B：Crank–Nicolson | 时间平均 + 隐式 | 无条件稳定、二阶时间精度 | 需三对角求解，代码量 ×3 | 否决（超出示例范围） |
| C：引入 scipy | 调用现成求解器 | 省事 | 依赖、黑盒、无法演示稳定性 | 否决（`ADR-0002`） |

选择依据：本示例的目的是**演示验证方法**，A 的稳定性约束恰好提供了可测试的边界行为。
详见 `decisions/ADR-0001-ftcs-explicit-scheme.md`。

## 3. 总体设计

### 3.1 结构

```text
src/heat1d/
├── __init__.py    # 公共 API 导出
├── solver.py      # 纯计算：参数校验、网格、时间推进、误差度量
├── cli.py         # 参数解析、输出格式、退出码
└── __main__.py    # python -m heat1d 入口
```

依赖方向：`cli → solver`（单向）；`solver` 不依赖 CLI、不写文件、不打印。

### 3.2 模块划分

| 模块 | 职责 | 输入 | 输出 | 新增/修改 |
| --- | --- | --- | --- | --- |
| `solver.solve` | 时间推进求解 | 网格/物性参数/初值 | `Solution` | 新增 |
| `solver.max_stable_dt` | 计算稳定步长上限 | α、dx、安全系数 | dt | 新增 |
| `solver.stability_ratio` | 计算 r | α、dt、dx | r | 新增 |
| `solver.analytic_solution` | 解析解（参考解） | x、t、α、L | u | 新增 |
| `solver.l2_error` | 离散 L2 误差 | 两个序列、dx | 标量 | 新增 |
| `cli.main` | 参数解析与输出 | argv | 退出码 | 新增 |

### 3.3 处理流程

| 步骤 | 动作 | 失败处理 |
| --- | --- | --- |
| 1 | 校验参数（类型/范围） | `InvalidParameterError`，消息含合法范围 |
| 2 | 计算 dx、dt、nsteps | dt > t_end → `InvalidParameterError` |
| 3 | 计算 r 并与 0.5 比较 | 超限 → `UnstableSchemeError` |
| 4 | 初始化 u（默认正弦或用户给定） | 长度不符 → `InvalidParameterError` |
| 5 | 施加 Dirichlet 边界（置 0） | — |
| 6 | 时间循环：内部节点更新 → 重置边界 | 出现非有限值 → `UnstableSchemeError` |
| 7 | 返回 `Solution`（含 t_final） | — |

## 4. 数据结构

`Solution`（`@dataclass(frozen=True)`）

| 字段 | 类型 | 含义 | 不变量 |
| --- | --- | --- | --- |
| `x` | `tuple[float, ...]` | 节点坐标 | 长度 = nx，严格递增，`x[0]=0` |
| `u` | `tuple[float, ...]` | 节点温度 | 长度 = nx，全部有限，`u[0]=u[-1]=0` |
| `dt` | `float` | 实际步长 | > 0 |
| `nsteps` | `int` | 步数 | ≥ 1 |
| `ratio` | `float` | r = α dt/dx² | (0, 0.5] |
| `t_final` | `float` | nsteps·dt | ≥ t_end |

使用 `tuple` 而非 `list`：结果不可变，避免调用方误改；同时保证可哈希与可比较（确定性测试）。

## 5. 接口设计

| 接口 | 签名 | 语义 | 前置 | 后置 | 错误 |
| --- | --- | --- | --- | --- | --- |
| `solve` | `solve(nx=101, length=1.0, alpha=1e-3, t_end=0.05, safety=0.9, dt=None, initial=None) -> Solution` | 求解并返回结果 | 参数合法 | 返回满足不变量的 `Solution` | `InvalidParameterError`、`UnstableSchemeError` |
| `max_stable_dt` | `max_stable_dt(alpha, dx, safety=1.0) -> float` | 返回 0.5·safety·dx²/α | α>0, dx>0, 0<safety≤1 | 返回值使 r ≤ 0.5 | `InvalidParameterError` |
| `stability_ratio` | `stability_ratio(alpha, dt, dx) -> float` | 计算 r | dx>0 | — | `InvalidParameterError` |
| `analytic_solution` | `analytic_solution(x, t, alpha, length) -> float` | 正弦模态解析解 | length>0 | — | 除零（length=0）由调用方保证 |
| `l2_error` | `l2_error(u_num, u_ref, dx) -> float` | 离散 L2 范数 | 长度一致、dx>0 | ≥ 0 | `InvalidParameterError` |

线程安全：所有函数无共享可变状态，可并发调用（纯函数式）。

## 6. 算法与计算流程

| 项 | 内容 |
| --- | --- |
| 方法 | FTCS（Forward-Time Central-Space） |
| 选择依据 | 实现简单、每步 O(N)、稳定边界可解析推导 |
| 复杂度 | 时间 O(nsteps·N)，空间 O(N) |
| 输入前提 | α、dx、dt 满足 r ≤ 0.5 |
| 终止条件 | 执行 nsteps 步（固定步数，非迭代收敛） |
| 失败判定 | r > 0.5；结果出现 NaN/Inf |

计算步骤：

1. `dx = L/(nx-1)`；
2. 若未给定 dt：`dt = 0.5·safety·dx²/α`，`nsteps = ceil(t_end/dt)`，`dt = t_end/nsteps`；
   若给定 dt：`nsteps = ceil(t_end/dt)`，dt 保持不变；
3. 校验 `r = α·dt/dx² ≤ 0.5`；
4. 初始化 `u`，施加边界；
5. 对每一步、每个内部节点：`u_i^{n+1} = u_i^n + r(u_{i+1}^n - 2u_i^n + u_{i-1}^n)`；
6. 每步后重置边界为 0；
7. 返回结果。

> 设计注意：给定 dt 时**不得**把它放大到 t_end/nsteps（否则稳定性检查失效）。
> 这是实现过程中修正的一处设计缺陷，记录于 `tasks.md` §6 决策日志。

## 7. 依赖关系

| 依赖 | 用途 | 版本 | 审批 |
| --- | --- | --- | --- |
| Python 标准库（`math`、`dataclasses`、`argparse`） | 数学函数、数据类、CLI | 3.11+ | 不需要（标准库） |

不新增任何第三方依赖（`ADR-0002`）。

## 8. 异常处理与降级

| 场景 | 检测方式 | 处理 | 用户可见结果 |
| --- | --- | --- | --- |
| 参数越界 | 入口显式检查 | 抛 `InvalidParameterError` | CLI 打印"参数错误: …"，退出码 2 |
| r 超限 | 计算后比较 | 抛 `UnstableSchemeError` | CLI 打印"不稳定: …"，退出码 3 |
| 发散 | 结果有限性检查 | 抛 `UnstableSchemeError` | 同上 |
| 无降级 | — | 不返回"近似成功"结果 | — |

## 9. 性能设计

| 项 | 内容 |
| --- | --- |
| 目标 | nx=1001、t_end=0.05 ≤ 2 s（`NFR-HEAT-002`） |
| 关键路径 | 内部节点双重循环（Python 层） |
| 手段 | 局部变量缓存 `previous`、避免每步重建列表、`fsum` 汇总误差 |
| 内存 | O(N)，nx=1001 约 2×8 KB |
| 测量 | 同机单次 `perf_counter`，记录 nsteps 与 r |

## 10. 安全性 / 健壮性

- 输入校验集中在 `solve` 入口，CLI 不重复校验；
- 禁止 `dt > t_end`（语义含糊，`EDGE-HEAT-004`）；
- 所有输出值检查有限性；
- 无文件、网络、子进程操作。

## 11. 测试方案

| 层级 | 范围 | 用例 | 命令 |
| --- | --- | --- | --- |
| 单元 | 解析解对比、稳定性、边界、参数、数值工具 | `VER-HEAT-001..005` | `python -m unittest discover -s tests -v` |
| 集成/CLI | 参数解析、输出、退出码 | `VER-HEAT-006` | 同上 |
| 性能 | nx=1001 单次耗时 | `VER-HEAT-007` | 见 `verification.md` §5 |

## 12. 数学附录

### 12.1 符号表

| 符号 | 含义 | 单位 | 取值范围 |
| --- | --- | --- | --- |
| `u(x,t)` | 温度 | K（相对值） | 有限实数 |
| `α` | 热扩散系数 | m²/s | > 0 |
| `L` | 区域长度 | m | > 0 |
| `N` | 节点数 | 个 | ≥ 3 |
| `dx` | 空间步长 `L/(N-1)` | m | > 0 |
| `dt` | 时间步长 | s | > 0 |
| `r` | 稳定性比值 `αdt/dx²` | — | (0, 0.5] |

### 12.2 控制方程

```text
∂u/∂t = α ∂²u/∂x²,       0 < x < L,  t > 0
u(0,t) = u(L,t) = 0                      (Dirichlet)
u(x,0) = sin(πx/L)                       (默认初值)
```

### 12.3 离散化

```text
空间：中心差分   ∂²u/∂x² ≈ (u_{i+1} - 2u_i + u_{i-1}) / dx²
时间：前向 Euler  ∂u/∂t   ≈ (u_i^{n+1} - u_i^n) / dt

合成（FTCS）：
u_i^{n+1} = u_i^n + r (u_{i+1}^n - 2u_i^n + u_{i-1}^n),  r = α dt / dx²
```

截断误差：时间 O(dt)，空间 O(dx²)。

### 12.4 假设与适用范围

| 假设 | 含义 | 违反后果 |
| --- | --- | --- |
| 均质、常物性 | α 与 x,t 无关 | 需变系数格式 |
| 无内热源 | 方程右端无源项 | 需增加源项离散 |
| 一维 | 无横向传热 | 结果不适用 |
| 线性边界为零 | Dirichlet 齐次 | 非齐次需叠加稳态解 |

### 12.5 稳定性

von Neumann 分析：设 `u_i^n = G^n e^{ik i dx}`，代入得

```text
G = 1 - 4r sin²(k dx / 2)
|G| ≤ 1  ⇔  0 ≤ r ≤ 1/2
```

因此稳定条件：`dt ≤ dx²/(2α)`。本实现取安全系数 0.9（`safety=0.9`），
使 r ≈ 0.45，留出 `t_end/nsteps` 取整带来的余量。

### 12.6 精度要求与误差度量

| 度量 | 定义 | 目标 |
| --- | --- | --- |
| L2 误差 | `sqrt(Σ(u_i - u_i^ref)² · dx)` | ≤ 1e-3（`NFR-HEAT-001`） |
| 中心点误差 | `abs(u_center - u_ref_center)` | ≤ 1e-3 |

容差依据：正弦模态是离散 Laplace 算子的特征函数，空间离散无误差；
时间积分误差量级 `O(α k² dt²) ≈ 6e-8`（k=π，dt=0.025）。取 1e-3 覆盖参数变化。

### 12.7 参考算例

| 算例 | 输入 | 参考解 | 容差 | 来源 |
| --- | --- | --- | --- | --- |
| A | nx=101, L=1, α=1e-3, t=0.05 | `exp(-απ²t)·sin(πx)` | 1e-3 | 分离变量法（教材标准解） |
| B | nx=21, 常值初值 1.0, t=300 | 无闭式解，检查单调衰减与边界为 0 | 定性 | 设计推导 |

### 12.8 正确性验证方法

1. 解析解对比（算例 A）；
2. 稳定性边界测试：r=0.5 接受、r=0.6 拒绝；
3. 边界与不变量检查：`u[0]=u[-1]=0`；
4. 确定性：同参数两次运行逐值相等；
5. 网格细化观察（可选）：误差随 dt 减小而下降。

## 13. 设计变更记录

| 日期 | 变更 | 原因 | 影响 |
| --- | --- | --- | --- |
| 2026-12-12 | 初稿 | — | — |
| 2026-12-12 | 给定 dt 时不再按 t_end 重算放大 | 原逻辑会绕过稳定性检查 | `solve` 增加 `t_final` 字段 |

## 14. 审批（A2 技术方案确认）

| 角色 | 姓名 | 结论 | 日期 | 备注 |
| --- | --- | --- | --- | --- |
| 项目负责人 | 示例负责人 | 批准 | 2026-12-12 | 同意 FTCS + 仅标准库 |
| 技术论证 | ChatGPT | 批准 | 2026-12-12 | 稳定性与容差依据成立 |
