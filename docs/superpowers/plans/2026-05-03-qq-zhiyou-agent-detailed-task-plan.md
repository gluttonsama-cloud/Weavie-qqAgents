# QQ 织友智能体 详细开发任务规划

> **执行要求：** 后续开发以本文档为准。每个任务必须按顺序完成、验证、再进入下一任务。不要跳过测试，不要把智能体决策写死在页面里，不要提前接真实 QQ 数据或真实大模型。

**项目目标：** 在现有 Flutter QQ 原型中实现“QQ 织友智能体”最小可演示版本：聊天和动态中的朋友信号被智能体感知，用户确认后织入社交记忆星图，并通过关系温度、关系解释和选择式行动引导，帮助用户自然、有分寸地维护朋友关系。

**当前基础：**

- 工作区：`D:\AAAwork\qq_agent`
- Flutter 项目：`D:\AAAwork\qq_agent\qq_prototype`
- 当前主要代码：`qq_prototype/lib/main.dart`
- 产品方案：`docs/QQ织友智能体_迭代方案_朋友关系陪伴系统.md`
- 技术路线：`docs/QQ织友智能体_技术路线与架构方案.md`

**核心技术路线：**

- Flutter 继续作为客户端框架。
- 最小可演示版本使用本地模拟数据和确定性规则，不接真实 QQ 数据，不接真实模型 API。
- 智能体架构采用：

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

**最终验收闭环：**

1. 用户打开“小陈”聊天页。
2. 点击“织友”。
3. 智能体识别生日、赶 AIGC 比赛、共同话题。
4. 用户点击“织入”。
5. 小陈出现在记忆星图中。
6. 点击小陈节点打开关系卡。
7. 进入行动引导，选择“带上比赛梗”。
8. 生成生日祝福草稿。
9. 点击发送后关系状态更新为“已关心”。
10. 用户打开动态页。
11. 小雨动态下方出现织友提醒。
12. 用户点击“织入”或“行动引导”。
13. 小雨的动态记忆进入星图和关系卡。

---

## 一、开发纪律

### 1.1 必须遵守

- 每个任务完成后运行对应测试。
- 每个页面只负责展示和交互，不直接写智能体判断逻辑。
- 所有聊天和动态提醒都必须由 `ZhiyouAgentOrchestrator` 生成。
- 所有进入星图的记忆都必须经过用户确认。
- 所有文案必须低压力，不制造社交焦虑。
- 所有最小可演示版本的智能体输出必须是确定性的，保证演示稳定。
- 所有新增文件放在本文档指定路径。

### 1.2 禁止事项

- 禁止在页面里直接用 `if text.contains(...)` 拼智能体逻辑。
- 禁止自动发送消息。
- 禁止默认保存聊天明文。
- 禁止把“动态”只当作星图数据，不做动态页入口。
- 禁止引入复杂状态管理库，除非本文档后续明确要求。
- 禁止引入真实模型 API。
- 禁止一次性重写所有界面风格，现有 QQ 原型感要保留。

### 1.3 验证命令

在 `qq_prototype` 目录下运行：

```powershell
flutter analyze
flutter test
flutter run -d windows
```

如果当前机器没有 Windows Flutter 桌面能力，至少运行：

```powershell
flutter analyze
flutter test
```

---

## 二、目标目录结构

开发完成后，`qq_prototype/lib` 应接近以下结构：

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

测试目录：

```text
qq_prototype/test/
  agent/
    zhiyou_agent_orchestrator_test.dart
  services/
    action_guide_engine_test.dart
    signal_detector_test.dart
    temperature_engine_test.dart
  widgets/
    dynamic_flow_test.dart
    zhiyou_flow_test.dart
```

---

## 三、阶段 0：基线检查

### 任务 0.1：确认 Flutter 项目可运行

**目的：** 确认开发前项目状态，避免后续把环境问题误判成功能问题。

**工作目录：**

```text
D:\AAAwork\qq_agent\qq_prototype
```

**步骤：**

- [ ] 运行：

```powershell
flutter --version
```

- [ ] 运行：

```powershell
flutter pub get
```

- [ ] 运行：

```powershell
flutter analyze
```

- [ ] 运行：

```powershell
flutter test
```

**预期结果：**

- `flutter pub get` 成功。
- 如果已有代码存在 analyze 问题，记录具体问题，不要先改功能。
- 如果当前没有测试或默认测试不适配，记录现状。

**验收：**

- 开发者知道当前项目是否能 analyze/test。
- 如果失败，必须先在开发记录里写清楚失败原因。

---

## 四、阶段 1：拆分现有单文件原型

### 任务 1.1：创建基础目录

**目的：** 为后续模块化做准备。

**创建目录：**

```text
qq_prototype/lib/agent
qq_prototype/lib/data
qq_prototype/lib/models
qq_prototype/lib/screens
qq_prototype/lib/services
qq_prototype/lib/state
qq_prototype/lib/theme
qq_prototype/lib/widgets
```

**步骤：**

- [ ] 创建上述目录。
- [ ] 不移动代码，只建目录。

**验收：**

- 目录存在。
- `main.dart` 暂不变化。

### 任务 1.2：拆出模型文件

**目的：** 把 `main.dart` 中的数据模型拆出，降低后续修改风险。

**创建文件：**

- `lib/models/message.dart`
- `lib/models/conversation.dart`

**实现要求：**

`message.dart`：

```dart
class Message {
  final String text;
  final bool isMe;
  final String time;

  const Message({
    required this.text,
    required this.isMe,
    required this.time,
  });
}
```

`conversation.dart`：

```dart
import 'package:flutter/material.dart';
import 'message.dart';

class Conversation {
  final String id;
  final String name;
  final String avatar;
  final Color themeColor;
  final List<Message> messages;
  int unreadCount;
  bool isTyping;

  Conversation({
    required this.id,
    required this.name,
    required this.avatar,
    required this.themeColor,
    required this.messages,
    this.unreadCount = 0,
    this.isTyping = false,
  });

  String get lastMessage => messages.isNotEmpty ? messages.last.text : '';
  String get lastTime => messages.isNotEmpty ? messages.last.time : '';
}
```

**修改文件：**

- `lib/main.dart`

**步骤：**

- [ ] 从 `main.dart` 删除原 `Message`。
- [ ] 从 `main.dart` 删除原 `Conversation`。
- [ ] 在需要处导入模型文件。

**验证：**

```powershell
flutter analyze
```

**验收：**

- 无未定义 `Message` / `Conversation` 错误。
- 界面行为不变。

### 任务 1.3：拆出主题

**创建文件：**

- `lib/theme/app_theme.dart`

**实现要求：**

```dart
import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  return ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF0099FF),
    scaffoldBackgroundColor: const Color(0xFFF5F6F8),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    useMaterial3: true,
  );
}
```

**修改文件：**

- `lib/main.dart`

**步骤：**

- [ ] 在 `main.dart` 中使用 `buildAppTheme()`。

**验收：**

- `main.dart` 不再直接写完整 `ThemeData`。
- 界面视觉不变。

### 任务 1.4：拆出 AppState

**创建文件：**

- `lib/state/app_state.dart`

**迁移内容：**

