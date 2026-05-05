# QQ 织友 Agent 详细开发任务规划 (PLAN)

> **文档说明**：本文档为 QQ 织友 Agent 项目的最核心实施蓝图。后续所有的代码编写、测试和模块集成，必须**严格、逐条**按照本规划执行。禁止跳步，每完成一个小节需进行代码检查 (`flutter analyze`) 和测试 (`flutter test`)。

---

## 阶段一：数据层解耦与领域模型定义 (Phase 1)
**目标**：将所有硬编码的 Mock 数据剥离，并定义 Agent 运行所需的所有核心业务实体类。

### 1.1 注入业务 Demo 数据
- **目标文件**：`lib/state/app_state.dart`
- **详细动作**：
  - 删除 `AppState` 构造函数中现存的硬编码 `_contacts`, `_conversations`, `_feedPosts` 数据。
  - 引入 `lib/data/demo_data.dart`。
  - 在构造函数中，通过 `DemoData.contacts`, `DemoData.getConversations(contacts)` 和 `DemoData.getFeedPosts(contacts)` 初始化数据。
  - 确保小陈、阿杰、小雨、小林的数据结构完全符合后续 Demo 演示需要。

### 1.2 创建基础领域模型群
**详细动作**：在 `lib/models/` 目录下创建以下文件，并严谨定义结构。
- **1.2.1 `detected_signal.dart` (候选社交信号)**
  - 枚举：`SignalSource` (chat, dynamic, group, profile)、`SignalType` (birthday, status, topic, event, emotion, reconnect, project)、`SensitivityLevel` (low, medium, high)。
  - 类 `DetectedSignal`：字段包含 `id`, `friendId`, `source`, `type`, `summary`, `evidenceSnippet`, `sensitivity`, `confidence`, `suggestedScenario`。
- **1.2.2 `social_memory.dart` (结构化记忆)**
  - 枚举：`MemoryType`, `MemoryStatus` (candidate, woven, muted), `MemoryVisibility`。
  - 类 `SocialMemory`：字段包含 `id`, `friendId`, `type`, `title`, `detail`, `sourceText`, `happenedAt`, `affectsTemperature`, `status`, `visibility`。
- **1.2.3 `qzone_dynamic.dart` (扩展动态模型)**
  - 基于现有的 `FeedPost`，或包装一个 `QzoneDynamic` 类，增加字段：`detectedMemoryIds`, `isWoven`, `suggestedScenario`。
- **1.2.4 `relationship.dart` (关系画像与温度)**
  - 枚举：`RelationshipType` (friend, crush, classmate, projectMate, teacher, family), `RelationshipStatus` (birthdaySoon, longUnseen, lightCare, stable, collaborationSmooth, cared)。
  - 类 `TemperatureBreakdown`：包含 5 个维度分数（interaction, importantMemory, sharedTopic, activeCare, feedback）。
  - 类 `RelationshipProfile`：包含 `friendId`, `friendName`, `types`, `temperature`, `status`, `memories`, `recommendedAction`, `breakdown`, `changeReasons`。
- **1.2.5 `action_guide.dart` (行动引导)**
  - 枚举：`ActionScenario` (birthdayCare, reconnect, lightCare, projectSync)。
  - 类 `ActionOption`：选项标识和展示文案。
  - 类 `ActionGuidePlan`：包含 `scenario`, `options`, `requiresBoundaryQuestion`。
  - 类 `GeneratedMessage`：生成的草稿文案。
- **1.2.6 `star_map.dart` (星图视觉结构)**
  - 类 `StarNode`：`id`, `type` (person, memory, dynamic), `label`, `temperature`, `x`, `y`, `radius`, `brightness`。
  - 类 `StarEdge`：`sourceId`, `targetId`, `weight`, `isDashed`。

---

## 阶段二：Agent 感知与决策引擎实现 (Phase 2)
**目标**：实现“智脑”逻辑，包括信号识别、温度计算和话术生成。MVP 阶段全部采用确定的本地规则（Deterministic Rules）。

