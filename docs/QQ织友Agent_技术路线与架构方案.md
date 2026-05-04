# QQ 织友 Agent 技术路线与架构方案

## 1. 技术路线总览

QQ 织友 Agent 建议采用“两阶段技术路线”：

1. **Demo / 原型阶段**：使用 Flutter 本地原型 + mock 数据 + 规则化 Agent 服务，实现完整产品闭环。
2. **产品化阶段**：逐步替换 mock 数据源和规则服务，接入真实 QQ 聊天、动态、群聊信号、本地轻量模型、云端大模型和隐私保护存储。

核心原则是：

> 先证明产品闭环，再提升智能能力；先保证隐私可信，再扩大数据来源。

---

## 2. 当前阶段推荐技术栈

### 2.1 客户端框架：Flutter

当前仓库已经是 Flutter 项目，因此 MVP 继续使用 Flutter。

选择理由：

- 支持 Android / iOS / Windows / Web 多端演示；
- 适合快速做 QQ 式聊天页、动态页、底部导航和沉浸式星图；
- `CustomPainter` 可以实现记忆星图的发光节点、柔和连线、动态胶囊；
- 当前原型已有聊天页基础，继续演进成本最低；
- 不需要引入 WebView、Unity 或复杂图引擎。

### 2.2 状态管理：轻量内存状态

MVP 阶段使用自定义 `AppState + ChangeNotifier/StreamController` 即可。

选择理由：

- 当前功能是 Demo 闭环，状态规模小；
- 不需要提前引入 Riverpod / Bloc / Redux；
- 后续如果页面和状态复杂度上升，可以平滑迁移到 Riverpod。

推荐演进：

```text
MVP：AppState 单例 + StreamController
中期：Repository + Riverpod
产品化：Repository + 本地数据库 + 远端同步
```

### 2.3 本地存储：MVP 暂不持久化

MVP 使用内存 mock 数据，不接数据库。

产品化时再引入：

- `sqflite` / `drift`：结构化关系、记忆、提醒；
- `shared_preferences`：轻量开关和用户偏好；
- 加密存储：敏感关系标签、私有记忆索引。

### 2.4 AI 能力：先规则，后模型

MVP 阶段不直接接真实大模型，而是用 deterministic rules。

选择理由：

- Demo 稳定，不受网络、模型延迟、输出漂移影响；
- 评审时能稳定走完完整流程；
- 产品逻辑可以先被验证；
- 后续替换为模型服务时，接口边界已经清楚。

---

## 3. 推荐应用架构

采用四层架构：

```text
UI Layer
  screens / widgets
      ↓
State Layer
  AppState / ViewState
      ↓
Domain Service Layer
  SignalDetector / TemperatureEngine / ActionGuideEngine / StarMapBuilder
      ↓
Data Layer
  DemoData / LocalStore / Future QQ Data Adapter
```

---

## 4. Agent 架构设计

QQ 织友不是一个单纯的聊天机器人，而是一个嵌入 QQ 社交场景的关系陪伴 Agent。它的职责不是“替用户说话”，而是：

> 感知社交信号，沉淀可控记忆，理解关系状态，判断行动时机，并用低压力选项帮助用户做出有分寸的回应。

因此 Agent 架构采用 **Perception → Memory → Relationship Model → Policy → Action Guide → Explanation** 的链路。

```text
QQ 场景输入
  聊天 / 动态 / 群聊 / 好友资料 / 互动记录
        ↓
Perception Layer 感知层
  信号识别、场景分类、敏感度判断
        ↓
Memory Layer 记忆层
  候选记忆、用户确认、私有结构化记忆
        ↓
Relationship Model 关系建模层
  关系类型、关系温度、温度构成、变化原因
        ↓
Policy Layer 策略层
  是否提醒、何时提醒、提醒强度、是否追问
        ↓
Action Guide Layer 行动引导层
  选项生成、边界追问、话术草稿、微调
        ↓
Explanation & Control 解释与控制层
  为什么提醒、为什么这个温度、用户可修改/删除/关闭
```

### 4.1 Agent 输入

Agent 的输入不应该是“把所有聊天明文丢给模型”。产品化时应先做端侧过滤和结构化抽取。

输入类型：

- `ChatMessageBatch`：当前会话的最近若干条消息；
- `DynamicPost`：单条好友动态；
- `GroupSignal`：群聊 @、高频讨论、冲突/僵局信号；
- `ContactProfile`：好友备注、关系标签、生日、互动基础信息；
- `InteractionEvent`：用户是否发送、是否忽略、是否关闭提醒；
- `UserPreference`：提醒频率、敏感关系设置、隐私偏好。

