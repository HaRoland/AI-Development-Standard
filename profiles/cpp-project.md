# Profile：C++ 项目

> 适用：C++17/20 桌面、命令行、库项目。与 `agent-rules/coding-rules.md` 叠加使用，本文件优先（语言相关部分）。

---

## 1. 工具链（必须固定并记录版本）

| 项 | 建议 | 必须写进 |
| --- | --- | --- |
| 标准 | C++20（或项目宪法指定） | `CMakeLists.txt`、`dependencies.md` |
| 编译器 | MSVC / GCC / Clang，记录版本 | `dependencies.md` |
| 构建 | CMake ≥ 3.20，Ninja 或 MSBuild | `README.md` |
| 格式化 | clang-format（提交 `.clang-format`） | 仓库根 |
| 静态检查 | clang-tidy / 编译器警告即错误 | 构建脚本 |
| 测试 | GoogleTest / Catch2 / doctest（择一） | `dependencies.md` |

## 2. 构建配置底线

```cmake
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
# 警告：项目自有代码必须零警告
target_compile_options(<target> PRIVATE
    $<$<CXX_COMPILER_ID:MSVC>:/W4 /permissive- /utf-8>
    $<$<NOT:$<CXX_COMPILER_ID:MSVC>>:-Wall -Wextra -Wpedantic>)
```

- 禁止在头文件中 `using namespace`。
- 禁止 `#include <bits/stdc++.h>`。
- 第三方依赖通过 `find_package`/`FetchContent`（带固定 tag/哈希）引入；禁止无版本约束。
- 源文件编码 UTF-8（MSVC 需 `/utf-8`）。

## 3. 语言使用规范

| 主题 | 规则 |
| --- | --- |
| 所有权 | 优先值语义与 `std::unique_ptr`；`shared_ptr` 仅在有共享所有权理由时使用 |
| 裸指针 | 只用于非拥有观察（或遵循项目约定的 `gsl::not_null`） |
| RAII | 所有资源（内存、文件、句柄、锁）必须有 RAII 包装 |
| 异常 | 库代码用异常或 `std::expected`/错误码（项目内统一，不得混用）；`noexcept` 明确标注 |
| 常量 | `const`/`constexpr` 优先；`constexpr` 能算的不要在运行时算 |
| 类型 | 避免隐式窄化；`static_cast` 而非 C 风格转换；大小用 `std::size_t`/`std::ptrdiff_t` |
| 字符串 | `std::string_view` 作只读参数；返回所有权用 `std::string` |
| 容器 | 优先 `std::vector`；`reserve` 在已知规模时使用 |
| 数值 | 浮点比较用容差；`-ffast-math` 禁用（破坏可复现性） |
| 宏 | 仅用于条件编译与日志封装；禁止函数式宏替代函数 |
| 命名 | 类型 `PascalCase`，函数 `camelCase` 或 `snake_case`（项目内统一），成员 `m_` 前缀或后缀 `_`（择一） |

## 4. 头文件与接口

- 每个公共头文件自包含（能单独编译）。
- 用 `#pragma once` 或 include guard（项目内统一）。
- 公共 API 必须有 Doxygen 注释：`@brief @param @return @throws @note`（线程安全）。
- PImpl 用于隐藏实现细节与 ABI 稳定；不要在头文件暴露第三方类型。
- 模板实现放头文件，但要用 `static_assert` 给出清晰的约束错误。

## 5. 测试

```text
# 约定
tests/unit/test_<module>.cpp
tests/integration/test_<flow>.cpp
tests/bench/bench_<topic>.cpp
```

- 每个测试文件对应一个模块；测试名 `TestSuite.TestName`，含 VER 提示（`Heat_001_Decay`）。
- 浮点断言用 `EXPECT_NEAR`/`EXPECT_DOUBLE_EQ`，禁止 `EXPECT_EQ` 比浮点。
- 边界用例：空容器、单元素、极大/极小值、NaN/Inf 输入。
- 运行：`ctest --output-on-failure`；CI 必须开启失败即停。

## 6. 性能

- 基准用固定数据与固定编译选项；记录 CPU/内存/OS。
- 优化前必须有基线数据（`verification.md` §5）。
- 禁止为性能牺牲确定性，除非 NFR 明确允许。

## 7. 常见坑（评审重点）

| 坑 | 检查 |
| --- | --- |
| 悬垂引用（返回局部变量引用/view） | 返回类型与生命周期 |
| 迭代器失效 | 循环内修改容器 |
| 未初始化成员 | 构造函数初始化列表完整 |
| 整数溢出/无符号回绕 | 循环边界的类型 |
| 隐式拷贝大对象 | 参数按 `const&`，必要时 `std::move` |
| 异常安全 | 强/基本保证是否满足 |
| ODR 违规 | 头文件中的非 inline 定义 |
| 平台差异（`long` 宽度、路径分隔符） | 用 `std::filesystem` 与固定宽度类型 |

## 8. 交付检查

- [ ] Debug/Release 均构建通过，项目代码零警告
- [ ] 全量 `ctest` 通过
- [ ] 无未定义行为报告（ASan/UBSan 至少跑一次，若可用）
- [ ] 公共头文件可独立编译
- [ ] `dependencies.md` 与 CMake 依赖一致
- [ ] 二进制 `--version` 输出与 `VERSION` 一致
