# QQ 织友 Agent Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在现有 Flutter QQ 原型上实现一个可演示的“织友 Agent”闭环：聊天与动态线索识别、用户确认织入、社交记忆星图、关系温度解释、选择式行动引导。

**Architecture:** 先把当前单文件原型拆成数据模型、状态仓库、服务逻辑和页面组件四层；所有 Agent 能力先用本地 mock 规则和固定样例驱动，保证 Demo 可控。界面保留 QQ 聊天页的真实感，星图页使用自绘 Canvas 实现发光节点、柔和连线和关系卡片。

**Tech Stack:** Flutter 3 / Dart 3、Material 3、`flutter_test`、`CustomPainter`、本地内存状态管理。

**Technical Route:** See `docs/QQ织友Agent_技术路线与架构方案.md` for architecture choices, data flow, and productization path.

---

## Scope

### MVP 必须完成

- 聊天页内出现“织友”轻按钮和主动提示卡。
- 动态页展示好友动态流，并对值得记住或值得轻回应的动态给出织友提醒。
- 从“小陈生日 + AIGC 比赛”样例聊天中识别结构化记忆。
- 从“小雨低能量动态”“小林项目 ddl 动态”等样例动态中识别结构化记忆。
- 用户点击“织入”后，记忆进入本地状态，并在星图页出现人物、话题、生日/事项节点。
- 星图页支持“今日 / 朋友 / 记忆”切换，点击人物节点打开关系卡片。
- 关系卡片展示关系类型、温度、状态、最近记忆和推荐行动。
- 关系解析页解释温度构成、最近变化、推荐原因。
- 行动引导页根据场景给出选项，生成可微调话术。
- 主线 Demo：朋友生日主动关怀。
- 支线 Demo：久未联系破冰、动态触发的有好感关系轻关心、动态触发的项目队友同步。

### 暂不接入

- 真实 QQ 数据读取。
- 真实模型 API。
- 账号、云同步、持久化数据库。
- 复杂图布局算法。
- 群聊 Social Shield 完整流程；本阶段只预留数据结构和入口。

---

## File Structure

### Create

- `qq_prototype/lib/models/message.dart`：聊天消息模型。
- `qq_prototype/lib/models/conversation.dart`：会话模型。
- `qq_prototype/lib/models/detected_signal.dart`：Agent 感知到的候选社交信号。
- `qq_prototype/lib/models/social_memory.dart`：结构化记忆点、记忆类型、来源。
- `qq_prototype/lib/models/qzone_dynamic.dart`：好友动态模型和动态信号状态。
- `qq_prototype/lib/models/relationship.dart`：好友关系、关系类型、关系温度、温度构成。
- `qq_prototype/lib/models/action_guide.dart`：行动引导场景、选项、生成结果。
- `qq_prototype/lib/models/star_map.dart`：星图节点和连线模型。
- `qq_prototype/lib/agent/agent_suggestion.dart`：Agent 对聊天或动态给出的可解释建议。
- `qq_prototype/lib/agent/zhiyou_agent_orchestrator.dart`：织友 Agent 编排器，统一调用感知、策略、记忆、行动引导服务。
- `qq_prototype/lib/agent/agent_policy_engine.dart`：决定是否提醒、提醒强度、是否需要分寸追问。
- `qq_prototype/lib/agent/explanation_builder.dart`：生成提醒原因、温度原因和行动建议解释。
- `qq_prototype/lib/state/app_state.dart`：全局内存状态和变更通知。
- `qq_prototype/lib/services/signal_detector.dart`：本地 mock 线索识别。
- `qq_prototype/lib/services/temperature_engine.dart`：关系温度计算与解释。
- `qq_prototype/lib/services/action_guide_engine.dart`：选择式引导和话术生成。
- `qq_prototype/lib/data/demo_data.dart`：Demo 会话、好友、记忆、场景数据。
- `qq_prototype/lib/theme/app_theme.dart`：颜色、阴影、文本样式常量。
- `qq_prototype/lib/screens/main_tab_screen.dart`：底部导航与抽屉。
- `qq_prototype/lib/screens/message_list_screen.dart`：消息列表。
- `qq_prototype/lib/screens/chat_page.dart`：聊天页。
- `qq_prototype/lib/screens/dynamic_feed_screen.dart`：动态流与动态织友提醒入口。
- `qq_prototype/lib/screens/star_map_screen.dart`：记忆星图页。
- `qq_prototype/lib/screens/relationship_detail_screen.dart`：关系解析页。
- `qq_prototype/lib/screens/temperature_rules_screen.dart`：温度规则页。
- `qq_prototype/lib/screens/action_guide_screen.dart`：行动引导页。
- `qq_prototype/lib/widgets/chat_bubble.dart`：聊天气泡和头像。
- `qq_prototype/lib/widgets/input_bar.dart`：聊天输入栏和扩展面板。
- `qq_prototype/lib/widgets/zhiyou_hint_card.dart`：聊天内织友提示卡。
- `qq_prototype/lib/widgets/dynamic_hint_card.dart`：动态内织友提醒卡。
- `qq_prototype/lib/widgets/dynamic_feed_item.dart`：动态流单条内容。
- `qq_prototype/lib/widgets/star_map_canvas.dart`：星图 Canvas 绘制。
- `qq_prototype/lib/widgets/relationship_card_sheet.dart`：人物节点底部关系卡。
- `qq_prototype/lib/widgets/temperature_meter.dart`：温度展示和构成条。
- `qq_prototype/test/services/signal_detector_test.dart`
- `qq_prototype/test/services/temperature_engine_test.dart`
- `qq_prototype/test/services/action_guide_engine_test.dart`
- `qq_prototype/test/widgets/zhiyou_flow_test.dart`

