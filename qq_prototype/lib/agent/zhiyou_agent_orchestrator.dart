import '../models/action_guide.dart';
import '../models/detected_signal.dart';
import '../models/relationship.dart';
import '../models/social_memory.dart';
import '../services/action_guide_engine.dart';
import '../services/signal_detector.dart';
import '../services/temperature_engine.dart';
import '../state/app_state.dart';
import 'action_suggestion.dart';
import 'agent_policy_engine.dart';
import 'agent_suggestion.dart';
import 'explanation_builder.dart';
import 'memory_capture_suggestion.dart';

class ZhiyouAgentOrchestrator {
  final AppState _state;
  final SignalDetector _signalDetector;
  final TemperatureEngine _temperatureEngine;
  final ActionGuideEngine _actionGuideEngine;
  final AgentPolicyEngine _policyEngine;
  final ExplanationBuilder _explanationBuilder;

  final Map<String, AgentSuggestion> _suggestions = {};

  ZhiyouAgentOrchestrator({
    required AppState state,
    SignalDetector? signalDetector,
    TemperatureEngine? temperatureEngine,
    ActionGuideEngine? actionGuideEngine,
    AgentPolicyEngine? policyEngine,
    ExplanationBuilder? explanationBuilder,
  }) : _state = state,
       _signalDetector = signalDetector ?? SignalDetector(),
       _temperatureEngine = temperatureEngine ?? TemperatureEngine(),
       _actionGuideEngine = actionGuideEngine ?? ActionGuideEngine(),
       _policyEngine = policyEngine ?? AgentPolicyEngine(),
       _explanationBuilder = explanationBuilder ?? ExplanationBuilder();

  AgentSuggestion? inspectChat(String conversationId) {
    final conv = _state.getConversationById(conversationId);
    if (conv == null) return null;

    final signals = _signalDetector.detectForConversation(conv);
    if (signals.isEmpty) return null;

    final friendId = conv.contact?.id ?? '';
    final profile = _temperatureEngine.buildProfile(
      friendId: friendId,
      memories: _state.memoriesForFriend(friendId),
    );
    final decisions = signals.map(
      (signal) => _policyEngine.decide(signal: signal, profile: profile),
    );
    if (!decisions.any((decision) => decision.shouldSurface)) return null;

    final candidateMemories = _signalsToMemories(signals, friendId);
    final scenario = _resolveScenario(signals);
    final surfaceText = signals
        .map((signal) => '- ${signal.summary}')
        .join('\n');
    final explanation = _explanationBuilder.buildFullExplanation(
      signals: signals,
      profile: profile,
      scenario: scenario,
    );

    final suggestion = AgentSuggestion(
      id: 'sug_chat_$conversationId',
      friendId: friendId,
      source: SignalSource.chat,
      triggerId: _chatTriggerId(conv),
      surface: SuggestionSurface.chatInlineBar,
      narration: _buildNarration(
        source: SignalSource.chat,
        scenario: scenario,
        signals: signals,
      ),
      signals: signals,
      candidateMemories: candidateMemories,
      scenario: scenario,
      surfaceText: surfaceText,
      explanation: explanation,
      requiresBoundaryQuestion: decisions.any(
        (decision) => decision.requiresBoundaryQuestion,
      ),
    );

    _rememberSuggestion(suggestion);
    return suggestion;
  }

