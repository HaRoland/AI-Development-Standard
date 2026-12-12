# 集成：Piagent

> 适用版本：Pi 1.5.2（本机实测安装版本）
> 事实来源：`~/.pi/agent/install/releases/1.5.2/node_modules/@earendil-works/pi-coding-agent/docs/` 下的 `configuration.md`、`prompt-templates.md`、`skills.md`、`extensions.md`、`settings.md`、`slash-commands.md`、`cli.md`、`security.md`。
> 原则：**只使用已核实的能力**。本文件不假设 Pi 存在配置文件之外的 Hook、命令或技能机制。

---

## 1. 关键事实（决定适配方式）

| 问题 | 已核实结论 | 对本标准的意义 |
| --- | --- | --- |
| Pi 是否读取 `AGENTS.md`？ | 是。从 agent 目录、工作目录及其父目录加载 `AGENTS.md` / `AGENTS.MD` / `CLAUDE.md`；同目录 `AGENTS.override.md` 覆盖。**上下文文件加载不需要项目信任**。 | 项目根的 `AGENTS.md` 自动成为入口，无需额外配置。 |
| 能否关闭？ | `--no-context-files` 关闭 `AGENTS.md` / `CLAUDE.md` 发现（仅调试时使用）。 | 正常使用不要关闭。 |
| 是否有项目级配置目录？ | 有：`.pi/`（`settings.json`、`skills/`、`prompts/`、`extensions/`、`SYSTEM.md`、`APPEND_SYSTEM.md`）。**项目配置在项目信任后才加载**。 | 可以把提示词与技能放进项目 `.pi/`，随项目移动。 |
| 提示词机制？ | Markdown + YAML frontmatter，文件名即命令名，支持 `$1`、`$@`、`$ARGUMENTS`、`${1:-默认}`。新增后需 `/reload`。 | `prompts/*.md` 可直接复制到 `.pi/prompts/`，用 `/implementation` 等命令调用。 |
| 技能机制？ | 目录 + `SKILL.md`（Agent Skills 规范），`/skill:name` 强制调用。 | 可把"标准工作流"封装为一个技能。 |
| 扩展机制？ | `.pi/extensions/*.ts|js`，可注册命令/工具、监听事件（如 `input`、tool 事件）。 | **不依赖扩展**：本标准的门禁通过提示词 + 人工审批实现。需要机械化拦截时可另写扩展，但不在本标准强制范围。 |
| 是否有 Hook 配置项？ | 未发现独立"hook 配置文件"；事件通过扩展 API 订阅。 | 不声称存在 `.pi/hooks.yml` 之类机制。 |
| 项目信任？ | 首次进入项目需 `/trust`；`.pi/` 内资源（提示词、技能、扩展）在信任后可用。 | 首次使用提示词前执行 `/trust`。 |

## 2. 接入步骤

### 2.1 新项目（推荐）

初始化时加上 `-WithPiAdapter`：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File D:\COD\AI-Development-Standard\scripts\init-project.ps1 `
  -TargetPath D:\COD\MyProject -ProjectName MyProject -WithPiAdapter
```

生成：

```text
MyProject/
├── AGENTS.md                      # Pi 自动加载
└── .pi/
    ├── prompts/*.md               # 10 个环节提示词 → /new-project 等命令
    ├── skills/ai-sdd/SKILL.md     # 标准工作流技能
    └── README.md                  # 信任与重载说明
```

打开 Pi 后：

```text
/trust          # 授予项目信任（只需一次）
/reload         # 加载 .pi/prompts 与 .pi/skills
```

### 2.2 已有项目（手动）

```powershell
# 1) AGENTS.md 放到项目根（或让 Pi 从父目录继承）
# 2) 提示词
New-Item -ItemType Directory -Force .pi\prompts | Out-Null
Copy-Item D:\COD\AI-Development-Standard\prompts\*.md .pi\prompts\
# 3) 技能（可选）
New-Item -ItemType Directory -Force .pi\skills\ai-sdd | Out-Null
Copy-Item D:\COD\AI-Development-Standard\scaffold\pi-skill\SKILL.md .pi\skills\ai-sdd\SKILL.md
```

> 全局方式（会把绝对路径写进用户设置，属于修改全局 AI 配置）：在 `~/.pi/agent/settings.json` 的 `prompts` 数组加入标准仓库 `prompts/` 的绝对路径。**本标准不自动执行这一步**，需要时由用户手动决定。

## 3. 一个任务的完整 Pi 交互

```text
# 1. 进入项目
cd D:\COD\MyProject
pi

# 2. 首次：信任 + 重载
/trust
/reload

# 3. 选环节（提示词会加载对应工作流与门禁要求）
/requirements-analysis 增加 CSV 导出，能力代码 CLI

# 4. 评审通过后（人工批准 A1/A2/A3）

/implementation CHG-20261212-002-csv-export
# → Agent 逐任务执行，每任务输出：改动/验证/门禁 G2 结论/下一步

# 5. 验证
/verification CHG-20261212-002-csv-export

# 6. 评审（另开新会话，避免自批）
/code-review CHG-20261212-002-csv-export

# 7. 发布
/release 0.2.0 CHG-20261212-002-csv-export
```

## 4. 如何暂停并请求人工审批

