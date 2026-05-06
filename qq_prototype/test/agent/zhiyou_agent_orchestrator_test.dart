import 'package:flutter_test/flutter_test.dart';
import 'package:qq_prototype/agent/agent_suggestion.dart';
import 'package:qq_prototype/agent/zhiyou_agent_orchestrator.dart';
import 'package:qq_prototype/models/action_guide.dart';
import 'package:qq_prototype/models/detected_signal.dart';
import 'package:qq_prototype/models/message.dart';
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

  group('inspectChatForMemoryCapture', () {
    test('小陈聊天返回 2 条可逐条确认的记忆卡', () {
      final group = orchestrator.inspectChatForMemoryCapture('conv_c1');

      expect(group, isNotNull);
      expect(group!.items, hasLength(2));
      expect(group.items[0].frontTag, '重要日子');
      expect(group.items[0].title, '小陈生日将近');
      expect(group.items[0].description, '生日当天可提醒你轻松祝福。');
      expect(group.items[1].frontTag, '近期事项');
      expect(group.items[1].title, '小陈最近在赶 AIGC 比赛');
      expect(group.items[1].description, '这可以帮助织友给出更贴近近况的关心建议。');
    });

    test('张老师课程事项记忆卡使用课程提交语境', () {
      final group = orchestrator.inspectChatForMemoryCapture('conv_c5');

      expect(group, isNotNull);
      expect(group!.items, hasLength(1));
      expect(group.items.single.frontTag, '课程事项');
      expect(group.items.single.title, '数据结构实验报告周五截止');
      expect(group.items.single.description, '这可以帮你记住课程截止时间，后续提醒提交。');
      expect(group.items.single.sourceLabel, '来自与张老师的聊天');
      expect(group.items.single.reminderMode, '提前一天');
    });

    test('只有生日信号时生成 1 张记忆卡且不抛异常', () {
      final conv = state.getConversationById('conv_c1')!;
      conv.messages
        ..clear()
        ..add(
          Message(
            id: 'msg_only_birthday',
            text: '周六我生日，应该就在家休息。',
            isMe: false,
            senderName: '小陈',
          ),
        );

      final group = orchestrator.inspectChatForMemoryCapture('conv_c1');

      expect(group, isNotNull);
      expect(group!.items, hasLength(1));
      expect(group.items.single.frontTag, '重要日子');
      expect(group.items.single.title, '小陈生日将近');
      expect(group.items.single.timeHint, '周六');
      expect(group.items.single.description, '生日当天可提醒你轻松祝福。');
    });

    test('生日卡包含时间提示和好友关系关联', () {
      final group = orchestrator.inspectChatForMemoryCapture('conv_c1')!;
      final birthday = group.items.first;

      expect(birthday.timeHint, '下周三');
      expect(birthday.reminderMode, '当天提醒');
      expect(birthday.friendName, '小陈');
      expect(birthday.relatedFriendIds, contains('c1'));
      expect(birthday.sourceLabel, '来自与小陈的聊天');
    });

    test('每张记忆卡 sourceId 指向承载证据的原文消息', () {
      final conv = state.getConversationById('conv_c1')!;
      final evidenceMessage = conv.messages.firstWhere(
        (message) =>
            message.text.contains('生日') && message.text.contains('AIGC'),
      );

      final group = orchestrator.inspectChatForMemoryCapture('conv_c1')!;

      expect(group.sourceId, evidenceMessage.id);
      expect(group.items[0].sourceId, evidenceMessage.id);
      expect(group.items[1].sourceId, evidenceMessage.id);
      expect(group.items[0].sourceId, isNot(conv.messages.last.id));
      expect(group.items[1].sourceId, isNot(conv.messages.last.id));
    });

    test('确认当前卡只写入当前记忆', () {
      final group = orchestrator.inspectChatForMemoryCapture('conv_c1')!;
      final initialMemoryCount = state.memoriesForFriend('c1').length;

      orchestrator.confirmMemoryCaptureItem(group, group.items.first.id);

      final memories = state.memoriesForFriend('c1');
      expect(memories, hasLength(initialMemoryCount + 1));
      expect(memories.last.title, '小陈生日将近');
    });

    test('确认第二张卡保存近期事项，且不混入生日标题', () {
      final group = orchestrator.inspectChatForMemoryCapture('conv_c1')!;
      final event = group.items[1];
      final initialMemoryCount = state.memoriesForFriend('c1').length;

      orchestrator.confirmMemoryCaptureItem(group, event.id);

      final memories = state.memoriesForFriend('c1');
      expect(memories, hasLength(initialMemoryCount + 1));
      expect(memories.last.title, '小陈最近在赶 AIGC 比赛');
      expect(memories.last.title, isNot(contains('生日')));
    });
  });

  group('inspectDynamic', () {
    test('小雨低能量动态 suggestion 不为空', () {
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

    test('小沐 AIGC 动态返回 4 条可确认记忆', () {
      final group = orchestrator.inspectDynamicForMemoryCapture('f0');

      expect(group, isNotNull);
      expect(group!.friendId, 'c11');
      expect(group.items.map((item) => item.title), [
        '报名了 AIGC 比赛',
        '这个月要赶作品',
        '比赛结束后想去上海',
        '喜欢抹茶拿铁',
      ]);
      expect(group.items.map((item) => item.frontTag), [
        '事件',
        '近况',
        '计划',
        '喜好',
      ]);
    });
  });

  group('inspectChatForAction', () {
    test('Action plan 由当前聊天信号组装上下文', () {
      final action = orchestrator.inspectChatForAction('conv_c1');

      expect(action, isNotNull);
      expect(action!.plan.context, contains('小陈'));
      expect(action.plan.context, contains('共同话题'));
      expect(action.plan.options.map((option) => option.label), [
        '轻松一点',
        '走心一点',
        '带上比赛梗',
        '发个表情包',
      ]);
    });

    test('张老师课程事项 Action plan 使用正式确认提交语境', () {
      final action = orchestrator.inspectChatForAction('conv_c5');

      expect(action, isNotNull);
      expect(action!.plan.question, '想怎么回复张老师？');
      expect(action.plan.context, contains('实验报告'));
      expect(action.plan.options.map((option) => option.label), [
        '确认收到',
        '说明提交计划',
        '礼貌追问要求',
        '暂时不回',
      ]);
    });
  });

  group('weaveSuggestion', () {
    test('织入后 memories 增加', () {
      final suggestion = orchestrator.inspectChat('conv_c1');
      expect(suggestion, isNotNull);
      final initialMemoryCount = state.memories.length;

      orchestrator.weaveSuggestion(suggestion!.id);
      expect(state.memories.length, greaterThan(initialMemoryCount));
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
