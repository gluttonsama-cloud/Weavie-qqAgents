# QQ 织友 Agent 仓库开发规范

## 2026-05-04 修订：自适应引导深度与智能旁白

本节为最新产品与实现准则，优先级高于本文档中旧的“层进式提问”“织入按钮”“行动引导”表述。后续 Codex 开发必须自动遵循本节。

### 核心原则

- **原生基底原则**：所有 Agent 功能必须嵌入在 QQ 原生设计布局中。在大规模修改或重构时，必须极度谨慎，确保 QQ 的社交底座（聊天、动态、个人中心等）保持原汁原味。禁止破坏 QQ 的基础交互逻辑和视觉一致性。
- QQ 织友采用“自适应引导深度”：默认轻，必要时深。
- 普通社交场景下只给一组选项，用户选择后直接生成回复或行动草稿。
- 所有生成草稿默认允许轻微调，例如：`更自然`、`更克制`、`稍微靠近`、`发送`。
- 只有在追求/暧昧、道歉、冲突缓和、老师/上级正式沟通、对方明显低落等高分寸场景中，且用户选择了强动作时，才追加一个轻量边界追问。
- MVP 最多追加一个追问；禁止把行动引导做成默认多轮问答。

### 聊天侧交互

- 聊天侧织友提示应由“对方具体消息”触发，而不是只依赖用户主动点击一个总入口后扫描。
- 输入框旁按钮命名为“织友”，默认呼出“智能旁白”：一句轻提示 + 少量动作按钮。
- 对方消息触发信号后，聊天输入框上方出现轻浮条，示例：`小陈提到生日和比赛，要不要轻轻处理一下？`
- 轻浮条操作按钮固定为：`记一下`、`帮我回`、`稍后`、`忽略`。
- 用户侧保存记忆的按钮文案用“记一下”；代码和架构层仍可使用 `weaveSuggestion`、`woven`、`weave`。

### 行动引导规则

普通场景：

```text
识别场景 → 给选项 → 生成内容 / 行动
```

需要调整：

```text
识别场景 → 给选项 → 生成内容 → 一键微调
```

高分寸场景：

```text
识别场景 → 给选项 → 追加一个边界追问 → 生成内容
```

### 追问触发规则

- 追问采用“场景 + 动作”双条件。
- 高风险场景包括：追求/暧昧、道歉、冲突缓和、老师/上级正式沟通、对方情绪明显低落。
- 强动作包括：`约一下`、`解释一下`、`先道歉`、`认真说明`、`正式推进`。
- 示例：`lightCare + 轻轻关心` 直接生成；`lightCare + 约个轻松活动` 才追问。
- 示例：`birthdayCare + 带上比赛梗` 直接生成，不追问。

### 记录确认链路

- 记录和 AI 建议必须拆开：记录解决“要不要记住”，AI 建议解决“现在要不要帮你处理”。
- `记一下` 不能静默保存，也不能直接等同于 AI 建议。
- 点击 `记一下` 后必须在输入框上方、聊天区域下半部分打开悬浮式记忆确认卡或卡组，不使用强模态弹窗。
- 同一来源识别出多条记忆时必须逐条拆分确认；例如小陈生日和 AIGC 比赛必须拆成 `[重要日子] 小陈生日将近` 与 `[近期事项] 小陈最近在赶 AIGC 比赛` 两张卡。
- 每张卡只承载一条记忆，展示轻标签、页码、主标题、价值说明、来源溯源和 `忽略 / 修改 / 记入这条`。
- 轻确认卡必须展示 AI 提取的 `标题` 和 `补充`，不展示整段聊天明文。
- 点击 `修改` 后才进入轻编辑态；轻编辑态优先使用“自然句 + 可点 token”，例如 `[小陈] 的 [生日] 在 [下周三]`、`[小陈] 最近在赶 [AIGC 比赛]`，不要默认展示表单式标题/补充输入框。
- 时间与提醒方式等常见字段使用非输入式 chips，例如 `下周三`、`生日当天`、`不设时间`、`当天提醒`、`提前一天`、`仅记录`；重要日子可以提供 `选日期` 作为二级精确选择入口。
- 好友名等人称指代可以根据星图关系渲染为关系链接或预览入口，不作为自由输入字段；事项/类型 token 第一版仅展示，不开放复杂编辑。
- 主按钮为 `记入这条`；编辑态主按钮为 `保存并记入`。
- 单条保存反馈为 `已记入：<记忆标题>`；卡组全部处理完成反馈为 `已记入 X 条朋友记忆 · 查看星图` 或 `已记入星图`。
- 确认完成时不得在聊天当下强调 `关系温度已更新`。
- 第一版不开放记忆类型、温度权重、触发来源编辑；提醒方式中可以提供 `仅记录` 作为轻量选项。