MVP 阶段只实现：

- 聊天样例；
- 动态样例；
- 用户点击行为；
- mock 好友关系。

### 4.2 Perception Layer：感知层

感知层负责把非结构化社交内容转成候选信号。

职责：

- 识别生日、ddl、比赛、面试、考试等事项；
- 识别情绪和近况，例如疲惫、低落、兴奋、压力大；
- 识别共同话题，例如 AIGC 比赛、游戏更新、音乐、课程；
- 识别关系状态，例如久未联系、待回应、互动升温；
- 判断信号来源：聊天、动态、群聊、资料页；
- 给出敏感度等级。

输出结构建议：

```dart
class DetectedSignal {
  final String id;
  final String friendId;
  final SignalSource source;
  final SignalType type;
  final String summary;
  final String evidenceSnippet;
  final SensitivityLevel sensitivity;
  final double confidence;
  final ActionScenario? suggestedScenario;
}
```

MVP 实现：

```text
SignalDetector
  detectForConversation(conversation)
  detectForDynamic(dynamic)
```

产品化演进：

```text
规则关键词
  ↓
本地轻量分类器
  ↓
端侧 embedding + 分类
  ↓
脱敏后云端 LLM 辅助抽取
```

### 4.3 Memory Layer：记忆层

记忆层是织友和普通 AI 助手最大的差异之一。Agent 不能擅自把所有内容记下来，必须经过用户确认。

记忆分三种状态：

```text
Candidate Memory 候选记忆
  Agent 感知到，但尚未进入星图

Woven Memory 已织入记忆
  用户点击“织入”后进入星图和关系卡

Muted Memory 静默记忆
  用户选择忽略、晚点提醒或不参与温度
```

结构化记忆建议：

```dart
class SocialMemory {
  final String id;
  final String friendId;
  final MemoryType type;
  final MemorySource source;
  final String title;
  final String detail;
  final String sourceText;
  final DateTime happenedAt;
  final bool affectsTemperature;
  final MemoryVisibility visibility;
  final MemoryStatus status;
}
```

关键原则：

- 默认不保存聊天明文，只保存用户确认后的结构化摘要；
- 动态也必须确认后才进入星图；
- 用户可以删除、关闭提醒、设为“不参与温度”；
- 敏感关系的记忆默认更克制。

### 4.4 Relationship Model：关系建模层

关系建模层负责回答：

- 我和这个人是什么关系；
- 当前关系状态如何；
- 为什么是这个温度；
- 哪些记忆影响了判断；
- 当前是否适合行动。

核心对象：

```dart
class RelationshipProfile {
  final String friendId;
  final List<RelationshipType> types;
  final int temperature;
  final RelationshipStatus status;
  final TemperatureBreakdown breakdown;
  final List<String> changeReasons;
  final List<SocialMemory> recentMemories;
  final ActionScenario? recommendedScenario;
}
```

关系温度不是公开分数，而是私有状态参考。

影响因子：

- 互动频率；
- 重要记忆；
- 共同话题；
- 主动关怀；
- 关系反馈；
- 动态信号；
- 关系类型权重。

不同关系类型有不同策略：

| 关系类型 | 更关注 | 行动风格 |
|---|---|---|
| 朋友 | 生日、共同话题、久未联系 | 轻松自然 |
| 有好感 | 情绪动态、互动变化、分寸感 | 克制、可后退 |
| 项目队友 | ddl、承诺、进度同步 | 清晰、低打扰 |
| 同学 | 课程、考试、活动 | 轻量互助 |
| 老师 / 上级 | 节点、礼貌、正式表达 | 简洁、稳妥 |

### 4.5 Policy Layer：策略层

策略层决定 Agent 是否出现、怎么出现、提醒多强。

这是避免“AI 很烦”的关键。

策略判断：

```text
是否提醒？
  - 信号是否重要
  - 用户是否刚刚看见
  - 是否重复提醒
  - 当前关系是否敏感
  - 用户是否关闭此类提醒

提醒方式？
  - 聊天内提示卡
  - 动态下方提醒卡
  - 星图今日提醒
  - 晚点提醒

引导深度？
  - 普通场景：一次选择
  - 中等场景：生成后微调
  - 高分寸场景：追加一个边界追问
```

建议策略接口：