### Modify

- `qq_prototype/lib/main.dart`：只保留 `main()`、`MaterialApp` 和主题入口。
- `qq_prototype/pubspec.yaml`：如需增加资源或测试配置再修改；MVP 不强制加依赖。

---

## Milestone 1: Stabilize Existing Prototype

### Task 1: Split the Single-File App Without Behavior Changes

**Files:**
- Create all model, state, screen, and widget files listed above.
- Modify: `qq_prototype/lib/main.dart`

- [ ] Step 1: Move `Message` into `lib/models/message.dart`.
- [ ] Step 2: Move `Conversation` into `lib/models/conversation.dart`.
- [ ] Step 3: Move `AppState` into `lib/state/app_state.dart`.
- [ ] Step 4: Move `MainTabScreen`, `MessageListScreen`, `ChatPage`, `BubblePainter` and input widgets into their own files.
- [ ] Step 5: Keep `main.dart` as:

```dart
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/main_tab_screen.dart';

void main() {
  runApp(const QQApp());
}

class QQApp extends StatelessWidget {
  const QQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QQ 织友 Agent',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainTabScreen(),
    );
  }
}
```

- [ ] Step 6: Run `flutter analyze`.
  Expected: no errors.
- [ ] Step 7: Run `flutter test`.
  Expected: tests pass or no tests found only if default test file is absent.

### Task 2: Replace Death Note Demo Data With QQ 织友 Demo Data

**Files:**
- Create: `qq_prototype/lib/data/demo_data.dart`
- Modify: `qq_prototype/lib/state/app_state.dart`

- [ ] Step 1: Add conversations for `小陈`、`阿杰`、`小雨`、`小林`.
- [ ] Step 2: Ensure 小陈 chat contains:

```text
小陈：下周三我生日，不过估计还在赶 AIGC 比赛。
我：这么惨？那到时候必须吃顿好的。
小陈：哈哈，先活过这周再说。
```

- [ ] Step 3: Ensure 阿杰 has `21 天未联系` state.
- [ ] Step 4: Ensure 小雨 has recent dynamic text `今天真的累到不想说话`.
- [ ] Step 5: Ensure 小林 is tagged `项目队友 / 同学`.
- [ ] Step 6: Add dynamic feed items:
  - 小雨：`今天真的累到不想说话。`
  - 小林：`答辩 PPT 初稿周五前得同步一下。`
  - 小陈：`AIGC 比赛 ddl 又近了一点。`
- [ ] Step 7: Run app manually and verify message list shows the four Demo users and dynamic tab shows the three Demo dynamics.

---

## Milestone 2: Core Domain Logic

### Task 3: Add Social Memory Models

**Files:**
- Create: `qq_prototype/lib/models/detected_signal.dart`
- Create: `qq_prototype/lib/models/social_memory.dart`
- Create: `qq_prototype/lib/models/qzone_dynamic.dart`
- Create: `qq_prototype/lib/models/relationship.dart`
- Create: `qq_prototype/lib/models/action_guide.dart`
- Create: `qq_prototype/lib/models/star_map.dart`

- [ ] Step 1: Define enums:

