import '../models/action_guide.dart';

class ActionGuideEngine {
  ActionGuidePlan buildPlan({
    String? friendId,
    ActionScenario? scenario,
    ActionGuideContext? context,
  }) {
    final resolvedContext =
        context ??
        ActionGuideContext(
          friendId: friendId ?? '_',
          friendName: _fallbackFriendName(friendId ?? '_'),
          scenario: scenario!,
        );
    return switch (resolvedContext.scenario) {
      ActionScenario.birthdayCare => _birthdayPlan(resolvedContext),
      ActionScenario.reconnect => _reconnectPlan(resolvedContext),
      ActionScenario.lightCare => _lightCarePlan(resolvedContext),
      ActionScenario.projectSync => _projectSyncPlan(resolvedContext),
      ActionScenario.conflictSoften => _conflictPlan(resolvedContext),
    };
  }

  ActionSelectionResult selectOption({
    required ActionScenario scenario,
    required String optionId,
  }) {
    final option = _optionFor(scenario, optionId);
    if (option.requiresBoundaryQuestion) {
      return ActionSelectionResult(
        option: option,
        requiresBoundaryQuestion: true,
        boundaryQuestion: getBoundaryQuestion(scenario, optionId),
        boundaryOptions: getBoundaryOptions(scenario, optionId),
      );
    }

    return ActionSelectionResult(
      option: option,
      requiresBoundaryQuestion: false,
      generatedMessage: generate(scenario: scenario, optionId: optionId),
    );
  }

  GeneratedMessage generate({
    required ActionScenario scenario,
    required String optionId,
    String? boundaryOptionId,
  }) {
    final key = '${scenario.name}_$optionId';
    var text = _templates[key] ?? '我先想想怎么说会更合适。';
    final tweaks = <String>[];

    if (boundaryOptionId != null) {
      text = _applyBoundary(
        text: text,
        scenario: scenario,
        boundaryOptionId: boundaryOptionId,
      );
      tweaks.add(_boundaryLabel(scenario, boundaryOptionId));
    }

    return GeneratedMessage(optionId: optionId, text: text, tweaks: tweaks);
  }

  GeneratedMessage adjustDraft(
    GeneratedMessage draft,
    DraftAdjustment adjustment,
  ) {
    final label = switch (adjustment) {
      DraftAdjustment.natural => '更自然',
      DraftAdjustment.restrained => '更克制',
      DraftAdjustment.closer => '稍微靠近',
      DraftAdjustment.shorter => '更短',
    };
    final text = switch (adjustment) {
      DraftAdjustment.natural => '${draft.text} 哈哈，别太勉强自己。',
      DraftAdjustment.restrained => '${draft.text} 不用急着回，看到就好。',
      DraftAdjustment.closer => '${draft.text} 我在这边，想聊的时候可以找我。',
      DraftAdjustment.shorter => _makeShorter(draft.text),
    };

    return GeneratedMessage(
      optionId: draft.optionId,
      text: text,
      tweaks: [...draft.tweaks, label],
      adjustments: draft.adjustments,
    );
  }

  String _makeShorter(String text) {
    if (text.contains('！')) {
      return '${text.split('！').first}！';
    }
    if (text.contains('。')) {
      return '${text.split('。').first}。';
    }
    if (text.length > 10) {
      return '${text.substring(0, 10)}...';
    }
    return text;
  }

  ActionGuidePlan _birthdayPlan(ActionGuideContext context) => ActionGuidePlan(
    id: 'plan_birthday_${context.friendId}',
    friendId: context.friendId,
    scenario: ActionScenario.birthdayCare,
    title: '生日关心',
    question: '想怎么祝福${context.friendName}？',
    context: _contextText(
      context,
      fallback: '${context.friendName}提到了生日，适合发一条轻松祝福。',
    ),
    options: [
      ActionOption(id: 'casual', label: '轻松一点'),
      ActionOption(id: 'heartfelt', label: '走心一点'),
      ActionOption(id: 'with_meme', label: '带上比赛梗'),
      ActionOption(id: 'emoji', label: '发个表情包'),
    ],
  );