### 2.1 搭建 Agent 策略外壳
- **目标文件**：`lib/agent/` 目录
- **详细动作**：
  - 创建 `agent_suggestion.dart`：定义 `AgentSuggestion`，用于向 UI 传递封装好的提醒（包含提示词、原因、候选记忆等）。
  - 创建 `agent_policy_engine.dart`：实现一个 `decide` 方法，基于关系类型和敏感度决定是否打扰用户，以及提醒的强度。
  - 创建 `explanation_builder.dart`：包含生成解析文案的静态方法（如“为什么推荐这个行动”）。
  - 创建 `zhiyou_agent_orchestrator.dart`：这是对外的统一服务类，暴露 `inspectChat(convId)` 和 `inspectDynamic(dynamicId)` 方法。

### 2.2 实现本地线索探测器 (SignalDetector)
- **目标文件**：`lib/services/signal_detector.dart`
- **详细动作**：
  - 编写硬编码的正则或关键字匹配器。
  - **规则 1 (小陈)**：聊天记录中匹配 `生日` + `下周三` -> 输出 `birthday` 类型信号；匹配 `赶` + `比赛` -> 输出 `status/event` 类型信号；匹配 `AIGC` -> `topic` 信号。
  - **规则 2 (小雨)**：动态内容匹配 `累` / `不想说话` -> 输出低能量 `status` 信号，推荐 `lightCare` 场景。
  - **规则 3 (小林)**：动态匹配 `PPT` / `周五` / `同步` -> 输出 `project` 信号，推荐 `projectSync` 场景。
  - **规则 4 (阿杰)**：根据最后一次消息时间戳判定 `reconnect` 信号（>21天）。
- **质量卡点**：必须编写 `test/services/signal_detector_test.dart`，确保输入 Demo 数据能 100% 匹配出对应的 `DetectedSignal` 列表。

### 2.3 实现温度计算引擎 (TemperatureEngine)
- **目标文件**：`lib/services/temperature_engine.dart`
- **详细动作**：
  - 基础逻辑：每个朋友初始温度 50℃。
  - 加分项：发现生日记忆 (+6)；包含共同话题 (+5)；互动频繁 (+4)；项目承诺履约 (+12)；有好感信号的特殊加分机制。
  - 减分项：久未联系 (>21天, -7)。
  - 上下限控制：结果使用 `clamp(0, 100)` 限制。
  - 将逻辑封存在 `profileFor(friendId, memories, recentChat)` 函数中。
- **质量卡点**：编写 `test/services/temperature_engine_test.dart`，断言小陈=61℃，阿杰=48℃，小雨=66℃，小林=72℃。

### 2.4 实现行动引导生成引擎 (ActionGuideEngine)
- **目标文件**：`lib/services/action_guide_engine.dart`
- **详细动作**：
  - 为四个核心场景准备固定选项和话术库。
  - 例如 `birthdayCare` 场景提供 `轻松一点` / `带上比赛梗` / `发个表情包`。选择“带上比赛梗”必定输出：“生日快乐！今天先别管比赛和 ddl，给自己放个小假，找机会吃顿好的。”
  - 特殊逻辑：对于“有好感”对象，必须提供分寸感追问选项，例如选择“约个活动”后，追问“直接一点”还是“留点余地”。

---

## 阶段三：聊天与动态双端感知集成 (Phase 3)
**目标**：将 Agent 智脑与应用 UI 绑定，实现从“发现线索”到“用户织入”的交互。

### 3.1 聊天内“织友”提醒闭环
- **目标文件**：`lib/screens/chat_page.dart`, `lib/widgets/input_bar.dart`, `lib/widgets/zhiyou_hint_card.dart`
- **详细动作**：
  - 在输入框区域旁边加一个“织友”小按钮。
  - 用户点击按钮，调用 `ZhiyouAgentOrchestrator.inspectChat()`。
  - 如果返回了 `AgentSuggestion`，则在消息列表最下方渲染 `ZhiyouHintCard`。
  - `ZhiyouHintCard` 设计：包含标题“织友发现了...”，子弹图列出提炼的记忆。
  - 交互动作：点击“织入”按钮，调用 `AppState.weaveMemories`，将状态改为 Woven 并反馈 UI 提示。