  AgentSuggestion? inspectDynamic(String dynamicId) {
    final dynamic = _state.getDynamicById(dynamicId);
    if (dynamic == null) return null;

    final signals = _signalDetector.detectForDynamic(dynamic);
    if (signals.isEmpty) return null;

    final friendId = dynamic.friendId;
    final profile = _temperatureEngine.buildProfile(
      friendId: friendId,
      memories: _state.memoriesForFriend(friendId),
    );
    final decisions = signals.map(
      (signal) => _policyEngine.decide(signal: signal, profile: profile),
    );
    if (!decisions.any((decision) => decision.shouldSurface)) return null;

    final candidateMemories = _signalsToMemories(signals, friendId);
    final scenario = _resolveScenario(signals);
    final surfaceText = signals
        .map((signal) => '- ${signal.summary}')
        .join('\n');
    final explanation = _explanationBuilder.buildFullExplanation(
      signals: signals,
      profile: profile,
      scenario: scenario,
    );

    final suggestion = AgentSuggestion(
      id: 'sug_dynamic_$dynamicId',
      friendId: friendId,
      source: SignalSource.dynamic,
      triggerId: dynamicId,
      surface: SuggestionSurface.dynamicCard,
      narration: _buildNarration(
        source: SignalSource.dynamic,
        scenario: scenario,
        signals: signals,
      ),
      signals: signals,
      candidateMemories: candidateMemories,
      scenario: scenario,
      surfaceText: surfaceText,
      explanation: explanation,
      requiresBoundaryQuestion: decisions.any(
        (decision) => decision.requiresBoundaryQuestion,
      ),
    );

    _rememberSuggestion(suggestion);
    return suggestion;
  }

  MemoryCaptureGroup? inspectChatForMemoryCapture(String conversationId) {
    final suggestion = inspectChat(conversationId);
    final conv = _state.getConversationById(conversationId);
    if (suggestion == null || conv?.contact == null) return null;

    final items = _memoryItemsForSuggestion(
      suggestion,
      conv!.contact!.name,
      conv,
    );
    if (items.isEmpty) return null;

    return MemoryCaptureGroup(
      groupId: 'memory_group_$conversationId',
      sourceId: items.first.sourceId,
      friendId: suggestion.friendId,
      items: items,
    );
  }

  MemoryCaptureGroup? inspectDynamicForMemoryCapture(String dynamicId) {
    final suggestion = inspectDynamic(dynamicId);
    final dynamic = _state.getDynamicById(dynamicId);
    if (suggestion == null || dynamic == null) return null;

    final items = _memoryItemsForSuggestion(
      suggestion,
      dynamic.friendName,
      dynamic,
    );
    if (items.isEmpty) return null;

    return MemoryCaptureGroup(
      groupId: 'memory_group_dynamic_$dynamicId',
      sourceId: items.first.sourceId,
      friendId: suggestion.friendId,
      items: items,
    );
  }

  SocialMemory? confirmMemoryCaptureItem(
    MemoryCaptureGroup group,
    String itemId, {
    String? title,
    String? description,
    String? timeHint,
    String? reminderMode,
  }) {
    final item = group.items.where((candidate) => candidate.id == itemId);
    if (item.isEmpty) return null;

    final selected = item.first;
    final memory = SocialMemory(
      id: selected.candidateMemory.id,
      friendId: selected.friendId,
      type: selected.candidateMemory.type,
      title: title ?? selected.title,
      detail: description ?? selected.description,
      sourceText: selected.candidateMemory.sourceText,
      createdAt: selected.candidateMemory.createdAt,
      affectsTemperature: selected.candidateMemory.affectsTemperature,
      status: MemoryStatus.candidate,
      visibility: selected.candidateMemory.visibility,
      isProfileInfo: selected.candidateMemory.isProfileInfo,
      profileField: selected.candidateMemory.profileField,
      sourceIds: selected.candidateMemory.sourceIds,
      topicIds: selected.candidateMemory.topicIds,
    );

    _state.weaveMemories([memory]);
    return memory;
  }

  void ignoreMemoryCaptureItem(MemoryCaptureGroup group, String itemId) {}

