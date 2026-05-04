import 'package:flutter_test/flutter_test.dart';
import 'package:qq_prototype/agent/agent_suggestion.dart';
import 'package:qq_prototype/agent/zhiyou_agent_orchestrator.dart';
import 'package:qq_prototype/models/action_guide.dart';
import 'package:qq_prototype/models/detected_signal.dart';
import 'package:qq_prototype/models/qzone_dynamic.dart';
import 'package:qq_prototype/state/app_state.dart';

void main() {
  late AppState state;
  late ZhiyouAgentOrchestrator orchestrator;

  setUp(() {
    state = AppState();
    orchestrator = ZhiyouAgentOrchestrator(state: state);
  });

  group('inspectChat', () {
    test('小陈聊天 suggestion 不为空', () {
      final suggestion = orchestrator.inspectChat('conv_c1');
      expect(suggestion, isNotNull);
    });

    test('小陈 suggestion 包含生日信号', () {
      final suggestion = orchestrator.inspectChat('conv_c1');
      expect(suggestion, isNotNull);
      final hasBirthday = suggestion!.signals.any(
        (s) => s.type == SignalType.birthday,
      );
      expect(hasBirthday, true);
    });

    test('小陈 suggestion 场景是 birthdayCare', () {
      final suggestion = orchestrator.inspectChat('conv_c1');
      expect(suggestion?.scenario, ActionScenario.birthdayCare);
    });

    test('小陈 suggestion 包含候选记忆', () {
      final suggestion = orchestrator.inspectChat('conv_c1');
      expect(suggestion!.candidateMemories, isNotEmpty);
    });

    test('inspectChat 会把 suggestion 写入 AppState', () {
      final suggestion = orchestrator.inspectChat('conv_c1');

      expect(suggestion, isNotNull);
      expect(state.suggestionsById[suggestion!.id], same(suggestion));
    });

    test('inspectChat 返回聊天轻浮条所需的智能旁白元数据', () {
      final conv = state.getConversationById('conv_c1')!;
      final triggerMessage = conv.messages.lastWhere((m) => !m.isMe);

      final suggestion = orchestrator.inspectChat('conv_c1');

      expect(suggestion, isNotNull);
      expect(suggestion!.triggerId, triggerMessage.id);
      expect(suggestion.surface, SuggestionSurface.chatInlineBar);
      expect(suggestion.narration, contains('小陈提到生日和比赛'));
      expect(suggestion.quickActions, ['记一下', '帮我回', '稍后', '忽略']);
    });

    test('无信号的聊天返回 null', () {
      final suggestion = orchestrator.inspectChat('conv_c6');
      expect(suggestion, isNull);
    });
  });

  group('inspectDynamic', () {
    test('小雨低能量动态 suggestion 不为空（手动注入动态）', () {
      final dynamic = QzoneDynamic(
        id: 'test_f1',
        friendId: 'c2',
        friendName: '小雨',
        avatar: 'Y',
        content: '今天真的累到不想说话。',
        publishedAt: DateTime.now(),
        detectedMemoryIds: const [],
        isWoven: false,
      );
      state.addDynamic(dynamic);

      final suggestion = orchestrator.inspectDynamic('test_f1');
      expect(suggestion, isNotNull);
      expect(suggestion?.scenario, ActionScenario.lightCare);
    });

    test('小林项目动态返回 projectSync 场景', () {
      final dynamic = QzoneDynamic(
        id: 'test_f2',
        friendId: 'c3',
        friendName: '小林',
        avatar: 'L',
        content: '答辩 PPT 初稿周五前得同步一下。',
        publishedAt: DateTime.now(),
        detectedMemoryIds: const [],
        isWoven: false,
      );
      state.addDynamic(dynamic);

      final suggestion = orchestrator.inspectDynamic('test_f2');
      expect(suggestion, isNotNull);
      expect(suggestion?.scenario, ActionScenario.projectSync);
    });

    test('inspectDynamic 可以读取内置 demo 动态', () {
      final suggestion = orchestrator.inspectDynamic('f1');

      expect(suggestion, isNotNull);
      expect(suggestion?.scenario, ActionScenario.lightCare);
      expect(state.suggestionsById[suggestion!.id], same(suggestion));
    });

    test('inspectDynamic 返回动态提醒卡所需的智能旁白元数据', () {
      final suggestion = orchestrator.inspectDynamic('f1');

      expect(suggestion, isNotNull);
      expect(suggestion!.triggerId, 'f1');
      expect(suggestion.surface, SuggestionSurface.dynamicCard);
      expect(suggestion.narration, contains('小雨刚发了低能量动态'));
      expect(suggestion.quickActions, ['记一下', '帮我回', '稍后', '忽略']);
    });

    test('无信号的动态返回 null', () {
      final dynamic = QzoneDynamic(
        id: 'test_f3',
        friendId: 'c99',
        friendName: '路人',
        avatar: 'R',
        content: '天气不错。',
        publishedAt: DateTime.now(),
        detectedMemoryIds: const [],
        isWoven: false,
      );
      state.addDynamic(dynamic);

      final suggestion = orchestrator.inspectDynamic('test_f3');
      expect(suggestion, isNull);
    });
  });

  group('weaveSuggestion', () {
    test('织入后 memories 增加', () {
      final suggestion = orchestrator.inspectChat('conv_c1');
      expect(suggestion, isNotNull);
      expect(state.memories, isEmpty);

      orchestrator.weaveSuggestion(suggestion!.id);
      expect(state.memories, isNotEmpty);
    });

    test('weaveSuggestion 可以从 AppState 恢复 suggestion', () {
      final suggestion = orchestrator.inspectChat('conv_c1');
      final recreatedOrchestrator = ZhiyouAgentOrchestrator(state: state);

      recreatedOrchestrator.weaveSuggestion(suggestion!.id);

      expect(state.memories, isNotEmpty);
    });

    test('weaveSuggestion 会标记内置动态为已织入', () {
      final suggestion = orchestrator.inspectDynamic('f1');

      orchestrator.weaveSuggestion(suggestion!.id);

      final dynamic = state.getDynamicById('f1');
      expect(dynamic?.isWoven, true);
      expect(dynamic?.detectedMemoryIds, isNotEmpty);
    });
  });
}