```dart
class AgentPolicyEngine {
  AgentDecision decide({
    required DetectedSignal signal,
    required RelationshipProfile profile,
    required UserPreference preference,
    required InteractionContext context,
  });
}

class AgentDecision {
  final bool shouldSurface;
  final SurfaceType surfaceType;
  final ReminderStrength strength;
  final ActionScenario? scenario;
  final bool requiresBoundaryQuestion;
  final String reason;
}
```

MVP 可以先把策略写进 `ActionGuideEngine` 和页面逻辑里；产品化时应独立成 `AgentPolicyEngine`。

### 4.6 Action Guide Layer：行动引导层

行动引导层不是直接“生成一段话”，而是先帮用户选方向。

输入：

- 当前场景；
- 关系类型；
- 最近记忆；
- 策略层判断；
- 用户选择。

输出：

- 行动选项；
- 追问问题；
- 文案草稿；
- 微调方向；
- 是否发送或暂存。

示例：

```text
小雨发低能量动态
  ↓
场景：lightCare
关系：朋友 / 有好感
敏感度：中
  ↓
选项：
[轻轻关心] [顺着情绪回应] [发个表情] [先不打扰]
  ↓
如果选择“约个轻松活动”
追加边界追问：
[直接一点] [留点余地] [先试探一下]
```

MVP 输出使用固定模板，产品化再接 LLM。

### 4.7 Explanation & Control：解释与控制层

Agent 必须能解释自己为什么这么判断。

解释内容：

- 为什么提醒这条动态；
- 为什么建议轻关心；
- 为什么关系温度是 66℃；
- 哪些记忆影响了温度；
- 为什么这个场景需要追问分寸；
- 用户可以怎么修改。

控制能力：

- 织入；
- 忽略；
- 晚点提醒；
- 仅保存，不参与温度；
- 删除记忆；
- 修改关系类型；
- 关闭某类提醒。

### 4.8 Agent Runtime：运行时形态

MVP 阶段不需要真正的后台 Agent runtime，可以用同步调用模拟：

```text
页面触发
  ↓
SignalDetector
  ↓
AppState 暂存候选信号
  ↓
用户确认
  ↓
TemperatureEngine / StarMapBuilder 更新
```

产品化阶段建议拆成三种运行模式：

#### Passive Scan 被动扫描

用户打开聊天或动态时扫描当前内容。

适合：

- MVP；
- 动态页提醒；
- 聊天内轻提示。

#### Event-Driven 主动事件触发

QQ 内部产生事件时触发 Agent。

适合：

- 好友发新动态；
- 生日当天；
- 被群聊多人 @；
- 久未联系达到阈值。

#### Scheduled Reflection 定时关系巡检

低频运行，生成今日值得关心的人。

适合：

- 星图首页“今日”；
- 生日将近；
- 久未照看；
- 待回应。

### 4.9 Agent 编排方式

不建议一开始做多 Agent 系统。MVP 和早期产品化采用单 Agent、多模块编排。

推荐编排：

```text
ZhiyouAgentOrchestrator
  - SignalDetector
  - MemoryManager
  - RelationshipModeler
  - PolicyEngine
  - ActionGuideEngine
  - ExplanationBuilder
```

接口示例：

```dart
class ZhiyouAgentOrchestrator {
  Future<AgentSuggestion?> inspectChat(String conversationId);
  Future<AgentSuggestion?> inspectDynamic(String dynamicId);
  Future<void> weaveSuggestion(String suggestionId);
  Future<ActionGuidePlan> startActionGuide(String friendId, ActionScenario scenario);
  Future<GeneratedMessage> generateMessage(String guideId, String optionId);
}
```

后续如果能力复杂，再拆成多个 specialized agents：

- Memory Agent：负责记忆抽取、合并、遗忘；
- Relationship Agent：负责关系画像和温度解释；
- Action Agent：负责行动引导和话术；
- Shield Agent：负责群聊压力管理。

但第一版不要直接多 Agent 化，否则调试和演示都会变复杂。

### 4.10 LLM 接入边界

LLM 只应该出现在高价值、低频、用户确认后的环节。

优先接入点：

1. 复杂动态/聊天信号摘要；
2. 行动引导文案生成；
3. 关系解释文案润色；
4. 群聊高光摘要。

不建议 LLM 直接负责：

- 是否保存记忆的最终决定；
- 是否替用户发送；
- 关系温度最终数值；
- 敏感关系的强行动建议。

### 4.11 隐私与安全边界