### AI 建议链路

- AI 建议和记录确认必须是两条独立链路。
- AI 建议解决“此刻要不要帮用户回复、缓和、关心、破冰或推进事情”，不默认保存记忆。
- 聊天页 AI 建议展示在输入框上方左侧的 Action Dock，不占用消息旁记录胶囊的位置。
- 输入框旁 `织友` 按钮用于用户主动呼出当前上下文的 AI 建议。
- AI 建议采用克制主动策略：生日、明显低落、冲突、正式沟通等高价值场景可主动轻提醒；普通场景默认由用户点击 `织友` 呼出。
- AI 建议首屏以 A/B/C/D 选项为主，不默认进入开放式聊天。
- AI 建议选项必须包含可退让选项，例如 `先不打扰`、`暂时不回` 或 `忽略`。
- 用户选择普通选项后直接生成可编辑草稿。
- 所有草稿都提供微调按钮：`更自然`、`更克制`、`稍微靠近`、`发送`。
- 只有满足“高风险场景 + 强动作”时，AI 建议才追加一个边界追问。
- AI 建议不得自动发送消息，不得自动织入记忆，不得把用户带进无限多轮问答。
- AI 建议完成后可以提示 `已生成草稿`，但不得提示 `已记录`，除非用户另行完成记录确认。

> 本文件是 Codex 在本仓库中的最高优先级项目级开发指令。后续开发必须自动遵循本文件。除非用户明确要求修改本规范，否则不要偏离。

## 1. 项目定位

QQ 织友 Agent 是一个嵌入 QQ 原型中的朋友关系陪伴系统。

它不是普通聊天机器人，也不是替用户社交的自动回复工具。它的核心职责是：

1. 从 QQ 聊天、动态、后续群聊等轻社交场景中感知朋友信号。
2. 将用户确认后的重要信号织入私有社交记忆。
3. 用记忆星图和关系温度呈现关系状态。
4. 通过低压力、可选择的行动引导，帮助用户自然、有分寸地关心朋友。

核心产品原则：

- 主动感知，不替用户社交。
- 用户确认后才记忆。
- 低压力、有分寸、可忽略。
- 动态和聊天都是正式入口。
- 关系温度是私有状态参考，不是公开排名。
- Agent 必须可解释、可控制、可关闭。

## 2. 必读文档

开发前必须先读以下文档：

1. `docs/superpowers/plans/2026-05-03-qq-zhiyou-agent-detailed-task-plan.md`
2. `COMMIT_CONVENTION.md`
3. `docs/QQ织友Agent_技术路线与架构方案.md`
4. `docs/QQ织友Agent_迭代方案_朋友关系陪伴系统.md`
5. `DESIGN.md`
6. `PLAN.md`

如果这些文档之间冲突，优先级如下：

1. 用户最新明确指令。
2. 本文件 `AGENTS.md`。
3. `docs/superpowers/plans/2026-05-03-qq-zhiyou-agent-detailed-task-plan.md`。
4. `COMMIT_CONVENTION.md`。
5. `PLAN.md`。
6. `docs/QQ织友Agent_技术路线与架构方案.md`。
7. `docs/QQ织友Agent_迭代方案_朋友关系陪伴系统.md`。
8. `DESIGN.md`。

`AGNT.md` 是旧的非标准文件名，不能作为 Codex 自动遵循的唯一依据。若需要更新长期规范，优先更新本文件。

## 3. 技术栈与边界

当前实现目标是 Flutter 本地原型中的可演示 MVP。

必须使用：

- Flutter 3 / Dart 3。
- 本地 mock 数据。
- 本地确定性规则。
- `CustomPainter` 绘制星图。
- Flutter 自带测试能力。

当前阶段禁止：

- 接入真实 QQ 数据。
- 接入真实 LLM / 云端模型 API。
- 引入复杂数据库。
- 引入复杂图布局引擎。
- 自动替用户发送消息。
- 保存未确认的聊天明文为长期记忆。
- 在页面中硬编码 Agent 决策。

## 4. Agent 架构强制规范

Agent 必须按以下链路设计：

```text
感知层
  ↓
记忆层
  ↓
关系建模层
  ↓
策略层
  ↓
行动引导层
  ↓
解释与控制层
```

### 4.1 感知层

职责：

- 从聊天中识别生日、近况、共同话题、事项、久未联系。
- 从动态中识别情绪、ddl、比赛、项目同步、共同话题。
- 输出候选信号，不直接写入记忆。

必须通过：

- `lib/services/signal_detector.dart`

必须输出：

- `DetectedSignal`

禁止：