- `AppState`
- 当前会话列表
- `currentChatId`
- `onUpdate`
- `notify`
- `clearUnread`
- `addMessage`
- `_getReply`

**注意：**

- 先保持原行为不变。
- 后续演示数据会移到 `DemoData`，本任务不做产品数据替换。

**验证：**

```powershell
flutter analyze
```

**验收：**

- 消息发送、自动回复、未读清除仍能工作。

### 任务 1.5：拆出页面与组件

**创建文件：**

- `lib/screens/main_tab_screen.dart`
- `lib/screens/message_list_screen.dart`
- `lib/screens/chat_page.dart`
- `lib/widgets/chat_bubble.dart`
- `lib/widgets/input_bar.dart`

**拆分规则：**

- `MainTabScreen` 放入 `main_tab_screen.dart`。
- `MessageListScreen` 放入 `message_list_screen.dart`。
- `ChatPage` 放入 `chat_page.dart`。
- 气泡绘制、头像和 `BubblePainter` 放入 `chat_bubble.dart`。
- 输入框和扩展面板放入 `input_bar.dart`。

**main.dart 最终只保留：**

```dart
import 'package:flutter/material.dart';
import 'screens/main_tab_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const QQApp());
}

class QQApp extends StatelessWidget {
  const QQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QQ 织友智能体',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainTabScreen(),
    );
  }
}
```

**验证：**

```powershell
flutter analyze
flutter test
```

**验收：**

- `main.dart` 简洁。
- 消息列表、聊天页、输入栏、抽屉仍可用。
- 不引入新功能。

---

## 五、阶段 2：建立演示数据

### 任务 2.1：创建演示数据文件 DemoData

**创建文件：**

- `lib/data/demo_data.dart`

**目的：** 所有演示用户、聊天、动态、初始关系数据集中管理。

**演示用户：**

| id | 名称 | 关系 | 场景 |
|---|---|---|---|
| chen | 小陈 | 朋友 | 生日 + AIGC 比赛 |
| ajie | 阿杰 | 朋友 | 21 天未联系 |
| xiaoyu | 小雨 | 朋友 / 有好感 | 低能量动态 |
| xiaolin | 小林 | 项目队友 / 同学 | 项目 ddl 动态 |

**会话要求：**

小陈：

```text
小陈：下周三我生日，不过估计还在赶 AIGC 比赛。
我：这么惨？那到时候必须吃顿好的。
小陈：哈哈，先活过这周再说。
```

阿杰：

```text
阿杰：上次那个游戏更新你看了吗？
我：还没，感觉这次改动挺多。
```

小雨：

```text
小雨：周末那个歌单我听了，还挺舒服。
我：对吧，我也觉得适合晚上听。
```

小林：

```text
小林：答辩素材我先整理一版。
我：好，我这边看 PPT 结构。
```

**动态要求：**

```text
小雨：今天真的累到不想说话。
小林：答辩 PPT 初稿周五前得同步一下。
小陈：AIGC 比赛 ddl 又近了一点。
```

### 任务 2.2：替换原 Death Note 数据

**修改文件：**

- `lib/state/app_state.dart`
- `lib/data/demo_data.dart`

**步骤：**

- [ ] 删除 `夜神月`、`L`、`弥海砂` 数据。
- [ ] 使用 `DemoData.conversations` 初始化会话。
- [ ] 后续动态用 `DemoData.dynamics` 初始化。

**验收：**

- 消息列表显示小陈、阿杰、小雨、小林。
- 不再出现 Death Note 文案。

---

## 六、阶段 3：定义 智能体核心模型

### 任务 3.1：定义信号模型

**创建文件：**

- `lib/models/detected_signal.dart`

**必须包含：**

```dart
enum SignalSource { chat, dynamic, group, profile }
enum SignalType { birthday, status, topic, event, emotion, reconnect, project }
enum SensitivityLevel { low, medium, high }
```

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

**注意：**

- `ActionScenario` 来自 `action_guide.dart`。
- 如果循环导入，先把 `ActionScenario` 定义在 `action_guide.dart`，`detected_signal.dart` 单向 import 它。

**验收：**

- 模型可被 service 和 agent 层引用。

### 任务 3.2：定义社交记忆模型

**创建文件：**

- `lib/models/social_memory.dart`

**必须包含：**

```dart
enum MemoryType { birthday, status, topic, event, dynamic, promise }
enum MemoryStatus { candidate, woven, muted }
enum MemoryVisibility { private, hidden }
```

```dart
class SocialMemory {
  final String id;
  final String friendId;
  final MemoryType type;
  final String title;
  final String detail;
  final String sourceText;
  final DateTime createdAt;
  final bool affectsTemperature;
  final MemoryStatus status;
  final MemoryVisibility visibility;
}
```

**验收：**

- 记忆可以表示候选、已织入、忽略三类状态。
- 记忆有 `affectsTemperature`，后续用于“只保存不参与温度”。

### 任务 3.3：定义动态模型

**创建文件：**

- `lib/models/qzone_dynamic.dart`

**必须包含：**

```dart
class QzoneDynamic {
  final String id;
  final String friendId;
  final String friendName;
  final String avatar;
  final String content;
  final DateTime publishedAt;
  final List<String> detectedMemoryIds;
  final bool isWoven;
  final ActionScenario? suggestedScenario;
}
```

**验收：**

- 动态可展示。
- 动态可记录是否已织入。
- 动态可关联行动引导场景。

### 任务 3.4：定义关系模型

**创建文件：**

- `lib/models/relationship.dart`

**必须包含：**

```dart
enum RelationshipType { friend, crush, classmate, projectMate, teacher, family }
enum RelationshipStatus {
  birthdaySoon,
  longUnseen,
  lightCare,
  stable,
  collaborationSmooth,
  cared,
}
```

```dart
class TemperatureBreakdown {
  final int interaction;
  final int importantMemory;
  final int sharedTopic;
  final int activeCare;
  final int feedback;
}
```

```dart
class RelationshipProfile {
  final String friendId;
  final String friendName;
  final List<RelationshipType> types;
  final int temperature;
  final RelationshipStatus status;
  final TemperatureBreakdown breakdown;
  final List<String> changeReasons;
  final List<SocialMemory> recentMemories;
  final ActionScenario? recommendedScenario;
  final String recommendedAction;
}
```

**验收：**

- 关系画像能承载温度、状态、解释原因、行动场景。

### 任务 3.5：定义行动引导模型

**创建文件：**

- `lib/models/action_guide.dart`

**必须包含：**

```dart
enum ActionScenario { birthdayCare, reconnect, lightCare, projectSync }
```

```dart
class ActionOption {
  final String id;
  final String label;
  final bool requiresBoundaryQuestion;
}
```

```dart
class ActionGuidePlan {
  final String id;
  final String friendId;
  final ActionScenario scenario;
  final String title;
  final String context;
  final List<ActionOption> options;
}
```

```dart
class GeneratedMessage {
  final String optionId;
  final String text;
  final List<String> tweaks;
}
```

**验收：**

- 支持普通选项直接生成。
- 支持高分寸选项追加追问。

### 任务 3.6：定义星图模型

**创建文件：**

- `lib/models/star_map.dart`

**必须包含：**

```dart
enum StarNodeType { friend, topic, 生日记忆, dynamic, event, status }
```

