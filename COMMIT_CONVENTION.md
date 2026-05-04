# 提交规范

本仓库使用 Conventional Commits 风格，提交信息必须清晰说明“做了什么”和“影响范围”。

## 格式

```text
<type>(<scope>): <subject>
```

示例：

```text
feat(agent): add dynamic signal suggestion orchestration
fix(chat): keep zhiyou card from covering input bar
docs(plan): add detailed task execution rules
test(agent): cover xiaoyu dynamic light-care suggestion
```

## type 类型

- `feat`：新增功能或用户可感知能力。
- `fix`：修复 bug。
- `docs`：文档变更。
- `style`：格式、空白、命名等不影响逻辑的改动。
- `refactor`：重构，不改变外部行为。
- `test`：新增或修改测试。
- `chore`：构建、依赖、脚本、配置等杂项。
- `perf`：性能优化。
- `build`：构建系统或依赖管理变更。
- `ci`：持续集成相关变更。

## scope 范围

推荐 scope：

- `agent`：Agent 编排、策略、解释、建议对象。
- `signal`：聊天/动态信号识别。
- `memory`：社交记忆、织入状态。
- `relationship`：关系画像、关系温度、解释。
- `guide`：行动引导、话术生成、分寸追问。
- `chat`：聊天页、聊天内织友提示卡。
- `dynamic`：动态页、动态内织友提醒。
- `starmap`：记忆星图、节点、连线、关系卡。
- `ui`：通用界面组件和视觉。
- `docs`：文档。
- `test`：测试。
- `config`：配置、忽略规则、项目设置。

## subject 规则

- 使用英文小写祈使句或简短中文均可，但必须清楚。
- 不以句号结尾。
- 控制在 72 个字符以内。
- 一次提交只做一类事情。

推荐：

```text
feat(dynamic): add woven memory entry for qzone posts
docs(agent): define orchestrator-only access rule
fix(starmap): prevent dynamic nodes from overlapping friend labels
```

不推荐：

```text
update
fix stuff
改一下
feat: lots of changes
```

## 正文

当改动较大时，提交正文必须说明：

```text
Why:
- 为什么需要这个改动

What:
- 做了哪些核心修改

Verify:
- flutter analyze
- flutter test
```

## 破坏性变更

如果有破坏性变更，必须在正文写：

```text
BREAKING CHANGE: <说明>
```

## 提交前检查

提交前至少运行：

```powershell
flutter analyze
flutter test
```

如果无法运行，提交正文或最终回复必须说明原因。

## 分支命名建议

```text
feature/agent-orchestrator
feature/dynamic-weaving
fix/chat-hint-card-layout
docs/agent-rules
```

## 与 AGENTS.md 的关系

`AGENTS.md` 是 Codex 自动遵循的项目级开发规范。提交前必须确认改动没有违反其中的 Agent 架构、目录结构、隐私和测试要求。