- 页面直接使用 `text.contains()` 判断业务信号。
- 感知层直接更新关系温度。
- 感知层直接生成最终话术。

### 4.2 记忆层

记忆必须有状态：

- `candidate`：候选记忆，用户尚未确认。
- `woven`：已织入记忆，进入星图和关系卡。
- `muted`：用户忽略、晚点提醒、或不参与温度。

必须遵守：

- 用户点击“织入”前，候选记忆不得进入星图。
- 动态记忆与聊天记忆地位相同，都必须用户确认。
- 允许后续“仅保存，不参与温度”。
- 允许后续删除记忆。

### 4.3 关系建模层

关系画像必须包含：

- 好友 id 和名称。
- 关系类型。
- 关系温度。
- 关系状态。
- 温度构成。
- 最近变化原因。
- 最近记忆。
- 推荐行动场景。

温度目标值：

- 小陈：`61℃`，状态 `生日将近`。
- 阿杰：`48℃`，状态 `久未照看`。
- 小雨：`66℃`，状态 `适合轻关心`。
- 小林：`72℃`，状态 `协作顺畅`。

温度文案必须温柔，不得制造压力。

禁止文案：

- 关系变差。
- 亲密度下降。
- 你们不熟了。
- 快去维持关系。

推荐文案：

- 久未照看。
- 适合轻联系。
- 适合轻关心。
- 生日将近。
- 互动升温中。
- 这段关系被好好照看了一次。

### 4.4 策略层

策略层决定 Agent 是否出现、出现在哪里、提醒强度如何、是否需要追问。

必须通过：

- `lib/agent/agent_policy_engine.dart`

策略规则：

- 生日信号：聊天内低强度提示。
- 低能量动态：动态内中强度提示，文案必须克制。
- 项目 ddl 动态：动态内低强度提示。
- 纯话题信号：不单独强提醒，可作为星图记忆或行动上下文。
- 有好感关系中的强行动建议必须追加分寸追问。

禁止：

- 页面自行判断提醒强度。
- 对敏感关系直接推荐强行动。
- 重复弹出无法忽略的提醒。

### 4.5 行动引导层

行动引导必须先给选项，再生成文案。

普通场景：

```text
识别场景 → 给选项 → 生成草稿 → 用户发送或放弃
```

高分寸场景：

```text
识别场景 → 给选项 → 追加一个边界追问 → 生成草稿 → 用户发送或放弃
```

必须实现四类场景：

- `birthdayCare`：小陈生日主动关怀。
- `reconnect`：阿杰久未联系破冰。
- `lightCare`：小雨低能量动态轻关心。
- `projectSync`：小林项目同步。

禁止：

- 默认直接生成唯一话术。
- 自动发送。
- 对小雨这类敏感场景省略“先不打扰”选项。

### 4.6 解释与控制层

每个 Agent 建议必须能解释：

- 为什么提醒。
- 来自聊天还是动态。
- 提取了哪些信号。
- 为什么建议这个行动。
- 为什么当前关系温度是这个状态。

用户必须能执行：

- 织入。
- 忽略。
- 晚点提醒。
- 行动引导。
- 仅保存，不参与温度。
- 删除记忆。

MVP 中可以先做部分控制按钮的轻提示，但界面结构必须预留。

## 5. 统一编排入口

所有页面必须通过统一编排器调用 Agent 能力。

必须创建并使用：

- `lib/agent/zhiyou_agent_orchestrator.dart`

必须创建：

- `lib/agent/agent_suggestion.dart`
- `lib/agent/agent_policy_engine.dart`
- `lib/agent/explanation_builder.dart`

页面只能调用：

- `inspectChat(conversationId)`
- `inspectDynamic(dynamicId)`
- `weaveSuggestion(suggestionId)`
- `startActionGuide(friendId, scenario)`
- `generateMessage(...)`

页面禁止直接串联：

- `SignalDetector`
- `TemperatureEngine`
- `ActionGuideEngine`
- `StarMapBuilder`

页面可以展示结果，但不能做 Agent 决策。

## 6. 目录规范

目标目录结构：

```text
qq_prototype/lib/
  main.dart
  agent/
    agent_policy_engine.dart
    agent_suggestion.dart
    explanation_builder.dart
    zhiyou_agent_orchestrator.dart
  data/
    demo_data.dart
  models/
    action_guide.dart
    conversation.dart
    detected_signal.dart
    message.dart
    qzone_dynamic.dart
    relationship.dart
    social_memory.dart
    star_map.dart
  screens/
    action_guide_screen.dart
    chat_page.dart
    dynamic_feed_screen.dart
    main_tab_screen.dart
    message_list_screen.dart
    relationship_detail_screen.dart
    star_map_screen.dart
    temperature_rules_screen.dart
  services/
    action_guide_engine.dart
    signal_detector.dart
    star_map_builder.dart
    temperature_engine.dart
  state/
    app_state.dart
  theme/
    app_theme.dart
  widgets/
    chat_bubble.dart
    dynamic_feed_item.dart
    dynamic_hint_card.dart
    input_bar.dart
    relationship_card_sheet.dart
    star_map_canvas.dart
    temperature_meter.dart
    zhiyou_hint_card.dart
```

