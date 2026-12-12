# Profile：Python 项目

> 适用：脚本、命令行工具、数据分析、算法原型。与 `agent-rules/coding-rules.md` 叠加。

---

## 1. 环境与依赖

| 项 | 规则 |
| --- | --- |
| 解释器 | 固定最低版本（如 3.11），写入 `pyproject.toml` 的 `requires-python` |
| 环境 | 每个项目独立虚拟环境（`.venv`），不装到全局 |
| 依赖声明 | `pyproject.toml`（PEP 621）；锁定文件（`uv.lock`/`requirements.txt` 带哈希） |
| 新增依赖 | 必须审批；优先标准库 |
| 禁止 | `pip install` 到系统 Python；无版本约束的依赖；从主分支直接装 git 包 |

## 2. 代码风格（强制由工具执行，不靠人工争论）

```text
格式化：ruff format（或 black）
静态检查：ruff check（含未使用导入、未定义名、简化建议）
类型检查：mypy --strict（核心模块）或 pyright
```

- 行宽 100；提交配置到仓库。
- 禁止 `from module import *`。
- 禁止可变默认参数（`def f(x=[])`）。
- 禁止裸 `except:`；捕获具体异常，必要时 `raise ... from e`。

## 3. 结构与类型

```text
src/<package>/
├── __init__.py          # 只导出公共 API
├── cli.py               # 参数解析、退出码、输出格式
├── core/                # 纯计算，无 IO、无 print
├── io/                  # 文件/网络适配
└── config.py            # 配置加载与校验
tests/
├── unit/
├── integration/
└── conftest.py
```

- 公共函数必须有类型注解；返回 `None` 显式标注。
- 数据用 `dataclass(frozen=True)` 或 `NamedTuple`，不用裸 `dict` 传业务数据。
- 模块级可变状态禁止（除非有明确理由并注释）。
- `__init__.py` 不写业务逻辑。

## 4. IO 与错误

1. 文件路径用 `pathlib.Path`；读写指定 `encoding="utf-8"`。
2. 资源用 `with`；网络/文件操作设超时。
3. CLI：机器可读结果走 stdout，诊断走 stderr；退出码区分成功/参数错误/运行失败。
4. 用户可见错误信息含：做了什么、为什么失败、怎么修。
5. 库代码不调用 `sys.exit()`；由 `cli.py` 决定退出码。
6. 数值：避免 `float` 与 `Decimal` 混用；浮点比较用 `math.isclose` 或显式容差。

## 5. 测试（pytest）

```text
pytest -q                       # 全量
pytest -q -k heat_001           # 单用例
pytest --cov=src --cov-report=term-missing
```

- 用 `tmp_path` 做文件测试，不写仓库目录。
- 断言浮点用 `pytest.approx(rel=..., abs=...)`。
- 参数化覆盖边界：`@pytest.mark.parametrize`。
- 禁止 `pytest.skip` 掩盖失败；环境缺失应在 `conftest.py` 明确报错。
- 不使用网络（除非标记 `@pytest.mark.network` 并在 CI 排除）。

## 6. 打包与版本

- 版本单一来源：`pyproject.toml` 的 `version`，代码内通过 `importlib.metadata` 读取。
- CLI 提供 `--version`，输出与包版本一致。
- 入口点用 `[project.scripts]`，不在仓库根放同名脚本副本。

## 7. 常见坑（评审重点）

| 坑 | 检查 |
| --- | --- |
| 文件未指定编码（Windows 默认 GBK） | `encoding="utf-8"` |
| `datetime.now()` 不带时区 | 用 `timezone.utc` |
| 浮点累加误差 | 用 `math.fsum` 或 Kahan |
| 可变默认参数 | 默认值用 `None` |
| 修改遍历中的列表 | 用副本或推导式 |
| 异常被 `except Exception: pass` 吞掉 | 检查日志与返回值 |
| 依赖循环导入 | 结构分层 |
| 脚本里写绝对路径 | `Path(__file__).parent` |

## 8. 交付检查

- [ ] `ruff check` 与 `ruff format --check` 通过
- [ ] `mypy`（或 pyright）对核心模块通过
- [ ] `pytest` 全量通过，覆盖率达标
- [ ] `--version` 与 `pyproject.toml` 一致
- [ ] 锁定文件已提交，干净环境可安装
- [ ] 无 `print` 留在库代码中，日志走 `logging`
- [ ] 无硬编码路径与密钥