### 3.2 动态流的无缝提醒闭环
- **目标文件**：`lib/screens/dynamic_feed_screen.dart`, `lib/widgets/dynamic_feed_item.dart`, `lib/widgets/dynamic_hint_card.dart`
- **详细动作**：
  - 将主页的动态列表改为使用 `DynamicFeedScreen`。
  - 每个 `DynamicFeedItem` 在渲染时自动调用 `inspectDynamic()`。
  - 如果匹配（如小雨低能量），在原动态气泡下方直接嵌入 `DynamicHintCard`。
  - 提醒卡设计：“织友发现小雨刚发了低能量动态，适合轻轻关心一下。”
  - 交互动作：包含“织入”和“行动引导”按钮。

---

## 阶段四：沉浸式记忆星图构建 (Phase 4)
**目标**：将数据状态转化为视觉震撼的网络拓扑图。

### 4.1 星图主框架与背景
- **目标文件**：`lib/screens/main_tab_screen.dart`, `lib/screens/star_map_screen.dart`, `lib/widgets/star_map_canvas.dart`
- **详细动作**：
  - 修改底部导航，中间 Tab 命名为 `织友`，点击进入 `StarMapScreen`。
  - 采用深蓝至深灰的 RadialGradient 背景，增加极淡的粒子装饰（可选图片或 Canvas 噪点）。
  - 使用 `CustomPainter` 在 `StarMapCanvas` 中绘制节点。MVP 不用物理引擎，使用固定的几何布局（中心为自己或当前高亮好友，周围环绕其它节点）。

### 4.2 节点渲染与动画
- **详细动作**：
  - 根据关系温度决定 `PersonNode` 的亮度和颜色（高温度=亮/暖，低温度=暗/灰）。
  - 根据 `SocialMemory` 绘制附属的 `TopicNode` 或 `EventNode`。
  - 绘制带有一定透明度的线（`StarEdge`）。
  - 添加节点呼吸动画（利用 `AnimationController` 不断改变半径和阴影透明度）。

### 4.3 关系卡片面板 (Relationship Card Sheet)
- **目标文件**：`lib/widgets/relationship_card_sheet.dart`, `lib/widgets/temperature_meter.dart`
- **详细动作**：
  - 用户在 Canvas 上点击一个朋友节点，从底部弹出一个 BottomSheet。
  - 渲染头部：“你和 [名字]”，展示关系标签。
  - 渲染 `TemperatureMeter`：显示当前温度数值和一条带颜色渐变的进度条。
  - 展示“状态”（如：适合轻关心），并列出最近 3 条“已织入记忆”。
  - 底部操作区包含核心按钮：“行动引导”、“关系解析”、“编辑记忆”。

---

## 阶段五：可解释性与深度交互控制 (Phase 5)
**目标**：赋予用户了解 Agent 黑盒逻辑的权力，并能纠正 AI。

### 5.1 关系解析页 (Relationship Detail Screen)
- **目标文件**：`lib/screens/relationship_detail_screen.dart`
- **详细动作**：
  - 从关系卡片点击“关系解析”进入。
  - 顶部重申基本信息。
  - 中部展示“温度构成”五维度的雷达图或条形图（互动频率、重要记忆、共同话题等）。
  - 底部展示“最近变化原因”文本块，说明（如“记录了生日 +4℃”）。
  - 允许对具体记忆进行滑动操作，提供“参与温度计算”、“仅保存”、“删除”控制。

### 5.2 温度算法规则解释
- **目标文件**：`lib/screens/temperature_rules_screen.dart`
- **详细动作**：
  - 纯展示页，通过文字卡片阐明：朋友关系、有好感、项目队友在加减分权重上的不同侧重，体现 AI 的“智能分类”属性。

---

## 阶段六：行动引导闭环与打磨 (Phase 6)
**目标**：实现 Demo 最后一步的转化——引导用户发送消息。

### 6.1 选择式引导交互
- **目标文件**：`lib/screens/action_guide_screen.dart`
- **详细动作**：
  - 获取由 `ActionGuideEngine` 返回的 `ActionGuidePlan`。
  - 第一步：横向展示操作 Chip 选项（如“轻轻关心”、“顺着情绪”）。
  - 第二步：点击后下方展示一个带有灰色底的文本生成框，显示 Draft。
  - 第三步（可选）：提供“更轻松”、“短一点”微调按钮。
  - 第四步：点击“发送”按钮，将这段文本真实添加到 `AppState` 的 `conversations` 记录中，并弹窗提示“已完成主动关怀，关系温度小幅回温”。