Agent 架构必须内置隐私约束，而不是最后补。

原则：

- 本地先筛选；
- 默认不上传聊天明文；
- 只保存结构化摘要；
- 用户确认后才织入；
- 敏感场景降低提醒强度；
- 所有建议都必须允许忽略；
- 不自动发送消息；
- 关系温度只对用户本人可见。

### 4.12 MVP Agent 模块落地文件

当前 Flutter 原型中，Agent 相关建议文件：

```text
lib/agent/
  zhiyou_agent_orchestrator.dart
  agent_suggestion.dart
  agent_policy_engine.dart
  explanation_builder.dart

lib/services/
  signal_detector.dart
  temperature_engine.dart
  action_guide_engine.dart
  star_map_builder.dart

lib/models/
  detected_signal.dart
  social_memory.dart
  relationship.dart
  action_guide.dart
  qzone_dynamic.dart
```

如果要保持第一版更轻，也可以先不建 `lib/agent/`，把 orchestrator 逻辑放在 `AppState` 中；但从架构清晰度看，建议一开始就建 `lib/agent/`，避免页面直接调用多个 service。

### 4.13 Agent MVP 验收标准

- 聊天和动态都能生成 `AgentSuggestion`。
- 每个建议都包含来源、摘要、信心、建议动作和解释原因。
- 用户确认前，建议不进入长期记忆。
- 用户点击“织入”后，记忆、关系温度、星图同步更新。
- 行动引导不会自动发送，只生成可编辑草稿。
- 小雨动态这类敏感场景默认给出克制选项。
- 所有 Agent 决策可在关系解析页解释。

---

## 5. 应用分层细化

### 5.1 UI Layer

负责页面和交互，不直接写业务判断。

主要页面：

- `MessageListScreen`：QQ 消息列表；
- `ChatPage`：聊天页和聊天内织友提示；
- `DynamicFeedScreen`：动态流和动态内织友提醒；
- `StarMapScreen`：社交记忆星图；
- `RelationshipDetailScreen`：关系温度解释；
- `ActionGuideScreen`：选择式行动引导。

主要组件：

- `ZhiyouHintCard`：聊天线索提醒；
- `DynamicHintCard`：动态线索提醒；
- `StarMapCanvas`：星图绘制；
- `RelationshipCardSheet`：关系卡片；
- `TemperatureMeter`：温度和构成展示。

### 5.2 State Layer

负责保存当前 Demo 状态：

- 会话列表；
- 动态列表；
- 已织入记忆；
- 好友关系画像；
- 当前选中的星图节点；
- 行动引导生成结果。

核心状态方法：

```dart
detectChatSignals(conversationId)
detectDynamicSignals(dynamicId)
weaveMemories(friendId, memories)
weaveDynamic(dynamicId)
openActionGuide(friendId, scenario)
sendGeneratedMessage(friendId, text)
```

### 5.3 Domain Service Layer

业务能力拆成独立服务，便于测试和后续替换。

#### SignalDetector

负责从聊天和动态中识别线索。

MVP 输入：

- `Conversation`
- `QzoneDynamic`

MVP 输出：

- `List<SocialMemory>`
- `ActionScenario?`

后续可替换为：

- 本地轻量 NLP 模型；
- 云端 LLM 语义抽取；
- 多模态动态理解。

#### TemperatureEngine

负责计算关系温度和解释原因。

输入：

- 关系类型；
- 聊天频率；
- 记忆类型；
- 动态信号；
- 主动关怀反馈。

输出：

- `RelationshipProfile`
- `TemperatureBreakdown`
- 文案解释。

#### ActionGuideEngine

负责选择式行动引导。

输入：

- 场景；
- 关系类型；
- 记忆；
- 用户选择。

输出：

- 可选行动；
- 是否需要追加一个分寸追问；
- 生成文案；
- 微调版本。

#### StarMapBuilder

负责把关系和记忆转换成星图节点。

输入：

- 好友关系画像；
- 已织入记忆；
- 动态记忆；
- 共同话题。

输出：

- `StarNode`
- `StarEdge`
- 节点亮度、大小、位置、状态。

### 5.4 Data Layer

MVP 使用 `DemoData`。

产品化后替换为：

```text
QQDataAdapter
  - ChatMessageSource
  - DynamicSource
  - GroupSignalSource
  - ContactProfileSource

LocalMemoryStore
  - RelationshipProfile
  - SocialMemory
  - Reminder
  - UserPreference
```

---

## 6. 数据流设计

