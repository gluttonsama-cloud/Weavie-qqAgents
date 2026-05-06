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
    if (resolvedContext.scenario == ActionScenario.projectSync &&
        _isTeacherCourseContext(resolvedContext)) {
      return _courseDeadlinePlan(resolvedContext);
    }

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

    return GeneratedMessage(
      scenario: scenario,
      optionId: optionId,
      text: text,
      tweaks: tweaks,
      adjustments: _adjustmentsForText(text),
    );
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
    final text = adjustment == DraftAdjustment.shorter
        ? _makeShorter(draft.text)
        : _adjustedTemplate(draft, adjustment);

    return GeneratedMessage(
      scenario: draft.scenario,
      optionId: draft.optionId,
      text: text,
      tweaks: [...draft.tweaks, label],
      adjustments: _adjustmentsForText(text),
    );
  }

  String _adjustedTemplate(GeneratedMessage draft, DraftAdjustment adjustment) {
    final key = '${draft.scenario.name}_${draft.optionId}_${adjustment.name}';
    final adjusted = _adjustmentTemplates[key];
    if (adjusted != null) return adjusted;

    return switch (adjustment) {
      DraftAdjustment.natural => _makeNatural(draft.text),
      DraftAdjustment.restrained => _makeRestrained(draft.text),
      DraftAdjustment.closer => _makeCloser(draft.text),
      DraftAdjustment.shorter => _makeShorter(draft.text),
    };
  }

  String _makeNatural(String text) {
    return text.replaceAll('我会', '我这边会').replaceAll('需要帮忙不', '要不要我搭把手');
  }

  String _makeRestrained(String text) {
    return text
        .replaceAll('！', '。')
        .replaceAll('哈哈', '')
        .replaceAll('要不要', '如果方便的话，可以');
  }

  String _makeCloser(String text) {
    return text.replaceAll('辛苦啦。', '辛苦啦，我有点惦记你。');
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

  List<String> _adjustmentsForText(String text) {
    if (text.trim().startsWith('[')) return const ['发送'];
    if (text.trim().isEmpty) return const [];
    return const ['更自然', '更克制', '稍微靠近', '发送'];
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

  ActionGuidePlan _courseDeadlinePlan(ActionGuideContext context) =>
      ActionGuidePlan(
        id: 'plan_course_deadline_${context.friendId}',
        friendId: context.friendId,
        scenario: ActionScenario.projectSync,
        title: '课程提醒',
        question: '想怎么回复${context.friendName}？',
        context: _contextText(
          context,
          fallback: '${context.friendName}提醒了课程截止时间，适合正式确认一下。',
        ),
        options: [
          ActionOption(id: 'teacher_confirm', label: '确认收到'),
          ActionOption(id: 'teacher_plan', label: '说明提交计划'),
          ActionOption(id: 'teacher_question', label: '礼貌追问要求'),
          ActionOption(id: 'teacher_skip', label: '暂时不回'),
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
    return plan.options.firstWhere(
      (option) => option.id == optionId,
      orElse: () => _detachedOption(optionId),
    );
  }

  ActionOption _detachedOption(String optionId) => switch (optionId) {
    'teacher_confirm' => ActionOption(id: optionId, label: '确认收到'),
    'teacher_plan' => ActionOption(id: optionId, label: '说明提交计划'),
    'teacher_question' => ActionOption(id: optionId, label: '礼貌追问要求'),
    'teacher_skip' => ActionOption(id: optionId, label: '暂时不回'),
    _ => ActionOption(id: optionId, label: optionId),
  };

  String _contextText(ActionGuideContext context, {required String fallback}) {
    final signals = context.signals.where((signal) => signal.trim().isNotEmpty);
    if (signals.isEmpty) return fallback;
    final tone = context.relationshipTone.isEmpty
        ? ''
        : '关系理解：${context.relationshipTone}。';
    return '${signals.join('；')}。$tone';
  }

  bool _isTeacherCourseContext(ActionGuideContext context) {
    final source =
        '${context.friendName} ${context.relationshipTone} ${context.signals.join(' ')}';
    return source.contains('张老师') ||
        source.contains('老师') && source.contains('实验报告');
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
    'projectSync_teacher_confirm': '收到老师，我会在周五 23:59 前提交实验报告。',
    'projectSync_teacher_plan': '收到老师，我今晚先补复杂度分析，明天再检查一遍后提交。',
    'projectSync_teacher_question': '收到老师，想确认一下实验报告里复杂度分析是否需要单独写在最后一节？',
    'projectSync_teacher_skip': '',
    'conflictSoften_explain': '我刚刚那句话可能表达得不太清楚，不是想让你不舒服。',
    'conflictSoften_apologize': '刚刚那句话让你不舒服的话，我先跟你说声抱歉。',
    'conflictSoften_soften': '我们先别急着争这个，我想把话说得更清楚一点。',
  };

  static const _adjustmentTemplates = {
    'birthdayCare_casual_natural': '生日快乐！今天先别被事情压着，稍微放松一下，吃点好的。',
    'birthdayCare_casual_restrained': '生日快乐。今天先好好休息一下，别太累。',
    'birthdayCare_casual_closer': '生日快乐！今天就先照顾好自己，等你有空一起吃顿好的。',
    'birthdayCare_heartfelt_natural': '生日快乐！新的一岁顺顺利利，比赛也加油，别忘了照顾自己。',
    'birthdayCare_heartfelt_restrained': '生日快乐。祝你新的一岁顺利，也记得休息。',
    'birthdayCare_heartfelt_closer': '生日快乐！希望你这一岁轻松一点、顺一点，比赛忙完也要好好补一顿。',
    'birthdayCare_with_meme_natural': '生日快乐！今天先把 ddl 放一边，给自己放个小假，回头必须吃顿好的。',
    'birthdayCare_with_meme_restrained': '生日快乐。比赛也辛苦了，今天先好好休息一下。',
    'birthdayCare_with_meme_closer': '生日快乐！比赛再忙也别忘了给自己放个小假，等你忙完一起吃顿好的。',
    'lightCare_gentle_natural': '看到你说今天很累，辛苦了。今晚早点休息，别硬撑。',
    'lightCare_gentle_restrained': '看到你说今天很累，先好好休息。看到就好，不用急着回。',
    'lightCare_gentle_closer': '看到你说今天很累，有点担心你。先好好休息，想聊的时候我在。',
    'lightCare_follow_emotion_natural': '那就先歇一歇吧，今天不用逼自己状态很好。',
    'lightCare_follow_emotion_restrained': '先休息一下吧，不用急着调整状态。',
    'lightCare_follow_emotion_closer': '累的时候就先停一下，我在这边，想说话再说。',
    'lightCare_invite_natural': '周末要不要出去走走？不用特意安排很满，换换气也行。',
    'lightCare_invite_restrained': '如果周末方便，可以出去走走；不想动也没关系。',
    'lightCare_invite_closer': '周末如果你想换换心情，我可以陪你出去走一小会儿。',
    'projectSync_casual_ask_natural': 'PPT 进度怎么样啦？要不要我先帮你搭一下结构。',
    'projectSync_casual_ask_restrained': 'PPT 进度还顺利吗？有需要的话我可以补一部分。',
    'projectSync_casual_ask_closer': 'PPT 那边辛苦啦，需要的话我可以先接一点过来。',
    'projectSync_formal_sync_natural': '我看 PPT 初稿周五前要同步，要不今晚先对一下结构，我把要补的部分列出来。',
    'projectSync_formal_sync_restrained': 'PPT 初稿周五前同步。我今晚可以先整理结构和待补内容。',
    'projectSync_formal_sync_closer': 'PPT 初稿这块我来一起盯一下，今晚先对结构，后面会稳一点。',
    'projectSync_gentle_push_natural': 'PPT 那边还顺利吗？如果卡住了，我可以先帮你搭个框架。',
    'projectSync_gentle_push_restrained': 'PPT 进度还顺利吗？需要的话我可以先补框架部分。',
    'projectSync_gentle_push_closer': 'PPT 那边别一个人扛着，需要的话我可以先帮你接一块。',
    'projectSync_todo_natural': '我先把待办列一下，你看看有没有漏的，我们再一起补。',
    'projectSync_todo_restrained': '我先整理一版待办，你确认一下是否需要补充。',
    'projectSync_todo_closer': '我先把待办理出来，咱们对一下，后面推进会轻松点。',
    'projectSync_schedule_natural': '周三晚上有空吗？可以一起对一下 PPT 结构。',
    'projectSync_schedule_restrained': '周三晚上如果方便，可以对一下 PPT 结构。',
    'projectSync_schedule_closer': '周三晚上要不要一起对一下？我也想把这块早点弄稳。',
    'projectSync_teacher_confirm_natural': '收到老师，我这边会在周五 23:59 前提交实验报告。',
    'projectSync_teacher_confirm_restrained': '收到老师，我会按要求在周五 23:59 前提交。',
    'projectSync_teacher_confirm_closer': '收到老师，辛苦提醒。我会在周五 23:59 前提交实验报告。',
    'projectSync_teacher_plan_natural': '收到老师，我今晚先补复杂度分析，明天检查一遍后提交。',
    'projectSync_teacher_plan_restrained': '收到老师，我会先补完复杂度分析，并在提交前再检查一遍。',
    'projectSync_teacher_plan_closer': '收到老师，辛苦提醒。我今晚会先补复杂度分析，明天检查后提交。',
    'projectSync_teacher_question_natural':
        '收到老师，我想确认一下：实验报告里的复杂度分析需要单独写在最后一节吗？',
    'projectSync_teacher_question_restrained':
        '收到老师。想确认一下，实验报告中的复杂度分析是否需要单独成节？',
    'projectSync_teacher_question_closer':
        '收到老师，辛苦提醒。我想确认一下，复杂度分析是否需要单独写在最后一节？',
    'reconnect_follow_topic_natural': '你上次说的那个游戏更新我看了下，这次改动还挺多的哈哈。',
    'reconnect_follow_topic_restrained': '你上次说的那个游戏更新我看到了，这次改动还挺多。',
    'reconnect_follow_topic_closer': '你上次说的那个游戏更新我看了，想起之前跟你聊这个还挺有意思的。',
    'reconnect_ask_status_natural': '最近怎么样？有阵子没聊了，忙不忙。',
    'reconnect_ask_status_restrained': '好久没聊，最近还好吗？',
    'reconnect_ask_status_closer': '好久没聊了，突然有点想问问你最近怎么样。',
    'reconnect_share_natural': '刚看到个挺有意思的内容，感觉你可能会喜欢，发你看看。',
    'reconnect_share_restrained': '看到个内容，觉得你可能会感兴趣，发你看看。',
    'reconnect_share_closer': '看到这个就想起你之前会喜欢这类东西，发你看看。',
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