  ActionGuidePlan _reconnectPlan(ActionGuideContext context) => ActionGuidePlan(
    id: 'plan_reconnect_${context.friendId}',
    friendId: context.friendId,
    scenario: ActionScenario.reconnect,
    title: '久未联系破冰',
    question: '想怎么重新开口？',
    context: _contextText(
      context,
      fallback: '${context.friendName}已经一段时间没联系了，可以轻轻开个头。',
    ),
    options: [
      ActionOption(id: 'follow_topic', label: '顺着上次话题'),
      ActionOption(id: 'emoji', label: '发个轻松表情'),
      ActionOption(id: 'ask_status', label: '问问近况'),
      ActionOption(id: 'share', label: '分享一个内容'),
    ],
  );

  ActionGuidePlan _lightCarePlan(ActionGuideContext context) => ActionGuidePlan(
    id: 'plan_lightcare_${context.friendId}',
    friendId: context.friendId,
    scenario: ActionScenario.lightCare,
    title: '轻关心',
    question: '想怎么关心一下？',
    context: _contextText(
      context,
      fallback: '${context.friendName}看起来有点累，适合轻轻关心。',
    ),
    options: [
      ActionOption(id: 'gentle', label: '轻轻关心'),
      ActionOption(id: 'follow_emotion', label: '顺着情绪回应'),
      ActionOption(id: 'emoji', label: '发个表情'),
      ActionOption(
        id: 'invite',
        label: '约个轻松活动',
        depth: ActionOptionDepth.boundary,
      ),
    ],
  );

  ActionGuidePlan _projectSyncPlan(ActionGuideContext context) =>
      ActionGuidePlan(
        id: 'plan_projectsync_${context.friendId}',
        friendId: context.friendId,
        scenario: ActionScenario.projectSync,
        title: '项目同步',
        question: '想怎么整理进展？',
        context: _contextText(
          context,
          fallback: '${context.friendName}提到项目事项，可以低压力推进一下。',
        ),
        options: [
          ActionOption(id: 'casual_ask', label: '轻松问进度'),
          ActionOption(id: 'formal_sync', label: '正式同步安排'),
          ActionOption(id: 'gentle_push', label: '温和催一下'),
          ActionOption(id: 'todo', label: '整理成待办'),
          ActionOption(id: 'schedule', label: '约个时间对齐'),
        ],
      );

  ActionGuidePlan _conflictPlan(ActionGuideContext context) => ActionGuidePlan(
    id: 'plan_conflict_${context.friendId}',
    friendId: context.friendId,
    scenario: ActionScenario.conflictSoften,
    title: '缓和误会',
    question: '想怎么缓和一下？',
    context: _contextText(context, fallback: '你们刚刚的聊天有一点误会，适合先缓和语气。'),
    options: [
      ActionOption(
        id: 'explain',
        label: '解释一下',
        depth: ActionOptionDepth.boundary,
      ),
      ActionOption(
        id: 'apologize',
        label: '先道歉',
        depth: ActionOptionDepth.boundary,
      ),
      ActionOption(id: 'soften', label: '缓和气氛'),
    ],
  );

  ActionOption _optionFor(ActionScenario scenario, String optionId) {
    final plan = buildPlan(friendId: '_', scenario: scenario);
    return plan.options.firstWhere((option) => option.id == optionId);
  }

  String _contextText(ActionGuideContext context, {required String fallback}) {
    final signals = context.signals.where((signal) => signal.trim().isNotEmpty);
    if (signals.isEmpty) return fallback;
    final tone = context.relationshipTone.isEmpty
        ? ''
        : '关系理解：${context.relationshipTone}。';
    return '${signals.join('；')}。$tone';
  }