```dart
enum MemoryType { birthday, status, topic, event, dynamic, promise }
enum RelationshipType { friend, crush, classmate, projectMate, teacher, family }
enum RelationshipStatus { birthdaySoon, longUnseen, lightCare, stable, collaborationSmooth, cared }
enum ActionScenario { birthdayCare, reconnect, lightCare, projectSync }
```

- [ ] Step 2: Define additional enums:

```dart
enum SignalSource { chat, dynamic, group, profile }
enum SignalType { birthday, status, topic, event, emotion, reconnect, project }
enum SensitivityLevel { low, medium, high }
enum MemoryStatus { candidate, woven, muted }
enum MemoryVisibility { private, hidden }
```

- [ ] Step 3: Define `DetectedSignal` with `id`, `friendId`, `source`, `type`, `summary`, `evidenceSnippet`, `sensitivity`, `confidence`, `suggestedScenario`.
- [ ] Step 4: Define `SocialMemory` with `id`, `friendId`, `type`, `title`, `detail`, `sourceText`, `createdAt`, `affectsTemperature`, `status`.
- [ ] Step 5: Define `QzoneDynamic` with `id`, `friendId`, `friendName`, `content`, `publishedAt`, `detectedMemoryIds`, `isWoven`, `suggestedScenario`.
- [ ] Step 6: Define `RelationshipProfile` with `friendId`, `friendName`, `types`, `temperature`, `status`, `memories`, `recommendedAction`.
- [ ] Step 7: Define `TemperatureBreakdown` with five integer fields: `interaction`, `importantMemory`, `sharedTopic`, `activeCare`, `feedback`.
- [ ] Step 8: Define `ActionGuidePlan`, `ActionOption`, `GeneratedMessage`.
- [ ] Step 9: Define `StarNode` and `StarEdge`.

### Task 4: Add Agent Orchestrator And Policy Shell

**Files:**
- Create: `qq_prototype/lib/agent/agent_suggestion.dart`
- Create: `qq_prototype/lib/agent/zhiyou_agent_orchestrator.dart`
- Create: `qq_prototype/lib/agent/agent_policy_engine.dart`
- Create: `qq_prototype/lib/agent/explanation_builder.dart`
- Test: `qq_prototype/test/agent/zhiyou_agent_orchestrator_test.dart`

- [ ] Step 1: Define `AgentSuggestion` with `id`, `friendId`, `source`, `signals`, `candidateMemories`, `scenario`, `surfaceText`, `explanation`, `requiresBoundaryQuestion`.
- [ ] Step 2: Define `AgentPolicyEngine.decide(signal, profile)` returning whether to surface and how strong the reminder should be.
- [ ] Step 3: Define `ExplanationBuilder` methods:
  - `buildSignalExplanation`
  - `buildTemperatureExplanation`
  - `buildActionExplanation`
- [ ] Step 4: Define `ZhiyouAgentOrchestrator.inspectChat(conversationId)`.
- [ ] Step 5: Define `ZhiyouAgentOrchestrator.inspectDynamic(dynamicId)`.
- [ ] Step 6: MVP implementation may delegate to existing services and AppState, but screens must call the orchestrator instead of directly calling every service.
- [ ] Step 7: Test 小陈 chat returns an `AgentSuggestion` with birthday memory.
- [ ] Step 8: Test 小雨 dynamic returns an `AgentSuggestion` with light-care scenario.

### Task 5: Implement Signal Detection

**Files:**
- Create: `qq_prototype/lib/services/signal_detector.dart`
- Test: `qq_prototype/test/services/signal_detector_test.dart`

- [ ] Step 1: Write tests proving the detector finds three memories in 小陈 sample: birthday, status, topic.
- [ ] Step 2: Implement `SignalDetector.detectForConversation(Conversation conversation)`.
- [ ] Step 3: Implement `SignalDetector.detectForDynamic(QzoneDynamic dynamic)`.
- [ ] Step 4: Use deterministic rules:
  - Contains `生日` and `下周三` -> birthday memory.
  - Contains `赶` and `比赛` -> status/event memory.
  - Contains `AIGC` -> topic memory.
  - Dynamic contains `累` or `不想说话` -> dynamic/status memory with light-care scenario.
  - Dynamic contains `PPT` or `周五` or `同步` -> event/promise memory with project-sync scenario.
- [ ] Step 5: Run:

```powershell
flutter test test/services/signal_detector_test.dart
```

Expected: all tests pass.

