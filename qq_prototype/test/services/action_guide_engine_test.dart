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
        friendId: 'c1',
        scenario: ActionScenario.birthdayCare,
      );

      expect(plan.options.length, 5);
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
      expect(result.generatedMessage?.adjustments, containsAll(['更自然', '更克制', '稍微靠近', '发送']));
    });

    test('小雨轻轻关心直接生成，不追加追问', () {
      final plan = engine.buildPlan(
        friendId: 'c2',
        scenario: ActionScenario.lightCare,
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
        friendId: 'c2',
        scenario: ActionScenario.lightCare,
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
      expect(result.boundaryOptions.map((o) => o.label), containsAll(['直接一点', '留点余地', '先试探一下']));
      expect(result.generatedMessage, isNull);
    });

    test('冲突场景选择先道歉会追问责任表达程度', () {
      final plan = engine.buildPlan(
        friendId: 'c2',
        scenario: ActionScenario.conflictSoften,
      );

      final apologize = plan.options.firstWhere((o) => o.id == 'apologize');
      expect(apologize.requiresBoundaryQuestion, true);

      final result = engine.selectOption(
        scenario: ActionScenario.conflictSoften,
        optionId: 'apologize',
      );

      expect(result.requiresBoundaryQuestion, true);
      expect(result.boundaryQuestion, '你想把责任说到什么程度？');
      expect(result.boundaryOptions.map((o) => o.label), containsAll(['简单承认', '认真说明', '先表达在意']));
    });
  });

  group('草稿微调', () {
    test('adjustDraft 可以把已生成草稿调整得更克制', () {
      final draft = engine.generate(
        scenario: ActionScenario.lightCare,
        optionId: 'gentle',
      );

      final adjusted = engine.adjustDraft(
        draft,
        DraftAdjustment.restrained,
      );

      expect(adjusted.text, contains('不用急着回'));
      expect(adjusted.tweaks, contains('更克制'));
      expect(adjusted.adjustments, contains('发送'));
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