```dart
class StarNode {
  final String id;
  final String label;
  final StarNodeType type;
  final String? friendId;
  final double x;
  final double y;
  final double size;
  final double brightness;
}
```

```dart
class StarEdge {
  final String fromNodeId;
  final String toNodeId;
  final double strength;
}
```

**验收：**

- 星图可用静态布局绘制。
- 动态节点有独立类型。

---

## 七、阶段 4：实现 智能体服务层

### 任务 4.1：实现 SignalDetector

**创建文件：**

- `lib/services/signal_detector.dart`

**创建测试：**

- `test/services/signal_detector_test.dart`

**接口要求：**

```dart
class SignalDetector {
  List<DetectedSignal> detectForConversation(Conversation conversation);
  List<DetectedSignal> detectForDynamic(QzoneDynamic dynamic);
}
```

**聊天规则：**

- 包含 `生日` 和 `下周三`：
  - `SignalType.birthday`
  - summary：`小陈生日：下周三`
  - sensitivity：`low`
  - confidence：`0.95`
- 包含 `AIGC`：
  - `SignalType.topic`
  - summary：`共同话题：AIGC 比赛`
- 包含 `赶` 和 `比赛`：
  - `SignalType.event`
  - summary：`近期状态：正在赶比赛`

**动态规则：**

- 小雨动态包含 `累` 或 `不想说话`：
  - `SignalType.emotion`
  - summary：`小雨刚发了低能量动态`
  - 场景：`ActionScenario.lightCare`
  - sensitivity：`medium`
- 小林动态包含 `PPT`、`周五`、`同步`：
  - `SignalType.project`
  - summary：`项目事项：答辩 PPT 初稿周五前同步`
  - 场景：`ActionScenario.projectSync`
- 小陈动态包含 `AIGC`、`ddl`：
  - `SignalType.event`
  - summary：`AIGC 比赛 ddl 将近`

**测试要求：**

- [ ] 小陈聊天返回 3 个信号。
- [ ] 小雨动态返回 1 个情绪信号和 `lightCare` 场景。
- [ ] 小林动态返回 1 个项目信号和 `projectSync` 场景。
- [ ] 普通无关动态返回空数组。

**验证：**

```powershell
flutter test test/services/signal_detector_test.dart
```

### 任务 4.2：实现 TemperatureEngine

**创建文件：**

- `lib/services/temperature_engine.dart`

**创建测试：**

- `test/services/temperature_engine_test.dart`

**接口要求：**

```dart
class TemperatureEngine {
  RelationshipProfile buildProfile({
    required String friendId,
    required List<SocialMemory> memories,
  });
}
```

**最小可演示版本 固定目标：**

| 好友 | 温度 | 状态 | 原因 |
|---|---:|---|---|
| 小陈 | 61℃ | 生日将近 | 生日、AIGC 比赛、正在赶比赛 |
| 阿杰 | 48℃ | 久未照看 | 21 天未联系、上次话题是游戏更新 |
| 小雨 | 66℃ | 适合轻关心 | 低能量动态、互动变多、有好感关系 |
| 小林 | 72℃ | 协作顺畅 | 项目队友、PPT 初稿、周五同步 |

**计算规则：**

- 基础分：50。
- 生日记忆：+6。
- 共同话题：+5。
- 近期状态或事项：+4。
- 久未联系：-7。
- 朋友或有好感关系中的情绪动态：+6。
- 项目承诺：+12。
- 限制范围：`0..100`。

**解释要求：**

`changeReasons` 必须是用户能看懂的中文，例如：

```text
记录了小陈生日
你们最近聊过 AIGC 比赛
对方表达了还在赶比赛的近况
```

**测试要求：**

- [ ] 小陈 profile 温度为 61。
- [ ] 阿杰 profile 温度为 48。
- [ ] 小雨 profile 状态为 `lightCare`。
- [ ] 小林 profile 状态为 `collaborationSmooth`。
- [ ] 所有温度都在 `0..100`。

### 任务 4.3：实现 ActionGuideEngine

**创建文件：**

- `lib/services/action_guide_engine.dart`

**创建测试：**

- `test/services/action_guide_engine_test.dart`

**接口要求：**

```dart
class ActionGuideEngine {
  ActionGuidePlan buildPlan({
    required String friendId,
    required ActionScenario scenario,
  });

  GeneratedMessage generate({
    required ActionScenario scenario,
    required String optionId,
    String? boundaryOptionId,
  });
}
```

**生日场景选项：**

```text
轻松一点
走心一点
带上比赛梗
发个表情包
先不打扰
```

**生日“带上比赛梗”生成：**

```text
生日快乐！今天先别管比赛和 ddl，给自己放个小假，找机会吃顿好的。
```

**久未联系选项：**

```text
顺着上次话题
发个轻松表情
问问近况
分享一个内容
先放一放
```

**久未联系生成：**

```text
你上次说的那个游戏更新我看到了，感觉这次改动还挺有意思的哈哈。
```

**小雨轻关心选项：**

```text
轻轻关心
顺着情绪回应
发个表情
约个轻松活动
先不打扰
```

**小雨“轻轻关心”生成：**

```text
看到你说今天很累，辛苦啦。早点休息，别硬撑。
```

**小雨“约个轻松活动”必须追加边界追问：**

```text
这次邀约想留多少余地？
[直接一点] [留点余地] [先试探一下]
```

**小林项目同步选项：**

```text
轻松问进度
正式同步安排
温和催一下
整理成待办
约个时间对齐
```

**小林“正式同步安排”生成：**

```text
我看你说 PPT 初稿周五前同步，要不我们今晚先对一下结构，我把需要补的部分列出来。
```

**测试要求：**

- [ ] 每个场景返回正确选项。
- [ ] 小雨强行动选项要求追问。
- [ ] 普通选项不要求追问。
- [ ] 生成文案完全匹配预期，保证 演示稳定。

### 任务 4.4：实现 StarMapBuilder

**创建文件：**

- `lib/services/star_map_builder.dart`

**接口要求：**

```dart
class StarMapBuilder {
  StarMapData build({
    required List<RelationshipProfile> profiles,
    required List<SocialMemory> memories,
  });
}
```

如果没有 `StarMapData`，在 `star_map.dart` 中补：

```dart
class StarMapData {
  final List<StarNode> nodes;
  final List<StarEdge> edges;
}
```

**节点要求：**

- 每个好友一个 好友节点。
- 已织入生日生成 生日节点。
- 已织入话题生成 话题节点。
- 已织入动态生成 动态节点。
- 已织入事项生成 事项节点。

**位置要求：**

最小可演示版本 使用固定坐标：

| 节点 | x | y |
|---|---:|---:|
| 小陈 | 0.35 | 0.35 |
| 阿杰 | 0.72 | 0.42 |
| 小雨 | 0.45 | 0.68 |
| 小林 | 0.68 | 0.72 |

坐标按画布宽高比例换算。

**亮度规则：**

```text
brightness = temperature / 100
```

**验收：**

- 已织入动态能在星图中显示为 动态节点。
- 好友温度越高节点越亮。

---

## 八、阶段 5：实现 智能体编排层

### 任务 5.1：定义 AgentSuggestion