### Task 6: Implement Temperature Engine

**Files:**
- Create: `qq_prototype/lib/services/temperature_engine.dart`
- Test: `qq_prototype/test/services/temperature_engine_test.dart`

- [ ] Step 1: Write tests:
  - 小陈 starts at `61℃` with `生日将近`.
  - 阿杰 is `48℃` with `久未照看`.
  - 小雨 is `66℃` with `适合轻关心`.
  - 小林 is `72℃` with `协作顺畅`.
- [ ] Step 2: Implement `TemperatureEngine.profileFor(friendId, memories)`.
- [ ] Step 3: Keep formulas simple and explainable:
  - base friend temperature: 50.
  - birthday memory: +6.
  - shared topic: +5.
  - active recent conversation: +4.
  - 21 days unseen: -7.
  - crush emotional signal: +6 but status remains gentle.
  - project commitment fulfilled: +12.
- [ ] Step 4: Clamp temperature to `0..100`.
- [ ] Step 5: Run temperature tests.

### Task 7: Implement Action Guide Engine

**Files:**
- Create: `qq_prototype/lib/services/action_guide_engine.dart`
- Test: `qq_prototype/test/services/action_guide_engine_test.dart`

- [ ] Step 1: Test birthday scenario options:
  - `轻松一点`
  - `走心一点`
  - `带上比赛梗`
  - `发个表情包`
  - `先不打扰`
- [ ] Step 2: Test generated birthday message for `带上比赛梗`:

```text
生日快乐！今天先别管比赛和 ddl，给自己放个小假，找机会吃顿好的。
```

- [ ] Step 3: Test crush `约个轻松活动` requires one boundary follow-up.
- [ ] Step 4: Implement deterministic generated copy for all four demo scenarios.

---

## Milestone 3: Chat-Side 织友 Experience

### Task 8: Add Chat Entry Button

**Files:**
- Modify: `qq_prototype/lib/screens/chat_page.dart`
- Modify: `qq_prototype/lib/widgets/input_bar.dart`

- [ ] Step 1: Add a small `织友` button near the input action area.
- [ ] Step 2: Tapping it runs `ZhiyouAgentOrchestrator.inspectChat` for current conversation.
- [ ] Step 3: If signals exist, show `ZhiyouHintCard`.
- [ ] Step 4: If no signals exist, show a low-pressure empty state: `暂时没有需要织入的线索`.

### Task 9: Build Zhiyou Hint Card

**Files:**
- Create: `qq_prototype/lib/widgets/zhiyou_hint_card.dart`
- Modify: `qq_prototype/lib/state/app_state.dart`
- Test: `qq_prototype/test/widgets/zhiyou_flow_test.dart`

- [ ] Step 1: Card title: `织友发现了值得记住的朋友信息`.
- [ ] Step 2: Render detected memories as bullet rows.
- [ ] Step 3: Add buttons: `织入`、`修改`、`忽略`.
- [ ] Step 4: `织入` calls `AppState.weaveMemories(friendId, memories)`.
- [ ] Step 5: After weaving, show feedback text: `这段关系被好好照看了一次`.
- [ ] Step 6: Widget test taps `织入` and asserts state contains 小陈 birthday memory.

---

## Milestone 4: Dynamic-Side 织友 Experience

### Task 10: Build Dynamic Feed Screen

**Files:**
- Create: `qq_prototype/lib/screens/dynamic_feed_screen.dart`
- Create: `qq_prototype/lib/widgets/dynamic_feed_item.dart`
- Create: `qq_prototype/lib/widgets/dynamic_hint_card.dart`
- Modify: `qq_prototype/lib/screens/main_tab_screen.dart`
- Modify: `qq_prototype/lib/state/app_state.dart`

- [ ] Step 1: Bottom tab `动态` opens `DynamicFeedScreen`.
- [ ] Step 2: Render Demo dynamics in a QQ-like light feed.
- [ ] Step 3: Each dynamic runs `ZhiyouAgentOrchestrator.inspectDynamic`.
- [ ] Step 4: If signals exist, show a compact `织友提醒` under that dynamic.
- [ ] Step 5: Dynamic reminder copy for 小雨:

```text
织友发现小雨刚发了低能量动态，适合轻轻关心一下。
是否加入记忆星图？
[织入] [行动引导] [忽略]
```

- [ ] Step 6: `织入` adds dynamic memory and updates the star map.
- [ ] Step 7: `行动引导` opens `ActionGuideScreen` with the matching scenario.