  ActionSuggestion? inspectChatForAction(String conversationId) {
    final suggestion = inspectChat(conversationId);
    final scenario = suggestion?.scenario;
    if (suggestion == null || scenario == null) return null;

    return ActionSuggestion(
      id: 'action_chat_$conversationId',
      friendId: suggestion.friendId,
      source: suggestion.source,
      triggerId: suggestion.triggerId,
      scenario: scenario,
      narration: _buildActionNarration(scenario),
      plan: _actionGuideEngine.buildPlan(
        context: _actionContextForSuggestion(suggestion),
      ),
    );
  }

  ActionSuggestion? inspectDynamicForAction(String dynamicId) {
    final suggestion = inspectDynamic(dynamicId);
    final scenario = suggestion?.scenario;
    if (suggestion == null || scenario == null) return null;

    return ActionSuggestion(
      id: 'action_dynamic_$dynamicId',
      friendId: suggestion.friendId,
      source: suggestion.source,
      triggerId: suggestion.triggerId,
      scenario: scenario,
      narration: _buildActionNarration(scenario),
      plan: _actionGuideEngine.buildPlan(
        context: _actionContextForSuggestion(suggestion),
      ),
    );
  }

  void weaveSuggestion(String suggestionId) {
    final suggestion =
        _suggestions[suggestionId] ?? _state.suggestionsById[suggestionId];
    if (suggestion == null) return;

    _state.weaveMemories(suggestion.candidateMemories);
    if (suggestion.source == SignalSource.dynamic) {
      final dynamicId = suggestionId.replaceFirst('sug_dynamic_', '');
      _state.weaveDynamic(dynamicId, suggestion);
    }
  }

  ActionGuidePlan startActionGuide(String friendId, ActionScenario scenario) {
    return _actionGuideEngine.buildPlan(friendId: friendId, scenario: scenario);
  }

  ActionSelectionResult selectActionOption({
    required ActionScenario scenario,
    required String optionId,
  }) {
    return _actionGuideEngine.selectOption(
      scenario: scenario,
      optionId: optionId,
    );
  }

  GeneratedMessage generateMessage({
    required ActionScenario scenario,
    required String optionId,
    String? boundaryOptionId,
  }) {
    return _actionGuideEngine.generate(
      scenario: scenario,
      optionId: optionId,
      boundaryOptionId: boundaryOptionId,
    );
  }

  GeneratedMessage adjustDraft(
    GeneratedMessage draft,
    DraftAdjustment adjustment,
  ) {
    return _actionGuideEngine.adjustDraft(draft, adjustment);
  }

  RelationshipProfile getProfile(String friendId) {
    return _temperatureEngine.buildProfile(
      friendId: friendId,
      memories: _state.memoriesForFriend(friendId),
    );
  }

  String _chatTriggerId(dynamic conv) {
    for (final message in conv.messages.reversed) {
      if (!message.isMe) return message.id;
    }
    return conv.id;
  }

  List<MemoryCaptureItem> _memoryItemsForSuggestion(
    AgentSuggestion suggestion,
    String friendName,
    dynamic conversation,
  ) {
    final memories = suggestion.source == SignalSource.dynamic
        ? suggestion.candidateMemories
        : _dedupeMemoryCards(suggestion.candidateMemories);
    return memories.map((memory) {
      return MemoryCaptureItem(
        id: 'capture_${memory.id}',
        frontTag: _frontTagForMemory(memory),
        title: _captureTitle(memory, friendName),
        description: _captureDescription(memory),
        sourceLabel: suggestion.source == SignalSource.chat
            ? '来自与$friendName的聊天'
            : '来自$friendName的动态',
        sourceId: _sourceIdForEvidence(
          conversation,
          memory.sourceText,
          fallback: suggestion.triggerId,
        ),
        source: suggestion.source,
        friendId: suggestion.friendId,
        friendName: friendName,
        timeHint: _timeHintForMemory(memory),
        reminderMode: _reminderModeForMemory(memory),
        relatedFriendIds: [suggestion.friendId],
        candidateMemory: memory,
      );
    }).toList();
  }