不要把所有功能塞回 `main.dart`。

## 7. 数据与演示场景

必须保留四个演示人物：

| 人物 | 关系 | 场景 |
|---|---|---|
| 小陈 | 朋友 | 生日 + AIGC 比赛 |
| 阿杰 | 朋友 | 21 天未联系 |
| 小雨 | 朋友 / 有好感 | 低能量动态 |
| 小林 | 项目队友 / 同学 | 项目 ddl 动态 |

聊天样例必须包含：

```text
小陈：下周三我生日，不过估计还在赶 AIGC 比赛。
我：这么惨？那到时候必须吃顿好的。
小陈：哈哈，先活过这周再说。
```

动态样例必须包含：

```text
小雨：今天真的累到不想说话。
小林：答辩 PPT 初稿周五前得同步一下。
小陈：AIGC 比赛 ddl 又近了一点。
```

## 8. 界面规范

聊天页：

- 保持 QQ 原生浅色界面，确保 UI 布局的“底子”是标准的 QQ。
- 织友入口必须轻，不抢输入框，不破坏原有的层级关系。
- 聊天提醒卡像 QQ 智能层，不像广告，严禁突兀的大规模 UI 侵占。

动态页：

- 动态是正式产品入口。
- 动态提醒卡必须出现在单条动态下方。
- 动态提醒必须可忽略。
- 小雨动态必须能进入行动引导。

星图页：

- 使用沉浸式星图视觉。
- 使用发光节点、柔和连线、动态节点。
- 不要做成企业知识图谱。
- 节点亮度受关系温度影响。

关系卡：

- 必须展示关系温度、状态、最近记忆、推荐行动。
- 必须能进入行动引导和关系解析。

## 9. 测试规范

新增或修改功能后必须尽量补测试。

必须有：

- `test/services/signal_detector_test.dart`
- `test/services/temperature_engine_test.dart`
- `test/services/action_guide_engine_test.dart`
- `test/agent/zhiyou_agent_orchestrator_test.dart`
- `test/widgets/zhiyou_flow_test.dart`
- `test/widgets/dynamic_flow_test.dart`

常用验证命令：

```powershell
flutter analyze
flutter test
```

如果要手动验证：

```powershell
flutter run -d windows
```

若无法运行某条命令，最终回复必须说明原因。

## 10. 开发流程

开发必须按详细任务规划执行：

`docs/superpowers/plans/2026-05-03-qq-zhiyou-agent-detailed-task-plan.md`

顺序：

1. 基线检查。
2. 拆分单文件原型。
3. 建立演示数据。
4. 定义 Agent 核心模型。
5. 实现 Agent 服务层。
6. 实现 Agent 编排层。
7. 扩展 AppState。
8. 聊天侧织友体验。
9. 动态侧织友体验。
10. 记忆星图。
11. 关系解释与控制。
12. 行动引导。
13. 四条演示流程完整打通。
14. 视觉与文案打磨。
15. 测试与最终验收。
16. 演示脚本。

每个阶段未验收，不进入下一阶段。

## 11. 提交规范

本仓库使用 Conventional Commits 风格。详细规则见：

`COMMIT_CONVENTION.md`

提交信息格式：

```text
<type>(<scope>): <subject>
```

常用示例：

```text
feat(agent): add zhiyou orchestrator
feat(dynamic): add qzone dynamic weaving flow
fix(chat): keep hint card below message list
docs(plan): update agent execution rules
test(signal): cover xiaoyu low-energy dynamic
```

提交前必须尽量运行：

```powershell
flutter analyze
flutter test
```

如果无法运行，最终回复或提交正文必须说明原因。

## 12. 完成标准

任务完成必须满足：

- `flutter analyze` 通过，或说明无法通过的具体原因。
- `flutter test` 通过，或说明无法通过的具体原因。
- 聊天页小陈流程完整打通。
- 动态页小雨流程完整打通。
- 星图显示聊天记忆和动态记忆。
- 关系卡解释温度、状态和推荐行动。
- 行动引导不自动发送，只生成可编辑草稿。
- `ZhiyouAgentOrchestrator` 是聊天和动态 Agent 建议的唯一入口。
- 文案符合低压力、有分寸原则。