**创建文件：**

- `lib/agent/agent_suggestion.dart`

**必须包含：**

```dart
class AgentSuggestion {
  final String id;
  final String friendId;
  final SignalSource source;
  final List<DetectedSignal> signals;
  final List<SocialMemory> candidateMemories;
  final ActionScenario? scenario;
  final String surfaceText;
  final String explanation;
  final bool requiresBoundaryQuestion;
}
```

**验收：**

- 聊天和动态都能用同一个建议对象表达。

### 任务 5.2：实现 AgentPolicyEngine

**创建文件：**

- `lib/agent/agent_policy_engine.dart`

**必须包含枚举：**

```dart
enum SurfaceType { chatCard, dynamicCard, starMapToday, none }
enum ReminderStrength { silent, low, medium, high }
```

**接口：**

```dart
class AgentPolicyDecision {
  final bool shouldSurface;
  final SurfaceType surfaceType;
  final ReminderStrength strength;
  final bool requiresBoundaryQuestion;
  final String reason;
}
```

```dart
class AgentPolicyEngine {
  AgentPolicyDecision decide({
    required DetectedSignal signal,
    required RelationshipProfile profile,
  });
}
```

**最小可演示版本策略：**

- 生日记忆：显示 chatCard，low。
- emotion dynamic：显示 dynamicCard，medium，需要克制文案。
- project dynamic：显示 dynamicCard，low。
- topic only：如果没有其他信号，可不主动弹强提醒。

**验收：**

- 页面不判断提醒强弱。
- 页面只根据 `AgentPolicyDecision` 展示。

### 任务 5.3：实现 ExplanationBuilder

**创建文件：**

- `lib/agent/explanation_builder.dart`

**接口：**

```dart
class ExplanationBuilder {
  String buildSignalExplanation(DetectedSignal signal);
  String buildTemperatureExplanation(RelationshipProfile profile);
  String buildActionExplanation(ActionScenario scenario);
}
```

**示例输出：**

小雨动态：

```text
小雨刚发了低能量动态，你们最近互动变多，适合轻轻关心一下，不需要追问太多。
```

小陈生日：

```text
小陈提到了生日和 AIGC 比赛，这些信息适合织入记忆，生日当天可以发一条轻松祝福。
```

**验收：**

- 关系解析页和提醒卡都可以复用解释。

### 任务 5.4：实现 ZhiyouAgentOrchestrator

**创建文件：**

- `lib/agent/zhiyou_agent_orchestrator.dart`

**创建测试：**

- `test/agent/zhiyou_agent_orchestrator_test.dart`

**接口：**

```dart
class ZhiyouAgentOrchestrator {
  AgentSuggestion? inspectChat(String conversationId);
  AgentSuggestion? inspectDynamic(String dynamicId);
  void weaveSuggestion(String suggestionId);
  ActionGuidePlan startActionGuide(String friendId, ActionScenario scenario);
  GeneratedMessage generateMessage({
    required ActionScenario scenario,
    required String optionId,
    String? boundaryOptionId,
  });
}
```

**依赖：**

- `AppState`
- `SignalDetector`
- `TemperatureEngine`
- `ActionGuideEngine`
- `AgentPolicyEngine`
- `ExplanationBuilder`

**最小可演示版本行为：**

- `inspectChat('chen')` 返回包含 3 个信号的 `AgentSuggestion`。
- `inspectDynamic('dynamic_xiaoyu_low_energy')` 返回 lightCare 建议。
- 如果没有信号，返回 `null`。
- `weaveSuggestion` 将候选记忆变为 已织入记忆。

**测试要求：**

- [ ] 小陈聊天 suggestion 不为空。
- [ ] 小陈 suggestion 包含生日记忆。
- [ ] 小雨动态 suggestion 不为空。
- [ ] 小雨 suggestion 的 场景 是 `lightCare`。
- [ ] 无关动态返回 null。

**验收：**

- 后续界面只调用编排器。

---

## 九、阶段 6：扩展 AppState

### 任务 6.1：保存动态、记忆和建议

**修改文件：**

- `lib/state/app_state.dart`

**新增状态：**

```dart
final List<QzoneDynamic> dynamics;
final List<SocialMemory> memories;
final Map<String, AgentSuggestion> suggestionsById;
```

**新增方法：**

```dart
void addCandidateSuggestion(AgentSuggestion suggestion);
void weaveMemories(List<SocialMemory> candidateMemories);
void weaveDynamic(String dynamicId, AgentSuggestion suggestion);
List<SocialMemory> memoriesForFriend(String friendId);
RelationshipProfile profileForFriend(String friendId);
```

**行为要求：**

- 候选记忆 不进入星图。
- 只有 `MemoryStatus.woven` 进入星图。
- 动态织入后，dynamic 的 `isWoven` 变为 true。

**验收：**

- 小陈点击“织入”后 memories 增加。
- 小雨动态点击“织入”后 memories 增加。

### 任务 6.2：状态通知

**修改文件：**

- `lib/state/app_state.dart`

**要求：**

- 每次 weave 后调用 `notify()`。
- 每次发送生成消息后调用 `notify()`。
- 每次动态状态变化后调用 `notify()`。

**验收：**

- 星图页能响应状态变化。

---

## 十、阶段 7：聊天侧织友体验

### 任务 7.1：在聊天页拆开记录入口与 AI 建议入口

**修改文件：**

- `lib/widgets/input_bar.dart`
- `lib/screens/chat_page.dart`
- `lib/agent/zhiyou_agent_orchestrator.dart`

**界面要求：**

- 输入框旁保留轻量 `织友` 按钮，用于主动呼出 AI 建议 Action Dock。
- 对方具体消息触发记录信号时，在消息下方出现 `记一下` 轻胶囊。
- 记录入口和 AI 建议入口视觉相邻但职责分离：记录回答“要不要记住”，AI 建议回答“要不要怎么回应”。

**交互：**

- 消息旁 `记一下` 调用：

```dart
ZhiyouAgentOrchestrator.inspectChatForMemoryCapture(conversation.id)
```

- 输入框旁 `织友` 调用：

```dart
ZhiyouAgentOrchestrator.inspectChatForAction(conversation.id)
```

- 有记录候选：打开输入框上方、聊天区域下半部分的悬浮记忆卡组。
- 有 AI 建议：打开输入框上方左侧 Action Dock。
- 无 AI 建议：显示 `暂时没有合适的建议`。

**验收：**

- 小陈聊天页消息下方出现 `记一下`，点击后打开记忆卡组。
- 小陈聊天页点击输入框旁 `织友` 后出现 Action Dock。
- 阿杰聊天页如果只有久未联系状态，可以后续由星图今日提醒，不强制聊天内提示。

### 任务 7.2：实现悬浮记忆卡组

**创建文件：**

- `lib/agent/memory_capture_suggestion.dart`
- `lib/widgets/zhiyou_memory_card_stack.dart`

**展示内容：**

- 同一来源识别出多条记忆时逐条拆分，不合并成一张大卡。
- 小陈聊天中的生日和 AIGC 比赛应拆成两张：

```text
[重要日子] 小陈生日将近
[近期事项] 小陈最近在赶 AIGC 比赛
```