  List<SocialMemory> _dedupeMemoryCards(List<SocialMemory> memories) {
    final hasEvent = memories.any((memory) => memory.type == MemoryType.event);
    if (!hasEvent) return memories;
    return memories.where((memory) => memory.type != MemoryType.topic).toList();
  }

  ActionGuideContext _actionContextForSuggestion(AgentSuggestion suggestion) {
    final contact = _state.getContactById(suggestion.friendId);
    return ActionGuideContext(
      friendId: suggestion.friendId,
      friendName: contact?.name ?? '对方',
      scenario: suggestion.scenario!,
      signals: suggestion.signals.map((signal) => signal.summary).toList(),
      relationshipTone: contact?.relationLabel ?? '',
    );
  }

  String _captureTitle(SocialMemory memory, String friendName) {
    if (memory.type == MemoryType.birthday) {
      return '$friendName生日将近';
    }
    if (_isCourseDeadline(memory)) {
      return '数据结构实验报告周五截止';
    }
    if (_isQZoneAtomicTitle(memory.title)) {
      return memory.title;
    }
    if (memory.type == MemoryType.dynamic || memory.type == MemoryType.status) {
      return memory.title;
    }
    if (memory.type == MemoryType.event ||
        memory.type == MemoryType.topic ||
        memory.type == MemoryType.promise) {
      final topic = _eventTopic(memory);
      if (topic != null) return '$friendName最近在赶 $topic';
    }
    return memory.title;
  }

  String _captureDescription(SocialMemory memory) {
    if (memory.type == MemoryType.birthday) {
      return '生日当天可提醒你轻松祝福。';
    }
    if (_isCourseDeadline(memory)) {
      return '这可以帮你记住课程截止时间，后续提醒提交。';
    }
    if (memory.type == MemoryType.dynamic || memory.type == MemoryType.status) {
      return '这可以帮助织友给出更有分寸的轻关心建议。';
    }
    if (memory.type == MemoryType.event ||
        memory.type == MemoryType.topic ||
        memory.type == MemoryType.promise) {
      return '这可以帮助织友给出更贴近近况的关心建议。';
    }
    return memory.detail;
  }

  bool _isQZoneAtomicTitle(String title) {
    return title == '报名了 AIGC 比赛' ||
        title == '这个月要赶作品' ||
        title == '比赛结束后想去上海' ||
        title == '喜欢抹茶拿铁';
  }

  String? _timeHintForMemory(SocialMemory memory) {
    if (memory.type != MemoryType.birthday) return null;
    final source = '${memory.title} ${memory.detail} ${memory.sourceText}';
    for (final value in [
      '下周三',
      '周六',
      '周五',
      '周四',
      '周三',
      '周二',
      '周一',
      '今天',
      '明天',
      '下周',
    ]) {
      if (source.contains(value)) return value;
    }
    return null;
  }

  String _reminderModeForMemory(SocialMemory memory) {
    if (_isCourseDeadline(memory)) return '提前一天';
    return memory.type == MemoryType.birthday ? '当天提醒' : '仅记录';
  }

  String? _eventTopic(SocialMemory memory) {
    final source = '${memory.title} ${memory.detail} ${memory.sourceText}';
    if (source.contains('AIGC')) return 'AIGC 比赛';
    if (source.contains('比赛')) return '比赛';
    if (source.contains('PPT')) return 'PPT 初稿';
    return null;
  }

  String _sourceIdForEvidence(
    dynamic conversation,
    String evidence, {
    required String fallback,
  }) {
    if (evidence.isEmpty) return fallback;
    try {
      for (final message in conversation.messages) {
        if (message.text == evidence || message.text.contains(evidence)) {
          return message.id;
        }
      }
    } catch (_) {
      return fallback;
    }
    return fallback;
  }

