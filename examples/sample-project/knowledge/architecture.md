# 架构：Heat1D Sample

> 最后核对：2026-12-12 ｜ 核对人：Piagent
> 关联：`constitution.md` 第 3 章

## 1. 系统上下文

```text
用户/脚本
   │  argv
   ▼
CLI (cli.py)  ──调用──▶  求解核心 (solver.py)  ──▶  结果对象 Solution
   │                          │
   │ stdout (摘要)            └── 解析解 / 误差工具（同模块，纯函数）
   ▼
终端 / 管道
```

无外部系统、无网络、无数据库。

## 2. 组件划分

| 组件 | 位置 | 职责 | 允许依赖 |
| --- | --- | --- | --- |
| 求解核心 | `src/heat1d/solver.py` | 参数校验、网格、时间推进、误差度量 | Python 标准库 |
| CLI | `src/heat1d/cli.py` | 参数解析、输出格式、退出码 | `solver`、`argparse` |
| 包入口 | `src/heat1d/__init__.py` | 导出公共 API | `solver` |
| 模块入口 | `src/heat1d/__main__.py` | `python -m heat1d` | `cli` |

## 3. 分层与依赖方向

```text
cli / __main__      （接口层）
      │  单向
      ▼
solver              （纯计算核心，无 IO、无打印）
```

### 3.1 禁止的依赖

- `solver.py` 不得导入 `cli`、`argparse`、`sys.stdout`；
- `solver.py` 不得读写文件、不得访问网络；
- 检查方式：`grep -n "import" src/heat1d/solver.py` 仅允许 `math`、`dataclasses`、`typing`。

## 4. 关键数据流

### 4.1 一次求解请求

| 步骤 | 组件 | 输入 | 输出 | 失败处理 |
| --- | --- | --- | --- | --- |
| 1 | `cli.main` | argv | 参数字典 | 参数错误 → 退出码 2 |
| 2 | `solver.solve` | 参数 | `Solution` | `InvalidParameterError` / `UnstableSchemeError` |
| 3 | `cli.main` | `Solution` | stdout 文本 | — |
| 4 | 调用方 | stdout | — | 退出码 0/2/3 |

## 5. 横切关注点

| 关注点 | 入口 | 规则 |
| --- | --- | --- |
| 错误码 | `cli.EXIT_*` | 0 成功、2 参数错误、3 不稳定 |
| 日志 | 无（示例不引入日志框架） | CLI 只输出结果摘要；诊断走 stderr |
| 配置 | CLI 参数 | 无配置文件；默认值集中在 `build_parser` |
| 并发 | 无 | 纯函数，无共享状态 |
| 性能计时 | `verification.md`（外部脚本） | 不进入产品代码 |

## 6. 构建与运行

| 项 | 内容 |
| --- | --- |
| 构建 | 无需构建（源码直接运行） |
| 运行 | `PYTHONPATH=src python3 -m heat1d` |
| 测试 | `python3 -m unittest discover -s tests -v` |
| 支持平台 | 任意 Python 3.11+ 平台（已在 WSL2/3.14.4 验证） |

## 7. 架构决策索引

| ADR | 主题 | 状态 |
| --- | --- | --- |
| `ADR-0001` | FTCS 显式格式 | Accepted |
| `ADR-0002` | 仅标准库 | Accepted |

## 8. 已知风险

| ID | 风险 | 影响 | 缓解 |
| --- | --- | --- | --- |
| `RISK-001` | 用户设置过小步长导致步数巨大 | 运行时间长 | 错误信息与文档给出自动步长；后续可加步数上限 |
| `RISK-002` | 大规模（>1e6 节点）性能不足 | 不适用 | 已在 `DEBT-001` 登记触发条件 |