- 每张卡只展示：轻标签、页码、主标题、价值说明、来源溯源、`忽略 / 修改 / 记入这条`。
- 卡片不展示整段聊天明文；`查看原文` 只滚动并高亮触发消息。
- 下一张预览卡只读，不渲染 `忽略 / 修改 / 记入这条 / 查看原文` 等可操作文本。
- 点击 `修改` 后进入自然句 token 编辑态，时间与提醒方式使用 chips。

**交互：**

- `记入这条`：只保存当前卡对应的一条记忆。
- `忽略`：只忽略当前卡并切到下一张。
- `修改`：只允许轻编辑标题表达、时间提示和提醒方式，不开放记忆类型、触发来源、温度权重。
- 单条保存反馈：`已记入：<记忆标题>`。
- 卡组全部处理完成反馈：`已记入 X 条朋友记忆 · 查看星图` 或 `已记入星图`。
- 聊天当下不得提示 `关系温度已更新`。

**验收：**

- 点击消息旁 `记一下` 后出现悬浮记忆卡组，不出现强模态弹窗。
- 点击第一张 `记入这条` 后只保存生日记忆，并切到 AIGC 比赛卡。
- 预览卡不会导致测试或可访问性重复读出当前卡操作。

### 任务 7.3：实现聊天侧 AI 建议 Action Dock

**修改文件：**

- `lib/models/action_guide.dart`
- `lib/services/action_guide_engine.dart`
- `lib/agent/zhiyou_agent_orchestrator.dart`
- `lib/widgets/input_bar.dart`

**模型要求：**

- 新增 `ActionGuideContext`，包含 `friendId`、`friendName`、`scenario`、`signals`、`relationshipTone`。
- `ActionGuideEngine.buildPlan` 使用 context 生成问题、上下文、选项。
- 页面只渲染 `ActionGuidePlan`，不得在 UI 中写死小陈、小雨、小林等演示人物。

**展示内容：**

- Action Dock 顶部显示场景问题，例如：

```text
想怎么祝福小陈？
```

- 右上角固定公共退让动作：`暂不回复`。
- 右侧 `X` 只表示关闭 dock。
- 下方 chips 只放业务回复方向，例如：`轻松一点`、`走心一点`、`带上比赛梗`、`发个表情包`。
- `暂不回复` 不进入 `ActionGuidePlan.options`。

**交互：**

- 点击普通选项后直接生成草稿并填入输入框。
- 点击高分寸强动作时才追加一个边界追问。
- 点击 `暂不回复`：关闭 dock，不生成草稿，不保存记忆，不发送消息。
- AI 建议不得调用记录确认或织入流程。

**草稿微调：**

```text
更自然 / 更克制 / 稍微靠近 / 发送
```

- 三个微调按钮调用结构化 `DraftAdjustment`。
- `发送` 必须由用户点击后才把草稿作为本地消息加入聊天。

**验收：**

- 小陈生日 Action Dock 显示四个业务 chips。
- 选择 `带上比赛梗` 后直接生成草稿，不进入记录确认。
- 草稿后显示 `更自然 / 更克制 / 稍微靠近 / 发送`。
- 点击 `暂不回复` 后不保存记忆、不生成草稿、不发送消息。

### 任务 7.4：聊天侧组件流程测试

**创建文件：**

- `test/widgets/zhiyou_flow_test.dart`

**测试流程：**

- [ ] 启动 app。
- [ ] 打开小陈聊天。
- [ ] 点击消息旁 `记一下`。
- [ ] 看到悬浮记忆卡组第一张 `[重要日子] 小陈生日将近`。
- [ ] 点击 `记入这条` 后只保存一条记忆，并切到 `[近期事项] 小陈最近在赶 AIGC 比赛`。
- [ ] 点击输入框旁 `织友`。
- [ ] 看到 Action Dock 和 `暂不回复`。
- [ ] 选择 `带上比赛梗`。
- [ ] 看到草稿与 `更自然 / 更克制 / 稍微靠近 / 发送`。

**验收：**

```powershell
flutter test test/widgets/zhiyou_flow_test.dart
```

通过。

---

## 十一、阶段 8：动态侧织友体验

### 任务 8.1：实现动态页

**创建文件：**

- `lib/screens/dynamic_feed_screen.dart`
- `lib/widgets/dynamic_feed_item.dart`

**修改文件：**

- `lib/screens/main_tab_screen.dart`

**底部导航：**

```text
消息 / 织友 / 动态
```

**动态页界面：**

- 浅色背景。
- 每条动态包含头像、昵称、发布时间、正文。
- 动态下方可出现 `DynamicHintCard`。
- 不做复杂点赞、评论系统。

**验收：**

- 动态 tab 显示小雨、小林、小陈三条动态。

### 任务 8.2：实现动态侧记录轻提示与底部确认面板

**创建文件：**

- `lib/widgets/qzone_zhiyou_hint_bar.dart`
- `lib/widgets/qzone_memory_confirm_panel.dart`

**核心要求：**

- 动态提醒必须由 `ZhiyouAgentOrchestrator.inspectDynamic(dynamicId)` 生成。
- 动态页只负责展示 `AgentSuggestion`，不得直接调用 `SignalDetector` 或维护另一套 QZone 检测结果。
- 动态侧本阶段只做记录组件，不承载 AI 回复建议，不出现 Action Dock、草稿、微调或发送入口。
- 动态流轻提示按设计图状态 1：文案为 `这条动态有几件事可以记下`，右侧只有 `记一下` 与圆形 `X`。
- 删除动态流轻提示里的文字按钮 `忽略 / 帮我回 / 稍后`；`X` 表示关闭本条轻提示。

**动态记录确认链路：**

- `记一下 -> 底部确认面板 -> 多条候选取舍 -> 一次确认写入`。
- 动态侧只复用编排器输出的 `MemoryCaptureGroup`、`MemoryCaptureItem` 数据结构，不复用聊天侧 `ZhiyouMemoryCardStack` UI。
- 确认面板按设计图状态 3：标题 `帮你整理了几件事`，副文案 `来源：这条动态`。
- 面板列表展示多条候选，每条包含圆形勾选态、主标题、轻标签和右侧展开箭头。
- 展开项展示说明、`编辑文字`、`不记这条`；这里的 `不记这条` 只用于单条候选取舍，不是动态流轻提示的忽略按钮。
- 底部按钮为左侧 `取消`，右侧 `确认记下 N 条`。
- 保存成功后回到动态流状态 4：提示替换为 `已记下 N 条`，右侧为 `查看` + 箭头。
- 保存反馈不得展示 `关系温度更新` 等压力文案。
- 小沐 AIGC 动态必须保留且靠前展示，作为多条写入演示主场景。
- 小沐动态必须拆出 4 条候选：`报名了 AIGC 比赛`、`这个月要赶作品`、`比赛结束后想去上海`、`喜欢抹茶拿铁`，标签分别为 `事件`、`近况`、`计划`、`喜好`。
- 小沐动态图片必须呈现抹茶拿铁视觉，不使用灰色占位图。

**提示文案示例：**

```text
这条动态有几件事可以记下
[记一下] [X]

已记下 4 条
[查看] [>]
```

**实现注意：**