  String _frontTagForMemory(SocialMemory memory) {
    if (_isCourseDeadline(memory)) return '课程事项';
    if (memory.title == '报名了 AIGC 比赛') return '事件';
    if (memory.title == '这个月要赶作品') return '近况';
    if (memory.title == '比赛结束后想去上海') return '计划';
    if (memory.title == '喜欢抹茶拿铁') return '喜好';
    return switch (memory.type) {
      MemoryType.birthday => '重要日子',
      MemoryType.event || MemoryType.promise => '近期事项',
      MemoryType.dynamic || MemoryType.status => '心情状态',
      MemoryType.topic || MemoryType.preference => '兴趣特质',
    };
  }

  bool _isCourseDeadline(SocialMemory memory) {
    final source = '${memory.title} ${memory.detail} ${memory.sourceText}';
    return source.contains('数据结构') && source.contains('实验报告');
  }

  String _buildNarration({
    required SignalSource source,
    required ActionScenario? scenario,
    required List<DetectedSignal> signals,
  }) {
    if (source == SignalSource.chat &&
        scenario == ActionScenario.birthdayCare) {
      return '小陈提到生日和比赛，要不要轻轻处理一下？';
    }
    if (source == SignalSource.dynamic &&
        scenario == ActionScenario.lightCare) {
      return '小雨刚发了低能量动态，适合轻轻关心一下。';
    }
    if (source == SignalSource.dynamic &&
        scenario == ActionScenario.projectSync) {
      return '小林提到项目同步，可以顺手整理一下。';
    }
    if (signals.isNotEmpty) {
      return '${signals.first.summary}，要不要让织友帮你轻轻处理？';
    }
    return '织友看到一个可以轻轻处理的线索。';
  }

  String _buildActionNarration(ActionScenario scenario) => switch (scenario) {
    ActionScenario.birthdayCare => '要不要回一句生日祝福？',
    ActionScenario.reconnect => '要不要轻轻破个冰？',
    ActionScenario.lightCare => '要不要回一句轻关心？',
    ActionScenario.projectSync => '要不要帮你整理一句推进话术？',
    ActionScenario.conflictSoften => '要不要先把语气缓下来？',
  };

  void _rememberSuggestion(AgentSuggestion suggestion) {
    _suggestions[suggestion.id] = suggestion;
    _state.addCandidateSuggestion(suggestion);
  }

  List<SocialMemory> _signalsToMemories(
    List<DetectedSignal> signals,
    String friendId,
  ) {
    return signals.map((signal) {
      final isPreference = signal.summary == '喜欢抹茶拿铁';
      return SocialMemory(
        id: 'mem_${signal.id}',
        friendId: friendId,
        type: isPreference
            ? MemoryType.preference
            : _signalTypeToMemoryType(signal.type),
        title: signal.summary,
        detail: signal.evidenceSnippet,
        sourceText: signal.evidenceSnippet,
        createdAt: DateTime.now(),
        affectsTemperature: true,
        status: MemoryStatus.candidate,
        visibility: MemoryVisibility.private,
        isProfileInfo: isPreference,
        profileField: isPreference ? 'likes' : null,
        sourceIds: [signal.id],
      );
    }).toList();
  }

  MemoryType _signalTypeToMemoryType(SignalType type) => switch (type) {
    SignalType.birthday => MemoryType.birthday,
    SignalType.emotion => MemoryType.dynamic,
    SignalType.project => MemoryType.promise,
    SignalType.reconnect => MemoryType.status,
    SignalType.topic => MemoryType.topic,
    SignalType.event => MemoryType.event,
    SignalType.status => MemoryType.status,
  };

  ActionScenario? _resolveScenario(List<DetectedSignal> signals) {
    for (final scenario in [
      ActionScenario.birthdayCare,
      ActionScenario.lightCare,
      ActionScenario.reconnect,
      ActionScenario.projectSync,
    ]) {
      for (final signal in signals) {
        if (signal.suggestedScenario == scenario) return scenario;
      }
    }
    return signals.firstOrNull?.suggestedScenario;
  }
}