Pi 没有"审批中断"内置机制，因此靠**提示词约束 + 明确的停止输出**实现：

在 `prompts/*.md` 中统一要求 Agent 在以下情形**停止并输出待批准清单**：

- A1/A2/A3 未签署；
- 需要修改"修改范围"之外的文件；
- 需要新增/升级依赖；
- 需要修改公共接口、算法、架构；
- 测试与需求冲突。

Agent 的正确行为是输出：

```text
## 待批准（暂停执行）
| 事项 | 依据 | 需要谁批 | 批准后我将做什么 |
```

然后**不再写代码**。用户在下一轮回复"批准 A2"即可继续。

## 5. 如何接收 Spec 与 Tasks

Pi 没有"工单系统"，Spec/Tasks 都以文件形式在仓库内，因此约定如下：

| 环节 | 输入 | 提示词中的约束 |
| --- | --- | --- |
| 需求 | `changes/<CHG-ID>/requirements.md`（或新建） | 只读基线 + 读取 `FR/NFR` 编号，禁止改需求 |
| 设计 | `design.md` + `decisions/` | 只实现已批准设计，发现矛盾即停止 |
| 任务 | `tasks.md` 的 `T###` 行 | 一次只执行一个任务；只改"修改范围"内文件 |
| 验证 | `verification.md` + `quality/gates/` | 粘贴真实命令输出 |

执行前必须回显：任务 ID、对应需求、将改文件、验证命令、依据的设计章节（`prompts/implementation.md` 第 1 步）。

## 6. 进度报告与最终交付报告

### 6.1 每个任务的进度报告

```text
## T00x <标题>
改动: <文件 (+增/-删)>
验证: <命令> → 通过 x / 失败 y
门禁 G2: 通过 / 未通过（原因）
偏差: 无 / <说明 + 是否需重新审批>
下一步: <T00y / 进入 G3>
```

同时写入 `tasks.md` §5 执行日志（防上下文压缩丢状态）。

### 6.2 最终交付报告（任务/变更结束时）

```text
## 交付报告：<CHG-ID>（<标题>）
### 范围
- 需求：FR-...（已实现/未实现）
- 任务：n/n Verified
### 改动
- 新增/修改/删除的文件清单
### 验证
- 构建：<命令> → 结果
- 测试：<命令> → x 通过 / y 失败 / z 跳过
- 性能/精度：实测值 vs 目标
### 一致性
- G3/G4 结论与报告路径
- 追踪矩阵：无断链 / 存在的断链
### 文档同步
- 更新的 knowledge/、interfaces/、CHANGELOG、ADR
### 未完成 / 待决定
- 逐条列出，注明需要谁决定
### 归档
- Delta 已合并到 <基线路径>；归档目录 <路径>
```

报告必须包含真实数值与命令；缺证据的结论视为未完成。

## 7. 进度与状态如何保持

Pi 支持会话压缩（`/compact`）与长会话，但**不要把状态只放在对话里**：

| 状态 | 落盘位置 |
| --- | --- |
| 当前任务与进度 | `changes/<id>/tasks.md`（状态 + 执行日志） |
| 验证结果 | `changes/<id>/verification.md` |
| 偏差与决策 | `tasks.md` §6 决策日志 |
| 上下文摘要 | `AGENTS.md` 保持精简；细节在 `knowledge/` |

新会话开始时，Agent 只需读 `AGENTS.md` → 当前变更目录 → 相关模块文档，即可恢复状态。

## 8. 机械化检查的边界（诚实说明）

| 想要 | Pi 能否直接做到 | 现实做法 |
| --- | --- | --- |
| 自动阻止"未审批就编码" | 不能（无内置审批门） | 提示词约束 + 人工审查提交内容 + G1 报告 |
| 自动校验占位符/文件完整性 | 不能内置 | 运行 `scripts/validate-standard.ps1` 或项目内脚本 |
| 提交前自动跑测试 | 不能内置 | 在提示词中要求执行并把输出贴进 `verification.md` |
| 阻止删除测试 | 不能内置 | 评审规则 + `git diff` 检查（`review-rules.md`） |
| 加载项目规则 | 能（`AGENTS.md`） | 保持 AGENTS.md 精简准确 |
| 复用提示词 | 能（`.pi/prompts`） | 初始化时复制 |

若需要真正的硬拦截，可写 Pi 扩展订阅 `tool` 事件（例如拦截对测试文件的删除、拦截 `pip install`）。这属于**可选增强**，需单独设计、评审与测试，不在本标准默认交付范围内——避免"未验证的自动化"。

## 9. 常见问题

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `/implementation` 命令不存在 | 未 `/reload` 或未信任项目 | `/trust` → `/reload` |
| Agent 不读 `AGENTS.md` | 用了 `--no-context-files`，或不在项目目录下启动 | 去掉该参数，`cd` 到项目根 |
| 提示词没有出现 | 文件不在 `.pi/prompts/` 或 `prompts` 设置未指向 | 检查路径与 `settings.json` |
| Agent 仍在未审批时编码 | 提示词被忽略/G1 未执行 | 明确回复"停止，先输出待批准清单"；检查 `prompts/implementation.md` 前置检查段 |
| 上下文被压缩后丢失进度 | 状态只在对话中 | 要求 Agent 先读 `tasks.md` 执行日志再继续 |