### 6.2 走通四大演示脚本场景
- **详细动作**：
  - **场景 A**：进入小陈聊天 -> 点击织友 -> 织入生日 -> 进入星图 -> 点开小陈 -> 行动引导 -> 发送生日带比赛梗的祝福。
  - **场景 B**：打开动态 -> 看到小雨疲惫 -> 动态下方点行动引导 -> 选择“轻松一点” -> 不发送，退出（体现低压力）。
  - **场景 C**：看到小林动态 -> 发现 PPT 催进度 -> 织入 -> 星图中出现小林与“答辩”话题连接。
  - **场景 D**：在星图首页切换到“久未照看”视图 -> 看到阿杰黯淡的节点 -> 点击破冰。

### 6.3 最终验证与编译
- **详细动作**：
  - 移除多余的日志打印 (print)。
  - 执行全局 `flutter analyze`，消灭所有 error，尽可能消除 warning。
  - 执行 `flutter test`，确保基础业务类单元测试通过。
  - 执行 `flutter run -d windows` 并在本地环境全流程演练。
## 2026-05-04 修订：行动引导与聊天入口

- 后续实现以“自适应引导深度”为准：默认一次选择，必要时才追加一个边界追问。
- 聊天输入框旁入口叫“织友”，默认呼出智能旁白。
- 对方消息触发后，在输入框上方出现轻浮条。
- 轻浮条按钮：`记一下`、`帮我回`、`稍后`、`忽略`。
- 用户侧保存记忆叫“记一下”；底层仍使用 `weaveSuggestion` 和 `woven`。
- 所有生成草稿提供微调按钮：`更自然`、`更克制`、`稍微靠近`、`发送`。
- 追问只在“高风险场景 + 强动作”时出现。
- 记录链路与 AI 建议链路分离。
- `记一下 → 轻确认卡 → 编辑/确认记下 → 已记到你的私有星图`。
- 轻确认卡必须说明：`织友会把这件事记到你的私有星图里`。
- `编辑` 只允许改标题和补充说明。
- 记录确认后不在聊天当下提示 `关系温度已更新`。
- AI 建议链路独立于记录链路。
- AI 建议位置：聊天页输入框上方左侧 Action Dock；动态页卡片内建议分区。
- AI 建议首屏以 A/B/C/D 选项为主。
- AI 建议生成草稿后提供 `更自然`、`更克制`、`稍微靠近`、`发送`。
- AI 建议不自动发送，也不自动记录。

## 2026-05-04 修订：记录功能悬浮卡组

- 记录功能采用 `消息入口 + 悬浮记忆卡组`：聊天消息下方展示 `记一下`，点击后在输入框上方、聊天区域下半部分浮出卡片。
- 卡组一次展示一张主卡，下一张在右侧轻微露出；当前卡展示 `1 / 2`、`2 / 2` 页码。
- 一张卡只确认一条记忆。小陈生日与 AIGC 比赛不得混卡，前台分别展示 `[重要日子] 小陈生日将近` 与 `[近期事项] 小陈最近在赶 AIGC 比赛`。
- 卡片操作为 `忽略 / 修改 / 记入这条`；点击 `记入这条` 或 `忽略` 后自动切换到下一张，全部处理后显示 `已记入 X 条朋友记忆 · 查看星图`。
- 轻编辑态不默认表单化；点击 `修改` 后使用“自然句 + 可点 token”，例如 `[小陈] 的 [生日] 在 [下周三]`、`[小陈] 最近在赶 [AIGC 比赛]`。
- 时间与提醒方式用 chips：`下周三`、`生日当天`、`不设时间`、`当天提醒`、`提前一天`、`仅记录`；重要日子提供 `选日期` 作为二级精确日期选择。
- 好友名等人称指代根据星图关系可渲染为关系链接或预览入口，不开放为自由输入；事项/类型 token 第一版仅展示。
- `查看原文` 负责轻溯源：滚动到触发消息并短暂高亮，不在卡片中展示大段聊天明文。
- 记录卡组与 AI Action Dock 独立：记录不生成回复，AI 建议不保存记忆。