- `AppState` 可以保存候选建议和 dismiss 状态，但不能自行识别动态信号。
- 不再使用 `QZoneDetectionResult`、`QZoneAtomicMemoryItem` 作为动态侧专用 Agent 决策模型；动态 UI 可以有自己的展示组件，但输入必须来自通用编排结果。
- 如果后续接 AI，AI 输出应适配通用 `DetectedSignal -> AgentSuggestion -> MemoryCaptureItem`，而不是适配页面专用结构；动态记录组件本身不进入 AI 建议链路。

**验收：**

- 小沐动态靠前展示，正文包含 AIGC 比赛、赶作品、上海、抹茶拿铁。
- 小沐动态图片区域展示抹茶拿铁视觉，不是灰色占位图。
- 小沐动态下方出现 `这条动态有几件事可以记下`、`记一下`、圆形 `X`。
- 动态记录组件不显示 `帮我回 / 稍后 / 忽略 / 暂不回复 / 更自然`。
- 点击 `记一下` 后打开底部确认面板，展示 4 条候选和对应标签。
- 展开 `喜欢抹茶拿铁` 后显示 `会记到 TA 的喜好里`、`编辑文字`、`不记这条`。
- 点击 `不记这条` 后主按钮变为 `确认记下 3 条`。
- 点击确认后写入对应数量记忆，并在动态流显示 `已记下 N 条` 与 `查看`。

### 任务 8.3：动态记录组件流程测试

**创建文件：**

- `test/widgets/dynamic_flow_test.dart`

**测试流程：**

- [ ] 启动 app。
- [ ] 点击 `动态` tab。
- [ ] 看到小沐动态与 AIGC / 上海 / 抹茶拿铁内容。
- [ ] 看到抹茶拿铁图片区域。
- [ ] 看到 `这条动态有几件事可以记下`。
- [ ] 看到 `记一下` 与圆形 `X`。
- [ ] 确认不显示 `帮我回 / 稍后 / 忽略 / 暂不回复 / 更自然`。
- [ ] 点击 `记一下`。
- [ ] 看到底部确认面板 `帮你整理了几件事` 与 `来源：这条动态`。
- [ ] 看到 `报名了 AIGC 比赛 / 事件`、`这个月要赶作品 / 近况`、`比赛结束后想去上海 / 计划`、`喜欢抹茶拿铁 / 喜好`。
- [ ] 展开 `喜欢抹茶拿铁`，看到 `会记到 TA 的喜好里`、`编辑文字`、`不记这条`。
- [ ] 点击 `不记这条`，看到 `确认记下 3 条`。
- [ ] 点击确认，看到动态流反馈 `已记下 3 条` 与 `查看`。

**验收：**

```powershell
flutter test test/widgets/dynamic_flow_test.dart
```

通过。

---

## 十二、阶段 9：记忆星图

### 任务 9.1：实现 StarMapScreen

**创建文件：**

- `lib/screens/star_map_screen.dart`

**页面结构：**

```text
顶部：织友 / 今日值得关心
中部：StarMapCanvas
底部：今日 / 朋友 / 记忆 分段控制
```

**数据来源：**

- `AppState.memories`
- `TemperatureEngine`
- `StarMapBuilder`

**验收：**

- 进入 `织友` tab 可看到星图页面。

### 任务 9.2：实现 StarMapCanvas

**创建文件：**

- `lib/widgets/star_map_canvas.dart`

**视觉要求：**

- 深色但不要一味蓝黑，加入暖色节点。
- 背景有轻微粒子感。
- 人物节点比记忆节点大。
- 动态节点用小型 pulsing capsule 或轻微光点表示。
- 线条柔和，不像企业知识图谱。

**交互要求：**

- 点击人物节点打开 `RelationshipCardSheet`。
- 点击非人物节点可以 最小可演示版本 暂不响应。

**验收：**

- 小陈、小雨、小林、小阿杰能以节点出现。
- 动态记忆节点可见。

### 任务 9.3：实现 RelationshipCardSheet

**创建文件：**

- `lib/widgets/relationship_card_sheet.dart`
- `lib/widgets/temperature_meter.dart`

**小陈卡片内容：**

```text
你和小陈
朋友

关系温度：61℃
状态：生日将近

最近记忆：
- 生日：下周三
- 最近在赶 AIGC 比赛
- 上次说“先活过这周”

推荐行动：
生日当天发一条轻松祝福

[行动引导] [关系解析] [编辑记忆]
```

**小雨卡片内容：**

```text
你和小雨
朋友 / 有好感

关系温度：66℃
状态：适合轻关心

最近信号：
- 刚发动态：“今天真的累到不想说话”
- 最近互动变多
- 上次共同话题：音乐 / 周末活动

推荐行动：
轻轻关心一下，不要给对方压力

[行动引导] [关系解析] [先不打扰]
```

**验收：**

- 点击小陈节点打开小陈卡片。
- 点击小雨节点打开小雨卡片。
- 按钮能进入对应页面。

---

## 十三、阶段 10：关系解释与控制

### 任务 10.1：实现关系解析页

**创建文件：**

- `lib/screens/relationship_detail_screen.dart`

**页面内容：**

- 顶部关系概览。
- 关系类型解释。
- 温度构成。
- 最近变化原因。
- 推荐行动原因。
- 用户控制区域。

**小雨解释文案：**

```text
织友主要按“朋友 / 有好感”理解你们最近的互动，因此会更关注动态情绪、互动变化和分寸感。
这次建议轻关心，是因为小雨刚发了低能量动态，但不适合追问太多。
```

**控制按钮：**

```text
[参与温度] [仅保存，不参与温度] [删除]
```

**验收：**

- 从关系卡点击 `关系解析` 可进入。
- 能解释聊天记忆和动态记忆。

### 任务 10.2：实现温度规则页

**创建文件：**

- `lib/screens/temperature_rules_screen.dart`

**必须包含：**

```text
关系温度是你的私有关系状态参考，不是公开排名，也不是简单聊天次数。
```

说明五类信号：

```text
1. 互动频率
2. 重要记忆
3. 共同话题
4. 主动关怀
5. 关系反馈
```

说明不同关系类型：

- 朋友：生日、共同话题、久未联系。
- 有好感：情绪动态、互动变化、分寸感。
- 项目队友：任务分工、进度同步、承诺履约。

**验收：**

- 关系解析页点击 `如何计算` 可进入规则页。

---

## 十四、阶段 11：行动引导

### 任务 11.1：实现 ActionGuideScreen

**创建文件：**

- `lib/screens/action_guide_screen.dart`

**页面结构：**

```text
顶部：场景标题
说明：为什么建议这个行动
中部：行动选项
必要时：边界追问
底部：生成文案 + 微调按钮 + 发送
```

**普通场景流程：**

```text
选择行动选项
  ↓
直接生成文案
  ↓
用户微调或发送
```

**高分寸场景流程：**

```text
选择较强行动
  ↓
出现一个边界追问
  ↓
选择边界
  ↓
生成文案
```

**验收：**

- 小陈生日场景可生成祝福。
- 小雨轻关心场景可生成克制问候。
- 小雨邀约场景会追加边界追问。

### 任务 11.2：发送生成消息

**修改文件：**

- `lib/screens/action_guide_screen.dart`
- `lib/state/app_state.dart`

