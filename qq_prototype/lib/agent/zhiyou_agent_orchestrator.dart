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

/// 织友 Agent 的统一编排入口。
///
/// 页面只能调用本类暴露的能力，避免直接串联检测、温度、引导等底层服务。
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

  /// 消息旁「记一下」入口。只生成确认卡数据，不静默保存。
  MemoryCaptureSuggestion? inspectChatForMemoryCapture(String conversationId) {
    final suggestion = inspectChat(conversationId);
    if (suggestion == null || suggestion.candidateMemories.isEmpty) {
      return null;
    }

    final firstMemory = suggestion.candidateMemories.first;
    return MemoryCaptureSuggestion(
      id: 'memcap_chat_$conversationId',
      friendId: suggestion.friendId,
      source: suggestion.source,
      triggerId: suggestion.triggerId,
      title: _captureTitle(suggestion, firstMemory),
      detail: _captureDetail(suggestion, firstMemory),
      candidateMemories: suggestion.candidateMemories,
    );
  }

  /// 输入框旁「织友」入口。只生成 Action Dock 数据，不写入记忆。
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
        friendId: suggestion.friendId,
        scenario: scenario,
      ),
    );
  }

  /// 确认记录：编辑只覆盖标题和补充，不改变来源、记忆类型或温度权重。
  void confirmMemoryCapture(
    MemoryCaptureSuggestion capture, {
    String? title,
    String? detail,
  }) {
    final memories = <SocialMemory>[];

    for (var i = 0; i < capture.candidateMemories.length; i++) {
      final memory = capture.candidateMemories[i];
      memories.add(
        SocialMemory(
          id: memory.id,
          friendId: memory.friendId,
          type: memory.type,
          title: i == 0 ? (title ?? capture.title) : memory.title,
          detail: i == 0 ? (detail ?? capture.detail) : memory.detail,
          sourceText: memory.sourceText,
          createdAt: memory.createdAt,
          affectsTemperature: memory.affectsTemperature,
          status: memory.status,
          visibility: memory.visibility,
        ),
      );
    }

    _state.weaveMemories(memories);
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

  String _captureTitle(AgentSuggestion suggestion, SocialMemory memory) {
    if (suggestion.scenario == ActionScenario.birthdayCare) {
      return '小陈生日将近';
    }
    return memory.title;
  }

  String _captureDetail(AgentSuggestion suggestion, SocialMemory memory) {
    if (suggestion.scenario == ActionScenario.birthdayCare) {
      return '最近还在赶 AIGC 比赛';
    }
    return memory.detail;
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
      return SocialMemory(
        id: 'mem_${signal.id}',
        friendId: friendId,
        type: _signalTypeToMemoryType(signal.type),
        title: signal.summary,
        detail: signal.evidenceSnippet,
        sourceText: signal.evidenceSnippet,
        createdAt: DateTime.now(),
        affectsTemperature: true,
        status: MemoryStatus.candidate,
        visibility: MemoryVisibility.private,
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
    for (final signal in signals) {
      if (signal.suggestedScenario == ActionScenario.birthdayCare) {
        return ActionScenario.birthdayCare;
      }
    }
    for (final signal in signals) {
      if (signal.suggestedScenario == ActionScenario.lightCare) {
        return ActionScenario.lightCare;
      }
    }
    for (final signal in signals) {
      if (signal.suggestedScenario == ActionScenario.reconnect) {
        return ActionScenario.reconnect;
      }
    }
    for (final signal in signals) {
      if (signal.suggestedScenario == ActionScenario.projectSync) {
        return ActionScenario.projectSync;
      }
    }
    return signals.firstOrNull?.suggestedScenario;
  }
}
