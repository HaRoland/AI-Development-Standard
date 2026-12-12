# Pi 适配说明（项目内）

本目录由 `AI-Development-Standard` 初始化脚本生成（`-WithPiAdapter`）。

```text
.pi/
├── prompts/*.md          # 环节提示词 → /requirements-analysis、/implementation 等命令
├── skills/ai-sdd/SKILL.md # 标准工作流技能 → /skill:ai-sdd
└── README.md             # 本文件
```

## 使用前提

1. 项目信任：Pi 首次进入本项目时执行 `/trust`。
   `.pi/` 下的提示词、技能、扩展**只有在授予信任后才会加载**。
2. 重载：新增/修改提示词后执行 `/reload`。

## 可用命令

| 命令 | 用途 |
| --- | --- |
| `/new-project` | 新项目立项（本项目已初始化，一般不使用） |
| `/existing-project-analysis` | 存量代码调查（只读） |
| `/requirements-analysis` | 需求分析 → FR/NFR/AC + Delta Spec |
| `/technical-design` | 技术设计（含数学附录） |
| `/task-planning` | 任务拆解 + 追踪矩阵 |
| `/implementation` | 按批准任务编码 |
| `/verification` | G3/G4 验证 |
| `/code-review` | 代码评审（新会话执行，避免自批） |
| `/bug-fixing` | 缺陷修复 |
| `/release` | 版本发布 |

提示词正文的唯一来源是标准仓库 `prompts/`；本目录中是副本。更新标准后重新复制即可。

## 备注

- `AGENTS.md` 由 Pi 自动加载，不需要额外配置。
- 若提示词未出现：确认 `/trust` 已执行、`/reload` 已执行、文件确实在 `.pi/prompts/`。
- 详细信息见标准仓库 `integrations/piagent.md`。
