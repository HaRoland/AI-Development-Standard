# Spec 目录（specs/）使用规则

> 本目录有两种东西：**模板**（标准仓库中）与**实例**（项目中）。项目内布局见第 2 节。
> 铁律：**需求与设计分离**。需求不许出现实现细节，设计不许含糊其辞。

---

## 1. 模板清单（标准仓库）

| 文件 | 产出物 | 负责人 | 前置 |
| --- | --- | --- | --- |
| `requirements-template.md` | 需求 Spec（FR/NFR/AC/EDGE） | 负责人 + ChatGPT | 业务目标 |
| `clarification-template.md` | 澄清记录（问题/答案/影响） | 负责人 + ChatGPT | 需求草稿 |
| `checklist-template.md` | 需求质量检查清单 | 负责人（Agent 只做标注） | 需求草稿 |
| `design-template.md` | 技术设计（含数学附录） | 负责人 + ChatGPT | 需求已批准（A1） |
| `data-model-template.md` | 数据模型 | 负责人 + ChatGPT | 设计初稿 |
| `task-template.md` | 任务清单 | Agent 起草，负责人批准（A3） | 设计已批准（A2） |
| `verification-template.md` | 验证计划与追踪矩阵 | Agent 执行，负责人验收 | 设计 + 任务 |

## 2. 项目内目录布局

```text
<project>/
├── specs/
│   ├── index.md                      # 能力基线索引 + 追踪矩阵入口
│   └── baseline/
│       └── <capability>/spec.md      # 当前能力基线（唯一事实来源）
└── changes/
    └── <CHG-ID>/
        ├── proposal.md               # 为什么改、影响哪些能力、审批记录
        ├── requirements.md           # 本次需求（FR/NFR/AC/EDGE）
        ├── clarification.md          # 本次澄清
        ├── design.md                 # 本次技术设计
        ├── data-model.md             # 本次数据模型（如需要）
        ├── tasks.md                  # 本次任务
        ├── verification.md           # 本次验证与追踪矩阵
        └── specs/<capability>/spec.md  # Delta Spec
```

`specs/baseline/<capability>/spec.md` 的写法：

- 只写**当前已验收**的能力；
- 需求 ID 保持稳定（`FR-HEAT-001` 一旦发布不再改号）；
- 修改需求时：在变更中用 `## MODIFIED Requirements` 重写该需求，归档时替换基线同名需求；
- 删除需求时：`## REMOVED Requirements` + 理由，归档时从基线删除并保留历史（归档目录即历史）。

## 3. 写作边界（评审会直接检查）

| 允许出现在需求 Spec | 禁止出现在需求 Spec |
| --- | --- |
| 业务目标、范围、用户场景 | 语言、框架、库、类名、文件路径 |
| 输入/输出的语义与单位 | 数据结构定义、函数签名 |
| 异常与边界条件 | 算法选择、复杂度、缓存策略 |
| 可测量的验收标准 | "使用 Redis 缓存"等实现手段 |

技术设计则相反：必须写清算法、结构、接口、复杂度、精度、依赖与失败处理。

## 4. 需求强度用词（RFC 2119）

- `MUST` / `SHALL`：绝对要求，未满足即不通过；
- `SHOULD`：强烈建议，偏离需在设计中说明理由；
- `MAY`：可选能力。

中文文档中保留英文关键字，避免"应当/必须/需要"混用导致歧义。

## 5. 常见反模式

| 反模式 | 后果 | 纠正 |
| --- | --- | --- |
| 需求里写"用 XYZ 库实现" | 锁定实现，评审失效 | 移到 design，需求只写行为 |
| 验收标准是"运行正常" | 不可判定 | 改为可执行断言或算例 |
| 一个 FR 塞进五件事 | 无法追踪 | 拆成多个 FR + AC |
| 设计只写"按常规实现" | 无法审查 | 写清输入、步骤、输出、失败处理 |
| 需求 ID 中途重编 | 追踪矩阵断链 | 只增不改号，废弃用 Deprecated |
| 变更直接改基线 | 失去"为什么改" | 改基线只能通过归档合并 |

## 6. 最小可用集（小项目裁剪）

`minimal` 档项目可以只用：

- `requirements.md`（含 AC）
- `design.md`（简短，含关键决策）
- `tasks.md`
- `verification.md`（含测试命令与结果）

其余模板按需启用。但"需求与设计分离""AC 可测""测试真实执行"三条不可裁剪。