**行为：**

- 点击 `发送` 将生成文案加入对应聊天会话。
- 发送后更新关系状态为 `cared`。
- 显示反馈：

```text
这段关系被好好照看了一次
```

**注意：**

- 不是真实发送，只是 演示中加入本地聊天。
- 不能自动发送，必须用户点按钮。

**验收：**

- 小陈聊天中出现生成的生日祝福。
- 星图/关系卡状态更新为“已关心”。

---

## 十五、阶段 12：四条演示流程完整打通

### 任务 12.1：主线演示：小陈生日

**必须打通：**

```text
聊天页 → 织友提示 → 织入 → 星图 → 关系卡 → 行动引导 → 生成祝福 → 发送 → 温度反馈
```

**验收脚本：**

- [ ] 打开小陈聊天。
- [ ] 点击织友。
- [ ] 看到生日/AIGC/赶比赛三条线索。
- [ ] 点击织入。
- [ ] 打开织友星图。
- [ ] 点击小陈节点。
- [ ] 点击行动引导。
- [ ] 选择带上比赛梗。
- [ ] 生成生日祝福。
- [ ] 点击发送。
- [ ] 回到聊天页看到发送内容。

### 任务 12.2：支线演示：阿杰久未联系

**入口：**

- 星图今日视图。

**内容：**

```text
你和阿杰已经 21 天没有聊天。
上次共同话题：游戏更新。
关系温度：48℃
状态：久未照看。
```

**行动选项：**

```text
顺着上次话题
发个轻松表情
问问近况
分享一个内容
先放一放
```

**验收：**

- 阿杰关系卡能进入破冰行动引导。

### 任务 12.3：支线演示：小雨动态轻关心

**入口：**

- 动态页。

**内容：**

```text
小雨：今天真的累到不想说话。
```

**必须打通：**

```text
动态提醒 → 织入 → 星图 → 关系卡 → 行动引导 → 轻关心文案
```

**验收：**

- 小雨动态能被织入。
- 小雨关系卡显示动态记忆。
- 小雨行动引导体现“有分寸”。

### 任务 12.4：支线演示：小林项目同步

**入口：**

- 动态页。

**内容：**

```text
小林：答辩 PPT 初稿周五前得同步一下。
```

**必须打通：**

```text
动态提醒 → 织入 / 整理成待办入口 → 关系卡 → 项目同步行动引导
```

**验收：**

- 小林关系类型显示 `项目队友 / 同学`。
- 推荐行动不是朋友式寒暄，而是协作同步。

---

## 十六、阶段 13：视觉与文案打磨

### 任务 13.1：聊天页视觉

**要求：**

- 保持 QQ 原生轻社交感。
- 织友按钮不抢主输入框。
- 提示卡像 QQ 智能层，不像广告。

**验收：**

- 聊天页不显得像独立 AI App。

### 任务 13.2：动态页视觉

**要求：**

- 动态流轻量。
- 提醒卡在动态下方自然出现。
- 提醒卡颜色和聊天页区分，但不花哨。

**验收：**

- 刷动态时不被强打断。

### 任务 13.3：星图视觉

**要求：**

- 星图有视觉爆点。
- 不是企业知识图谱。
- 不要一整页全是深蓝。
- 节点发光、连线柔和、动态节点轻微闪动。

**验收：**

- 星图一眼能看出“社交记忆空间”。

### 任务 13.4：文案统一

**禁止文案：**

```text
关系变差
亲密度下降
你们不熟了
快去维持关系
```

**推荐文案：**

```text
久未照看
适合轻联系
适合轻关心
生日将近
互动升温中
这段关系被好好照看了一次
```

**验收：**

- 所有负向状态都温柔表达。

---

## 十七、阶段 14：测试与最终验收

### 任务 14.1：服务测试

必须通过：

```powershell
flutter test test/services/signal_detector_test.dart
flutter test test/services/temperature_engine_test.dart
flutter test test/services/action_guide_engine_test.dart
flutter test test/agent/zhiyou_agent_orchestrator_test.dart
```

### 任务 14.2：组件流程测试

必须通过：

```powershell
flutter test test/widgets/zhiyou_flow_test.dart
flutter test test/widgets/dynamic_flow_test.dart
```

### 任务 14.3：全量测试

必须通过：

```powershell
flutter analyze
flutter test
```

### 任务 14.4：手动演示验收

必须人工走完：

- [ ] 小陈聊天织入。
- [ ] 小陈星图关系卡。
- [ ] 小陈生日行动引导。
- [ ] 小雨动态织入。
- [ ] 小雨轻关心行动引导。
- [ ] 阿杰久未联系破冰。
- [ ] 小林项目同步。
- [ ] 关系解析页。
- [ ] 温度规则页。

---

## 十八、阶段 15：演示脚本

### 任务 15.1：创建演示脚本文档

**创建文件：**

- `docs/QQ织友智能体_演示脚本.md`

**脚本结构：**

```text
1. 开场：QQ 里真实关系很多，但用户容易错过重要信号。
2. 小陈聊天：织友发现生日和比赛。
3. 织入星图：记忆变成关系节点。
4. 关系卡：关系温度和推荐行动。
5. 行动引导：带上比赛梗生成祝福。
6. 动态页：小雨发低能量动态。
7. 动态织入：动态也能进入关系记忆。
8. 结尾：织友不是替用户社交，而是帮用户有分寸地照看关系。
```

**验收：**

- 脚本能支持 3-5 分钟演示。

---

## 十九、最终完成标准

开发完成必须满足：

- [ ] `flutter analyze` 通过。
- [ ] `flutter test` 通过。
- [ ] `ZhiyouAgentOrchestrator` 是聊天和动态 智能体建议的唯一入口。
- [ ] 聊天页小陈 演示完整打通。
- [ ] 动态页小雨 演示完整打通。
- [ ] 星图显示聊天记忆和动态记忆。
- [ ] 关系卡解释温度、状态和推荐行动。
- [ ] 行动引导支持普通场景和高分寸场景。
- [ ] 用户确认前不保存记忆。
- [ ] 用户不点击发送时不发送任何内容。
- [ ] 文案符合低压力、有分寸原则。
- [ ] `docs/QQ织友智能体_演示脚本.md` 已创建。

---

## 二十、开发顺序总表

严格按以下顺序执行：

1. 阶段 0：基线检查。
2. 阶段 1：拆分单文件原型。
3. 阶段 2：建立 演示数据。
4. 阶段 3：定义 智能体核心模型。
5. 阶段 4：实现 智能体服务层。
6. 阶段 5：实现 智能体编排层。
7. 阶段 6：扩展 AppState。
8. 阶段 7：聊天侧织友体验。
9. 阶段 8：动态侧织友体验。
10. 阶段 9：记忆星图。
11. 阶段 10：关系解释与控制。
12. 阶段 11：行动引导。
13. 阶段 12：四条 演示完整打通。
14. 阶段 13：视觉与文案打磨。
15. 阶段 14：测试与最终验收。
16. 阶段 15：演示脚本。

每个阶段未验收，不进入下一阶段。




## 2026-05-04 计划修订：自适应引导深度

