# Profile：Qt 桌面应用

> 适用：Qt 6（Widgets 或 QML）桌面项目。与 `cpp-project.md` 叠加。
> 核心原则：**UI 与计算分离**。计算核心必须能在无 GUI 环境下测试。

---

## 1. 架构约束（强制）

```text
UI 层（Widgets/QML）      ← 只做展示与用户交互
Application 层（ViewModel/Controller） ← 状态编排、命令、校验
Core 层（纯 C++）         ← 计算、数据结构、业务规则（不得依赖 Qt GUI）
Infrastructure 层         ← 文件、网络、平台适配（通过接口被 Core 调用）
```

| 禁止 | 原因 |
| --- | --- |
| Core 包含 `<QWidget>`/`<QGuiApplication>`/`<QQmlEngine>` | 无法无头测试、耦合 UI 生命周期 |
| 在计算代码里直接弹 `QMessageBox` | 无法测试、破坏分层 |
| 在 UI 线程做长计算 | 界面冻结 |
| 用 `QtConcurrent` 后直接改 UI 控件 | 线程不安全 |
| 在 `.ui`/QML 中写业务逻辑 | 无法审查与测试 |

`QtCore`（`QString`/`QObject`/信号槽）是否允许进 Core，由项目宪法明确；默认 **Core 只用标准库**。

## 2. 线程与异步

1. 长任务放入工作线程（`QThread` + worker 对象 或 `QtConcurrent::run` + `QFutureWatcher`）。
2. 跨线程只用信号槽（`Qt::QueuedConnection`）；不得跨线程直接调用 UI 方法。
3. 提供取消机制：`std::atomic<bool>` 或 `QThread::requestInterruption()`，并在文档中说明粒度。
4. 进度上报限流（≤ 20 次/秒），避免事件队列过载。
5. 关闭窗口时等待/取消工作线程，不得直接析构运行中的线程。

## 3. 信号槽与对象生命周期

- 连接时明确 `Qt::ConnectionType`（跨线程必须 Queued）。
- 用 `QObject` 父子关系管理生命周期；`deleteLater()` 处理跨事件循环删除。
- 禁止在槽函数中 `delete this`；禁止对已删除对象发信号。
- 连接一律使用新式语法（函数指针/lambda），并在需要时传 context 对象防止悬垂。

## 4. 模型/视图

- 数据量 > 100 行使用 `QAbstractTableModel`，不要用 `QTableWidget` 逐项填充。
- 批量修改用 `beginResetModel/endResetModel` 或精确的 `dataChanged` 范围。
- 排序/过滤用 `QSortFilterProxyModel`，不在模型内手写。

## 5. 资源与国际化

- 资源用 `.qrc`；图标/字体/翻译文件纳入版本管理。
- 用户可见字符串用 `tr()`；不拼接句子（翻译会断）。
- 数字/单位按 locale 格式化；计算内部统一单位。
- 高 DPI：使用矢量图标与 `QIcon`/SVG，避免固定像素尺寸硬编码。

## 6. 配置与持久化

- 用 `QSettings` 存用户偏好；用显式格式（JSON/CSV）存业务数据。
- 配置文件带版本字段；读旧版本要有迁移或明确拒绝。
- 路径用 `QStandardPaths`，不得硬编码 `C:\...` 或用户目录。

## 7. 测试

| 层级 | 工具 | 说明 |
| --- | --- | --- |
| Core 单元测试 | GoogleTest/Catch2 | 不链接 Qt GUI，可在 CI 无头运行 |
| ViewModel 测试 | Qt Test（`QSignalSpy`） | 验证状态变化与信号 |
| UI 冒烟 | `QTest::mouseClick` 等 | 少量关键流程；避免脆弱断言 |
| 无头运行 | `QT_QPA_PLATFORM=offscreen` | CI 上必须可用 |

强制要求：

- 至少一条"无 GUI 启动核心计算"的测试，证明 Core 不依赖 UI。
- 关键交互（打开文件→计算→显示结果）有一条端到端测试或明确的手工脚本。

## 8. 构建与部署

- CMake + `find_package(Qt6 REQUIRED COMPONENTS ...)`；记录 Qt 版本。
- 部署用 `windeployqt`（Windows）/ `macdeployqt`（macOS）/ 依赖打包（Linux）。
- 发布前在**干净机器**验证：无 Qt 开发环境也能运行。
- 记录插件依赖（platforms、imageformats、styles）。

## 9. 常见坑（评审重点）

| 坑 | 检查 |
| --- | --- |
| 在非 GUI 线程创建 QWidget | 线程归属 |
| lambda 捕获 `this` 后对象已销毁 | 连接是否带 context |
| 信号重复连接（初始化多次） | 连接位置与次数 |
| 大文件加载阻塞 UI | 是否在工作线程 |
| 未设置 `Qt::AA_EnableHighDpiScaling`（Qt5） | 高分屏模糊 |
| 翻译字符串拼接 | `tr()` 用法 |
| 硬编码样式导致深色模式不可读 | 使用 palette/主题 |

## 10. 交付检查

- [ ] Core 层无 Qt GUI 依赖（构建目标可验证）
- [ ] 无头模式下测试通过
- [ ] 长任务不阻塞 UI，且有取消
- [ ] 线程安全（无跨线程 UI 访问）
- [ ] 高 DPI 与深色模式基本可用
- [ ] 干净机器可运行（部署脚本验证）
- [ ] `.ui`/QML 中无业务逻辑