### Task 11: Dynamic Flow Test

**Files:**
- Create: `qq_prototype/test/widgets/dynamic_flow_test.dart`

- [ ] Step 1: Widget test starts app.
- [ ] Step 2: Open `动态` tab.
- [ ] Step 3: Assert 小雨 dynamic appears.
- [ ] Step 4: Tap `织入` on 小雨 dynamic reminder.
- [ ] Step 5: Open `织友` tab.
- [ ] Step 6: Assert 小雨 node or relationship card includes `适合轻关心`.

---

## Milestone 5: Memory Star Map

### Task 12: Add Star Map Tab

**Files:**
- Modify: `qq_prototype/lib/screens/main_tab_screen.dart`
- Create: `qq_prototype/lib/screens/star_map_screen.dart`

- [ ] Step 1: Keep bottom tabs as `消息 / 织友 / 动态`.
- [ ] Step 2: `织友` tab opens `StarMapScreen`.
- [ ] Step 3: Keep QQ native style for message tab; use darker, softer star field only inside star map.

### Task 13: Draw Star Map Canvas

**Files:**
- Create: `qq_prototype/lib/widgets/star_map_canvas.dart`
- Modify: `qq_prototype/lib/screens/star_map_screen.dart`

- [ ] Step 1: Draw background with deep blue-black gradient and subtle particles.
- [ ] Step 2: Draw friend nodes with deterministic positions.
- [ ] Step 3: Node brightness follows relationship temperature.
- [ ] Step 4: Draw topic/event nodes smaller than friend nodes.
- [ ] Step 5: Draw dynamic nodes as small pulsing capsules linked to the friend node.
- [ ] Step 6: Draw soft edges from friend to topic/memory nodes.
- [ ] Step 7: Add segmented control: `今日 / 朋友 / 记忆`.
- [ ] Step 8: Tap friend node -> open relationship card sheet.

### Task 14: Build Relationship Card Sheet

**Files:**
- Create: `qq_prototype/lib/widgets/relationship_card_sheet.dart`
- Create: `qq_prototype/lib/widgets/temperature_meter.dart`

- [ ] Step 1: Show `你和小陈`.
- [ ] Step 2: Show relationship tags.
- [ ] Step 3: Show `关系温度：61℃` and `生日将近`.
- [ ] Step 4: Show recent memories.
- [ ] Step 5: Show recommended action.
- [ ] Step 6: Add buttons: `行动引导`、`关系解析`、`编辑记忆`.
- [ ] Step 7: `行动引导` opens `ActionGuideScreen`.
- [ ] Step 8: `关系解析` opens `RelationshipDetailScreen`.

---

## Milestone 6: Explainability And Control

### Task 15: Relationship Detail Page

**Files:**
- Create: `qq_prototype/lib/screens/relationship_detail_screen.dart`
- Modify: `qq_prototype/lib/widgets/temperature_meter.dart`

- [ ] Step 1: Top overview shows friend name, relationship type, temperature, status.
- [ ] Step 2: Add explanation paragraph based on primary relationship type.
- [ ] Step 3: Add five temperature factors.
- [ ] Step 4: Add recent change reasons.
- [ ] Step 5: Add recommendation reasons.
- [ ] Step 6: Add controls:
  - `参与温度`
  - `仅保存`
  - `删除`
- [ ] Step 7: Tapping `如何计算` opens `TemperatureRulesScreen`.

### Task 16: Temperature Rules Page

**Files:**
- Create: `qq_prototype/lib/screens/temperature_rules_screen.dart`

- [ ] Step 1: Explain five signal categories.
- [ ] Step 2: Explain different relationship type weights.
- [ ] Step 3: Include privacy copy:

```text
关系温度是你的私有关系状态参考，不是公开排名，也不是简单聊天次数。
```

---

## Milestone 7: Action Guide Flow

### Task 17: Build Action Guide Page

**Files:**
- Create: `qq_prototype/lib/screens/action_guide_screen.dart`
- Modify: `qq_prototype/lib/services/action_guide_engine.dart`

- [ ] Step 1: Show scenario title and recommended context.
- [ ] Step 2: Render options as chips/buttons.
- [ ] Step 3: Selecting an ordinary option immediately generates message.
- [ ] Step 4: Selecting high-boundary option shows one follow-up.
- [ ] Step 5: Generated message area includes micro-adjust buttons:
  - `更轻松`
  - `更走心`
  - `短一点`
  - `发送`