  String _fallbackFriendName(String friendId) => switch (friendId) {
    'c1' => '小陈',
    'c2' => '小雨',
    'c3' => '小林',
    'c4' => '阿杰',
    _ => '对方',
  };

  static const _templates = {
    'birthdayCare_casual': '生日快乐！今天先别想太多，好好休息一下。',
    'birthdayCare_heartfelt': '生日快乐！希望新的一岁顺顺利利，比赛加油，也记得照顾自己。',
    'birthdayCare_with_meme': '生日快乐！今天先别管比赛和 ddl，给自己放个小假，找机会吃顿好的！',
    'birthdayCare_emoji': '[生日快乐表情包]',
    'birthdayCare_skip': '',
    'reconnect_follow_topic': '你上次说的那个游戏更新我看到了，感觉这次改动还挺有意思的哈哈。',
    'reconnect_emoji': '[好久不见表情包]',
    'reconnect_ask_status': '好久没聊了，最近怎么样？',
    'reconnect_share': '看到个挺有意思的内容，想起你了，发你看看。',
    'lightCare_gentle': '看到你说今天很累，辛苦啦。早点休息，别硬撑。',
    'lightCare_follow_emotion': '累了就先歇一歇，别太勉强自己。',
    'lightCare_emoji': '[抱抱表情]',
    'lightCare_invite': '要不要周末出来走走？换换心情。',
    'projectSync_casual_ask': '进度怎么样了？需要帮忙不？',
    'projectSync_formal_sync': '我看你说 PPT 初稿周五前同步，要不我们今晚先对一下结构，我把需要补的部分列出来。',
    'projectSync_gentle_push': 'PPT 那边还顺利不？需要我先帮忙搭个框架不？',
    'projectSync_todo': '我先把待办列一下，你看看还需要补什么。',
    'projectSync_schedule': '周三晚上有空不？约个时间一起对一下。',
    'conflictSoften_explain': '我刚刚那句话可能表达得不太清楚，不是想让你不舒服。',
    'conflictSoften_apologize': '刚刚那句话让你不舒服的话，我先跟你说声抱歉。',
    'conflictSoften_soften': '我们先别急着争这个，我想把话说得更清楚一点。',
  };

  String getBoundaryQuestion(ActionScenario scenario, String optionId) {
    if (scenario == ActionScenario.conflictSoften) {
      return '你想把责任说到什么程度？';
    }
    return '这次邀约想留多少余地？';
  }

  List<ActionOption> getBoundaryOptions(
    ActionScenario scenario,
    String optionId,
  ) {
    if (scenario == ActionScenario.conflictSoften) {
      return [
        ActionOption(id: 'simple', label: '简单承认'),
        ActionOption(id: 'serious', label: '认真说明'),
        ActionOption(id: 'care', label: '先表达在意'),
      ];
    }

    return [
      ActionOption(id: 'direct', label: '直接一点'),
      ActionOption(id: 'soft', label: '留点余地'),
      ActionOption(id: 'probe', label: '先试探一下'),
    ];
  }

  String _applyBoundary({
    required String text,
    required ActionScenario scenario,
    required String boundaryOptionId,
  }) {
    if (scenario == ActionScenario.conflictSoften) {
      return switch (boundaryOptionId) {
        'simple' => text,
        'serious' => '$text 我会认真想一下刚才哪里没说好。',
        'care' => '$text 我还是挺在意你的感受的。',
        _ => text,
      };
    }

    return switch (boundaryOptionId) {
      'direct' => text,
      'soft' => '方便的话，$text',
      'probe' => '最近会不会想出去透透气？',
      _ => text,
    };
  }

  String _boundaryLabel(ActionScenario scenario, String boundaryOptionId) {
    final options = getBoundaryOptions(scenario, '');
    return options
        .firstWhere(
          (option) => option.id == boundaryOptionId,
          orElse: () =>
              ActionOption(id: boundaryOptionId, label: boundaryOptionId),
        )
        .label;
  }
}
