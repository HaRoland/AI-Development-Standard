# 能力基线（specs/baseline/）

> 这里存放**当前已验收**的系统能力。每个能力一个目录，一个 `spec.md`。
> 唯一修改途径：`changes/` 中的变更验收后，按 `templates/archive-guide.md` 合并。

## 目录约定

```text
specs/baseline/
├── <capability>/
│   └── spec.md        # Purpose + Requirements + Scenarios
└── ...
```

## spec.md 结构

```markdown
# <能力名> 能力规格

## Purpose
一段话说明该能力为何存在。

## Requirements

### Requirement: <名称>（FR-CAP-001）
系统 MUST ...（行为，不含实现）

#### Scenario: <场景>
- GIVEN ...
- WHEN ...
- THEN ...
```

## 规则

1. 只写当前事实，不写计划与历史。
2. 需求 ID 全局唯一，只增不改号。
3. 每条需求至少一个 Scenario，使用 GIVEN/WHEN/THEN。
4. 需求使用 MUST/SHOULD/MAY（RFC 2119）。
5. 不写实现细节（语言、库、类名、文件路径）。
6. 归档后本目录必须能独立阅读，不依赖 `changes/`。
7. 需求全部删除的能力：文件保留在归档中，本目录移除并在 `specs/index.md` 标记 `Retired`。