### 6.1 聊天织入流程

```text
用户进入聊天页
    ↓
SignalDetector 扫描当前会话
    ↓
发现生日 / 近况 / 共同话题
    ↓
展示聊天内织友提示卡
    ↓
用户点击“织入”
    ↓
AppState 保存 SocialMemory
    ↓
TemperatureEngine 更新关系温度
    ↓
StarMapBuilder 更新星图
```

### 6.2 动态织入流程

```text
用户浏览动态页
    ↓
SignalDetector 扫描单条动态
    ↓
发现低能量 / ddl / 生日 / 共同话题
    ↓
展示动态内织友提醒卡
    ↓
用户选择“织入”或“行动引导”
    ↓
织入：保存为 SocialMemory
行动引导：进入 ActionGuideScreen
    ↓
关系卡和星图同步更新
```

### 6.3 行动引导流程

```text
用户从关系卡 / 聊天提示 / 动态提醒进入行动引导
    ↓
ActionGuideEngine 给出低压力选项
    ↓
普通场景：一次选择生成文案
高分寸场景：追加一个边界追问
    ↓
用户微调或发送
    ↓
发送结果反馈到关系温度
```

---

## 7. 架构选择取舍

### 7.1 为什么不用复杂图数据库

MVP 的星图是产品表达，不是知识图谱系统。

当前只需要：

- 人物节点；
- 话题节点；
- 动态节点；
- 生日 / 事项节点；
- 简单连线。

这些用 Dart model + 本地数组即可表达。后续如果做真实长期记忆，再考虑图数据库或关系型数据库中的 edge table。

### 7.2 为什么不用实时大模型

当前 Demo 的目标是验证产品机制，而不是展示模型能力。

实时大模型会带来：

- 网络不稳定；
- 延迟；
- 成本；
- 输出不可控；
- 隐私解释压力。

所以 MVP 使用规则服务，产品化再接模型。

### 7.3 为什么动态作为一级入口

动态是 QQ 轻社交里非常重要的信号来源。

相比聊天，动态更适合捕捉：

- 低能量状态；
- 生日和纪念日；
- 比赛、考试、ddl；
- 新兴趣、新作品；
- 久未联系朋友的破冰话题。

因此动态页应该拥有自己的织友提醒卡，而不是只把动态藏在星图背后。

### 7.4 为什么群聊先预留

群聊 Social Shield 很有价值，但复杂度更高：

- 多人关系；
- @ 信息；
- 冲突判断；
- 高光摘要；
- 用户在线状态；
- 社交压力边界。

当前阶段先做朋友关系主线和动态入口，群聊只预留模型和入口，避免 MVP 过大。

---

## 8. 产品化演进路线

### Phase 1：本地可演示 Demo

目标：

- 完成聊天、动态、星图、关系卡、行动引导闭环。

技术：

- Flutter；
- mock 数据；
- 规则检测；
- 内存状态；
- widget tests。

### Phase 2：本地记忆与偏好

目标：

- 用户操作可以长期保存；
- 可以关闭某些提醒；
- 可以编辑关系类型和记忆。

技术：

- 本地数据库；
- 加密存储；
- Repository 层；
- Riverpod 状态管理。

### Phase 3：轻量智能识别

目标：

- 更自然地识别聊天和动态中的线索；
- 支持更多表达方式。

技术：

- 本地轻量分类器 / embedding；
- 规则 + 模型混合；
- 只保存结构化摘要，不保存聊天明文。

### Phase 4：云端 Agent 增强

目标：

- 更强的行动引导；
- 个性化表达；
- 多轮分寸追问；
- 群聊高光摘要。

技术：

- 云端 LLM；
- 隐私脱敏；
- 用户确认制；
- 低频高价值调用。

### Phase 5：QQ 生态集成

目标：

- 接入真实 QQ 聊天、动态、好友资料、群聊提醒；
- 和 QQ 原生亲密度、火花、空间互动形成互补。

技术：

- QQ 内部数据适配器；
- 权限与隐私策略；
- 端侧推理；
- 云端同步；
- A/B 实验。

---

## 9. 目录结构建议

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

---

## 10. 验收标准

- 聊天页可以识别并织入小陈生日和 AIGC 比赛记忆。
- 动态页可以识别并织入小雨低能量动态。
- 星图能展示聊天记忆和动态记忆两类节点。
- 关系卡能解释动态为什么影响关系温度。
- 行动引导能从聊天和动态两个入口进入。
- 所有 Agent 输出在 MVP 阶段都是 deterministic，保证演示稳定。
- 后续接入真实模型时，不需要重写 UI，只替换 service 和 data adapter。
## 2026-05-04 技术修订：自适应引导深度

