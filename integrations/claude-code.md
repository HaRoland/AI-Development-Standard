# 集成：Claude Code

> 说明：Claude Code 的记忆文件约定为 `CLAUDE.md`（用户级与项目级）。**不要假设它原生读取 `AGENTS.md`**；若你希望单一入口，用第 2 节的链接方式，并以你所装版本的行为为准。
> 本文件只描述与本标准相关的接入方式，不涉及 Anthropic 账号、计费或模型配置。

---

## 1. 目标

- 只维护一份规则入口（本标准的 `AGENTS.md`）；
- 让 Claude Code 在不复制内容的前提下读到同一份规则；
- 阶段推进仍靠 `prompts/` 里的提示词（粘贴或作为自定义命令）。

## 2. 单入口方案：`CLAUDE.md` 指向 `AGENTS.md`

### Windows（PowerShell，创建硬链接或复制）

```powershell
# 方案 A：硬链接（同盘、无需管理员）
New-Item -ItemType HardLink -Path .\CLAUDE.md -Target .\AGENTS.md

# 方案 B：直接复制（内容重复，需在修改 AGENTS.md 后同步）
Copy-Item .\AGENTS.md .\CLAUDE.md
```

### 跨平台（符号链接，需开发者模式/权限）

```bash
ln -s AGENTS.md CLAUDE.md
```

推荐 **方案 A**：一处修改，两处生效，不会出现"两份规则不一致"。

> 若你使用的 Claude Code 版本已支持读取 `AGENTS.md`，可跳过本步，并在团队内确认版本行为，避免重复维护。

## 3. 目录约定

```text
<project>/
├── AGENTS.md          # 唯一规则入口（本标准生成）
├── CLAUDE.md          # → 指向 AGENTS.md（链接或副本）
├── knowledge/         # 项目知识库（按需读取）
├── changes/<CHG-ID>/  # 当前变更
└── prompts/           # 环节提示词（粘贴使用）
```

Claude Code 的自定义命令（若你的版本支持 `.claude/commands/*.md`）可以放**薄封装**：

```markdown
<!-- .claude/commands/implementation.md -->
按 prompts/implementation.md 的步骤执行，参数：$ARGUMENTS
```

注意：不要在两个位置维护提示词正文——`prompts/` 是唯一事实来源，命令文件只做引用。

## 4. 一条任务的操作序列

```text
1. 在项目根启动 Claude Code（确保 CLAUDE.md/AGENTS.md 已被加载）
2. 输入："读 AGENTS.md 与 agent-rules/decision-boundaries.md，然后按 prompts/requirements-analysis.md 分析：<需求>"
3. 人工审批 A1/A2/A3
4. 输入："按 prompts/implementation.md 执行 changes/<CHG-ID>，逐任务报告"
5. 输入："按 prompts/verification.md 执行 G3/G4，粘贴真实输出"
6. 新开会话："按 prompts/code-review.md 评审 <CHG-ID>"
```

## 5. 与 Pi / Codex 的差异

| 能力 | Pi | Codex | Claude Code |
| --- | --- | --- | --- |
| 自动加载项目规则 | `AGENTS.md`（多级） | `AGENTS.md` | `CLAUDE.md`（需链接） |
| 提示词命令复用 | `.pi/prompts/` → `/name` | 粘贴 | 自定义命令（薄封装） |
| 项目级配置目录 | `.pi/` | 视版本 | `.claude/`（视版本） |
| 技能机制 | `SKILL.md` | 视版本 | 视版本 |

**共同点**：都不提供"审批门禁"与"测试强制"的内置能力，因此 `agent-rules/` + `quality-gates/` + 人工审批是必需的。

## 6. 不要做的事

- 不要在两处维护不同版本的规则；
- 不要把 `CLAUDE.md` 写成新的"大而全手册"（与 `AGENTS.md` 同理）；
- 不要让 Agent 自动 `git push`；
- 不要在项目配置中写入个人密钥或本机绝对路径。