本节覆盖本文档中旧的“层进式提问”“默认追问”“织入按钮”相关表述。后续阶段 8、9、11、12、13、15、16 均必须按本节执行。

### 1. 产品口径

- “自适应引导深度”是行动引导的正式名称。
- 织友默认只用一次选择完成引导；只有在追求、道歉、冲突、正式沟通等高分寸场景下，且用户选择强动作时，才追加一个轻量追问。
- 微调是草稿生成后的编辑辅助，不算追问。
- MVP 不做默认多轮问答，最多追加一个边界追问。

### 2. 聊天侧改法

- 聊天侧织友提示应根据“对方具体消息”触发。
- 输入框旁 AI 入口命名为“织友”。
- 点击“织友”时呼出“智能旁白”，不是打开重型 Agent 中心。
- 对方消息触发信号后，在输入框上方出现轻浮条。
- 轻浮条示例：`小陈提到生日和比赛，要不要轻轻处理一下？`
- 轻浮条按钮固定为：`记一下`、`帮我回`、`稍后`、`忽略`。
- 用户侧按钮文案使用“记一下”；底层代码仍保留 `weaveSuggestion`、`woven` 等架构命名。

### 3. 动态侧改法

- 动态仍是正式入口。
- 动态提醒卡也遵循同一套低压力动作：`记一下`、`帮我回`、`稍后`、`忽略`。
- 小雨低能量动态默认推荐轻关心，不直接推动邀约。
- 用户选择 `轻轻关心` 时直接生成草稿并显示微调按钮。
- 用户选择 `约个轻松活动` 时才追加边界追问：`这次邀约想留多少余地？`

### 4. 行动引导三档

轻场景：

```text
识别场景 → 给选项 → 生成草稿
```

中场景：

```text
识别场景 → 给选项 → 生成草稿 → 一键微调
```

高分寸场景：

```text
识别场景 → 给选项 → 追加一个边界追问 → 生成草稿
```

### 5. 实现验收新增项

- 小陈生日场景选择 `带上比赛梗` 后直接生成，不追加追问。
- 小雨低能量动态选择 `轻轻关心` 后直接生成，并出现 `更自然`、`更克制`、`稍微靠近`、`发送`。
- 小雨低能量动态选择 `约个轻松活动` 后追加一次边界追问。
- 道歉/冲突场景选择 `先道歉` 后追加一次责任表达追问。
- 普通问候、生日祝福、表情包回应不得触发追问。

### 6. 记录确认链路

- 记录 UI 与 AI 建议 UI 必须分离。
- 消息旁 `记一下` 胶囊只负责触发记录确认，不直接生成回复。
- 点击 `记一下` 后必须出现轻确认卡，而不是直接织入。
- 轻确认卡固定说明：`织友会把这件事记到你的私有星图里`。
- 轻确认卡展示 AI 提取的 `标题` 和 `补充`。
- 轻确认卡提供 `编辑` 和 `确认记下`。
- `编辑` 只允许修改标题和补充说明，不允许修改记忆类型、触发来源、温度权重。
- 点击 `确认记下` 后才进入织入流程，记忆状态从 `candidate` 变为 `woven`。
- 确认后反馈文案固定为：`已记到你的私有星图`。
- 聊天当下不得展示 `关系温度已更新` 这类压力文案。

### 7. 记录确认验收项

- [ ] 点击消息旁 `记一下` 后出现轻确认卡。
- [ ] 轻确认卡展示标题和补充。
- [ ] 点击 `编辑` 只能编辑标题和补充。
- [ ] 点击 `确认记下` 后记忆进入星图。
- [ ] 确认后反馈为 `已记到你的私有星图`。
- [ ] 不出现 `关系温度已更新` 这类即时压力文案。

### 8. AI 建议链路

- AI 建议 UI 与记录 UI 必须分离。
- 聊天页 AI 建议展示在输入框上方左侧 Action Dock。
- 输入框旁 `织友` 按钮用于主动呼出 AI 建议。
- AI 建议不使用消息旁 `记一下` 胶囊的位置。
- AI 建议不直接保存记忆，不调用织入流程。
- AI 建议首屏使用 A/B/C/D 选项，让用户快速选择回复或行动方向。
- 普通选项选择后直接生成草稿。
- 草稿生成后显示微调按钮：`更自然`、`更克制`、`稍微靠近`、`发送`。
- 高分寸选项选择后先追加一个边界追问，再生成草稿。
- AI 建议必须提供退让动作，例如 `先不打扰`、`暂时不回`、`忽略`。

### 9. AI 建议触发规则

- AI 建议采用克制主动策略。
- 可主动轻提醒的场景：生日、明显低落、冲突、正式沟通、重要项目同步。
- 普通问候、普通表情回应、纯话题信号默认不主动弹出，由用户点击 `织友` 呼出。
- 同一条消息可以同时触发记录提醒和 AI 建议，但二者对象、UI、状态、用户动作必须独立。

### 10. AI 建议验收项

- [ ] 小陈生日消息触发输入框上方 Action Dock。
- [ ] 小陈生日 Action Dock 展示 A/B/C/D 选项。
- [ ] 选择 `带上比赛梗` 后生成草稿，不进入记录确认。
- [ ] 小雨低能量动态选择 `轻轻关心` 后直接生成草稿。
- [ ] 小雨低能量动态选择 `约个轻松活动` 后追加一次边界追问。
- [ ] 点击 `发送` 前不得自动发送消息。
- [ ] AI 建议完成后不得出现 `已记到你的私有星图`，除非用户另行点击记录确认。

### 11. 记录功能悬浮卡组补充规范

- 记录功能采用 `消息入口 + 悬浮记忆卡组`。入口仍是聊天消息下方的 `记一下`，点击后在输入框上方、聊天区域下半部分显示轻量悬浮卡，不使用强模态弹窗或大底部抽屉。
- 同一来源识别出多条记忆时，必须逐条拆分确认。小陈聊天中的生日和 AIGC 比赛必须拆成两张卡：`[重要日子] 小陈生日将近`、`[近期事项] 小陈最近在赶 AIGC 比赛`。
- 卡组一次展示一张主卡，右侧露出下一张，主卡显示页码 `1 / 2`、`2 / 2`。点击 `记入这条` 或 `忽略` 后自动切到下一张。
- 单卡结构固定为：轻标签、页码、主标题、价值说明、来源溯源、`忽略 / 修改 / 记入这条`。
- 点击 `修改` 才进入轻编辑态；轻编辑态使用“自然句 + 可点 token”，例如 `[小陈] 的 [生日] 在 [下周三]`、`[小陈] 最近在赶 [AIGC 比赛]`，避免默认露出表单式标题/补充输入框。
- 时间与提醒方式使用 chips，例如 `下周三`、`生日当天`、`不设时间`、`当天提醒`、`提前一天`、`仅记录`；重要日子可以提供 `选日期` 作为二级精确日期选择入口。
- 好友名等人称指代可根据星图关系渲染为关系链接或关系预览入口，不作为自由输入字段；事项/类型 token 第一版仅展示。
- 点击 `查看原文` 后滚动到触发消息并高亮，不在卡片内堆叠大段聊天明文。
- 记录卡组与 AI 建议 UI 必须分离：记录回答“要不要记住”，AI 建议回答“要不要怎么回应”。