本节为最新架构口径，覆盖旧的“层进式提问”“多轮分寸追问”“默认追问”表述。

### 行动引导架构

- `ActionGuideEngine` 必须支持“自适应引导深度”，而不是固定多轮提问。
- `ActionGuideOption` 需要区分普通选项、可直接生成选项、需要边界追问的高分寸选项。
- `selectOption(...)` 的结果必须能表达两种状态：直接返回草稿，或返回一个边界追问。
- `adjustDraft(...)` 用于生成后微调；微调不是追问。
- `generateMessage(...)` / `generate(...)` 只生成草稿，不自动发送。

### Agent Suggestion 元数据

`AgentSuggestion` 需要包含：

- 触发来源 id：聊天消息 id 或动态 id。
- 展示位置：聊天轻浮条、动态提醒卡、关系卡入口。
- 智能旁白文案。
- 快捷动作：`记一下`、`帮我回`、`稍后`、`忽略`。

### 聊天与动态入口

- 聊天侧由对方具体消息触发织友轻提示。
- 输入框旁按钮命名为“织友”，点击后展开当前上下文的智能旁白。
- 动态侧由单条动态触发提醒卡。
- 用户侧文案使用“记一下”；底层仍使用 `weaveSuggestion`、`woven` 表达织入状态。

### 追问策略

- 追问必须满足“高风险场景 + 强动作”双条件。
- 高风险场景：追求/暧昧、道歉、冲突缓和、老师/上级正式沟通、明显低落情绪。
- 强动作：`约一下`、`解释一下`、`先道歉`、`认真说明`、`正式推进`。
- MVP 最多追加一个轻量追问。

### 记录确认模型

记录链路必须独立于 AI 建议链路。建议新增或等价实现 `MemoryCaptureSuggestion`，用于表达“这件事是否值得记住”，而不是表达“现在该怎么回复”。

`MemoryCaptureSuggestion` 至少包含：

- `title`：AI 提取的记忆标题。
- `detail`：AI 提取的补充说明。
- `sourceId`：来源消息 id 或动态 id。
- `privacyText`：固定解释文案，默认 `织友会把这件事记到你的私有星图里`。
- `editableFields`：第一版固定为 `title`、`detail`。

记录状态流转：

```text
candidate → confirm/edit → woven
```

实现约束：

- `记一下` 只进入记录确认，不直接保存。
- `编辑` 只修改 `title` 和 `detail`。
- 编辑不得改变触发来源、记忆类型、温度权重。
- 点击 `确认记下` 后才调用织入流程。
- 完成反馈使用 `已记到你的私有星图`。
- 聊天当下不提示 `关系温度已更新`。

### AI 建议模型

AI 建议链路必须独立于记录确认链路。建议新增或等价实现 `ActionSuggestion`，用于表达“此刻可以怎样回复或行动”，而不是表达“这件事是否要记入星图”。

`ActionSuggestion` 至少包含：

- `triggerId`：来源消息 id 或动态 id。
- `friendId`：建议关联的好友。
- `scenario`：行动场景，例如 `birthdayCare`、`lightCare`、`reconnect`、`projectSync`、`conflictSoften`。
- `narration`：智能旁白文案，例如 `要不要回一句生日祝福？`
- `options`：A/B/C/D 选项列表。
- `proactiveLevel`：主动提醒强度，第一版可用 `silent`、`low`、`medium`。
- `requiresBoundaryQuestion`：是否需要边界追问。
- `draft`：生成后的草稿，可为空。
- `adjustments`：生成后微调选项，固定包含 `更自然`、`更克制`、`稍微靠近`、`发送`。

AI 建议状态流转：

```text
available → optionSelected → boundaryQuestion? → draftGenerated → adjusted? → userSendOrDismiss
```

实现约束：

- AI 建议不自动发送消息。
- AI 建议不自动保存记忆。
- AI 建议不调用 `weaveSuggestion`，除非用户另行完成记录确认。
- 普通选项直接生成草稿。
- 高分寸选项最多追加一个边界追问。
- 用户可以忽略 AI 建议，忽略不影响候选记忆状态。
- 聊天页 AI 建议展示在输入框上方左侧 Action Dock；动态页 AI 建议展示在动态卡片的建议分区。