- [ ] Step 6: `发送` adds the generated text into the chat as my message and updates relationship status to `已关心`.

### Task 18: Complete Four Demo Scenarios

**Files:**
- Modify: `qq_prototype/lib/data/demo_data.dart`
- Modify: `qq_prototype/lib/services/action_guide_engine.dart`

- [ ] Step 1: 小陈 birthday care.
- [ ] Step 2: 阿杰 long-unseen reconnect.
- [ ] Step 3: 小雨 dynamic-triggered light care / crush boundary follow-up.
- [ ] Step 4: 小林 dynamic-triggered project sync.
- [ ] Step 5: Each scenario has:
  - relationship card
  - action options
  - generated copy
  - temperature/status feedback

---

## Milestone 8: Polish And Verification

### Task 19: Visual Polish

**Files:**
- Modify: `qq_prototype/lib/theme/app_theme.dart`
- Modify: all screen/widget files as needed.

- [ ] Step 1: Keep chat page light, QQ-like, and non-intrusive.
- [ ] Step 2: Keep dynamic feed light and native-feeling; reminders should look like QQ smart cards, not ads.
- [ ] Step 3: Keep star map more immersive but not one-note dark blue; add warm node accents.
- [ ] Step 4: Ensure button text does not overflow on small screens.
- [ ] Step 5: Ensure bottom sheets do not cover primary actions.
- [ ] Step 6: Remove any unrelated placeholder copy.

### Task 20: Test And Demo Script

**Files:**
- Create: `qq_prototype/test/widgets/zhiyou_flow_test.dart`
- Create: `docs/QQ织友Agent_Demo脚本.md`

- [ ] Step 1: Widget test starts app.
- [ ] Step 2: Open 小陈 chat.
- [ ] Step 3: Tap `织友`.
- [ ] Step 4: Tap `织入`.
- [ ] Step 5: Open `织友` tab.
- [ ] Step 6: Assert 小陈 relationship card appears.
- [ ] Step 7: Tap `行动引导`.
- [ ] Step 8: Select `带上比赛梗`.
- [ ] Step 9: Assert generated message appears.
- [ ] Step 10: Open `动态` tab.
- [ ] Step 11: Weave 小雨 dynamic and assert it appears in star map.
- [ ] Step 12: Run:

```powershell
flutter analyze
flutter test
flutter run -d windows
```

Expected:
- analyze has no errors.
- tests pass.
- Windows app runs and supports the complete demo flow.

---

## Suggested Execution Order

1. Milestone 1: stabilize and split files.
2. Milestone 2: finish domain logic with tests.
3. Milestone 3: connect chat-side detection and weaving.
4. Milestone 4: connect dynamic-side detection, reminders, and weaving.
5. Milestone 5: build star map and relationship card.
6. Milestone 6: add explainability and user control.
7. Milestone 7: add action guidance.
8. Milestone 8: polish, test, and write demo script.

---

## Risks And Controls

- **Risk: UI scope grows too large.** Control: star map uses deterministic Canvas layout, not force-directed physics.
- **Risk: dynamic feed becomes a second full product.** Control: MVP dynamic scope is only feed item, reminder card, weave action, and action guide entry.
- **Risk: AI capability overpromises.** Control: MVP explicitly uses local mock rules and deterministic copy.
- **Risk: social pressure tone feels harsh.** Control: all negative states use `久未照看`、`适合轻联系`、`先不打扰` 等温柔文案。
- **Risk: current single-file code becomes hard to edit.** Control: refactor first, then build feature layers.
- **Risk: no git repository exists in current folder.** Control: implementation should use frequent local verification; commit steps only apply after initializing or locating a repository.

---

## Definition Of Done

- `flutter analyze` passes.
- `flutter test` passes.
- 主线 Demo 可以从聊天页完整走到星图、关系卡、行动引导、发送反馈。
- 动态 Demo 可以从动态页提醒完整走到织入星图、关系卡和行动引导。
- 聊天和动态提醒都由 `ZhiyouAgentOrchestrator` 统一生成 `AgentSuggestion`，页面不直接拼 Agent 决策。
- 四个 Demo 好友都能在星图和关系卡中展示不同关系状态。
- 文案符合“主动感知，但不替用户社交；低压力、有分寸”的产品原则。
- `docs/QQ织友Agent_Demo脚本.md` 能指导一次 3-5 分钟产品演示。
