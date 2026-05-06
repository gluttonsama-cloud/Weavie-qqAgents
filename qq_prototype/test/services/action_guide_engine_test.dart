import 'package:flutter_test/flutter_test.dart';
import 'package:qq_prototype/models/action_guide.dart';
import 'package:qq_prototype/services/action_guide_engine.dart';

void main() {
  late ActionGuideEngine engine;

  setUp(() {
    engine = ActionGuideEngine();
  });

  group('自适应引导深度', () {
    test('生日场景给一组选项，带上比赛梗直接生成且不追加追问', () {
      final plan = engine.buildPlan(
        context: const ActionGuideContext(
          friendId: 'c9',
          friendName: '小周',
          scenario: ActionScenario.birthdayCare,
          signals: ['小周生日：周六', '共同话题：摄影比赛'],
          relationshipTone: '朋友',
        ),
      );

      expect(plan.options.length, 4);
      expect(plan.context, contains('小周'));
      expect(plan.context, contains('摄影比赛'));
      expect(plan.options.map((o) => o.label), contains('带上比赛梗'));

      final option = plan.options.firstWhere((o) => o.id == 'with_meme');
      expect(option.depth, ActionOptionDepth.direct);
      expect(option.requiresBoundaryQuestion, false);

      final result = engine.selectOption(
        scenario: ActionScenario.birthdayCare,
        optionId: 'with_meme',
      );

      expect(result.requiresBoundaryQuestion, false);
      expect(result.generatedMessage?.text, contains('比赛和 ddl'));
      expect(
        result.generatedMessage?.adjustments,
        containsAll(['更自然', '更克制', '稍微靠近', '发送']),
      );
    });

    test('小雨轻轻关心直接生成，不追加追问', () {
      final plan = engine.buildPlan(
        context: const ActionGuideContext(
          friendId: 'c2',
          friendName: '小雨',
          scenario: ActionScenario.lightCare,
          signals: ['小雨刚发了低能量动态'],
          relationshipTone: '朋友 / 有好感',
        ),
      );

      final gentle = plan.options.firstWhere((o) => o.id == 'gentle');
      expect(gentle.depth, ActionOptionDepth.direct);
      expect(gentle.requiresBoundaryQuestion, false);

      final result = engine.selectOption(
        scenario: ActionScenario.lightCare,
        optionId: 'gentle',
      );

      expect(result.requiresBoundaryQuestion, false);
      expect(result.generatedMessage?.text, contains('早点休息'));
    });

    test('小雨约个轻松活动追加一次边界追问', () {
      final plan = engine.buildPlan(
        context: const ActionGuideContext(
          friendId: 'c2',
          friendName: '小雨',
          scenario: ActionScenario.lightCare,
          signals: ['小雨刚发了低能量动态'],
          relationshipTone: '朋友 / 有好感',
        ),
      );

      final invite = plan.options.firstWhere((o) => o.id == 'invite');
      expect(invite.depth, ActionOptionDepth.boundary);
      expect(invite.requiresBoundaryQuestion, true);

      final result = engine.selectOption(
        scenario: ActionScenario.lightCare,
        optionId: 'invite',
      );

      expect(result.requiresBoundaryQuestion, true);
      expect(result.boundaryQuestion, '这次邀约想留多少余地？');
      expect(
        result.boundaryOptions.map((o) => o.label),
        containsAll(['直接一点', '留点余地', '先试探一下']),
      );
      expect(result.generatedMessage, isNull);
    });

    test('冲突场景选择先道歉会追问责任表达程度', () {
      final plan = engine.buildPlan(
        context: const ActionGuideContext(
          friendId: 'c2',
          friendName: '小雨',
          scenario: ActionScenario.conflictSoften,
          signals: ['刚刚的聊天有一点误会'],
          relationshipTone: '朋友 / 有好感',
        ),
      );

      final apologize = plan.options.firstWhere((o) => o.id == 'apologize');
      expect(apologize.requiresBoundaryQuestion, true);

      final result = engine.selectOption(
        scenario: ActionScenario.conflictSoften,
        optionId: 'apologize',
      );

      expect(result.requiresBoundaryQuestion, true);
      expect(result.boundaryQuestion, '你想把责任说到什么程度？');
      expect(
        result.boundaryOptions.map((o) => o.label),
        containsAll(['简单承认', '认真说明', '先表达在意']),
      );
    });
  });

  group('草稿微调', () {
    test('演示路径里的文本草稿都有三种场景化微调，不走通用回退', () {
      final cases = [
        (ActionScenario.birthdayCare, 'casual'),
        (ActionScenario.birthdayCare, 'heartfelt'),
        (ActionScenario.birthdayCare, 'with_meme'),
        (ActionScenario.lightCare, 'gentle'),
        (ActionScenario.lightCare, 'follow_emotion'),
        (ActionScenario.lightCare, 'invite'),
        (ActionScenario.projectSync, 'casual_ask'),
        (ActionScenario.projectSync, 'formal_sync'),
        (ActionScenario.projectSync, 'gentle_push'),
        (ActionScenario.projectSync, 'todo'),
        (ActionScenario.projectSync, 'schedule'),
        (ActionScenario.projectSync, 'teacher_confirm'),
        (ActionScenario.projectSync, 'teacher_plan'),
        (ActionScenario.projectSync, 'teacher_question'),
        (ActionScenario.reconnect, 'follow_topic'),
        (ActionScenario.reconnect, 'ask_status'),
        (ActionScenario.reconnect, 'share'),
      ];

      for (final entry in cases) {
        final draft = engine.generate(scenario: entry.$1, optionId: entry.$2);

        for (final adjustment in [
          DraftAdjustment.natural,
          DraftAdjustment.restrained,
          DraftAdjustment.closer,
        ]) {
          final adjusted = engine.adjustDraft(draft, adjustment);

          expect(
            adjusted.text.trim(),
            isNotEmpty,
            reason: '${entry.$1.name}_${entry.$2}_${adjustment.name}',
          );
          expect(
            adjusted.text,
            isNot(draft.text),
            reason: '${entry.$1.name}_${entry.$2}_${adjustment.name}',
          );
          expect(
            adjusted.text,
            isNot(contains(draft.text)),
            reason: '${entry.$1.name}_${entry.$2}_${adjustment.name}',
          );
          expect(
            adjusted.text,
            isNot(startsWith('[')),
            reason: '${entry.$1.name}_${entry.$2}_${adjustment.name}',
          );
        }
      }
    });

    test('表情包草稿不提供文字微调入口', () {
      final birthdayEmoji = engine.generate(
        scenario: ActionScenario.birthdayCare,
        optionId: 'emoji',
      );
      final reconnectEmoji = engine.generate(
        scenario: ActionScenario.reconnect,
        optionId: 'emoji',
      );
      final lightCareEmoji = engine.generate(
        scenario: ActionScenario.lightCare,
        optionId: 'emoji',
      );

      expect(birthdayEmoji.adjustments, ['发送']);
      expect(reconnectEmoji.adjustments, ['发送']);
      expect(lightCareEmoji.adjustments, ['发送']);
    });

    test('连续点击不同微调时替换草稿，不拼接上一版', () {
      final draft = engine.generate(
        scenario: ActionScenario.birthdayCare,
        optionId: 'casual',
      );
      final natural = engine.adjustDraft(draft, DraftAdjustment.natural);
      final restrained = engine.adjustDraft(natural, DraftAdjustment.restrained);
      final closer = engine.adjustDraft(restrained, DraftAdjustment.closer);

      expect(restrained.text, isNot(contains(natural.text)));
      expect(closer.text, isNot(contains(restrained.text)));
      expect(closer.text, isNot(contains(natural.text)));
    });

    test('adjustDraft 用新文本替换原草稿，而不是在后面追加', () {
      final draft = engine.generate(
        scenario: ActionScenario.birthdayCare,
        optionId: 'with_meme',
      );

      final adjusted = engine.adjustDraft(draft, DraftAdjustment.natural);

      expect(adjusted.text, isNot(draft.text));
      expect(adjusted.text, isNot(contains(draft.text)));
      expect(adjusted.tweaks, contains('更自然'));
    });

    test('adjustDraft 按场景生成更克制文本，不串到其他关系语境', () {
      final draft = engine.generate(
        scenario: ActionScenario.projectSync,
        optionId: 'teacher_question',
      );

      final adjusted = engine.adjustDraft(draft, DraftAdjustment.restrained);

      expect(adjusted.text, '收到老师。想确认一下，实验报告中的复杂度分析是否需要单独成节？');
      expect(adjusted.text, isNot(contains(draft.text)));
      expect(adjusted.text, isNot(contains('不用急着回')));
      expect(adjusted.tweaks, contains('更克制'));
      expect(adjusted.adjustments, contains('发送'));
    });

    test('adjustDraft 可以把轻关心草稿调整得稍微靠近', () {
      final draft = engine.generate(
        scenario: ActionScenario.lightCare,
        optionId: 'gentle',
      );

      final adjusted = engine.adjustDraft(draft, DraftAdjustment.closer);

      expect(adjusted.text, contains('想聊的时候'));
      expect(adjusted.tweaks, contains('稍微靠近'));
    });

    test('带边界选项生成邀约时只应用一次边界选择', () {
      final msg = engine.generate(
        scenario: ActionScenario.lightCare,
        optionId: 'invite',
        boundaryOptionId: 'soft',
      );

      expect(msg.text, contains('方便的话'));
      expect(msg.tweaks, ['留点余地']);
    });
  });
}
