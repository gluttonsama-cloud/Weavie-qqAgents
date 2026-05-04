import '../models/action_guide.dart';
import '../models/detected_signal.dart';
import '../models/social_memory.dart';

enum SuggestionSurface { chatInlineBar, dynamicCard, relationshipCard }

class AgentSuggestion {
  final String id;
  final String friendId;
  final SignalSource source;
  final String triggerId;
  final SuggestionSurface surface;
  final String narration;
  final List<String> quickActions;
  final List<DetectedSignal> signals;
  final List<SocialMemory> candidateMemories;
  final ActionScenario? scenario;
  final String surfaceText;
  final String explanation;
  final bool requiresBoundaryQuestion;

  AgentSuggestion({
    required this.id,
    required this.friendId,
    required this.source,
    required this.triggerId,
    required this.surface,
    required this.narration,
    this.quickActions = const ['记一下', '帮我回', '稍后', '忽略'],
    required this.signals,
    required this.candidateMemories,
    this.scenario,
    required this.surfaceText,
    required this.explanation,
    required this.requiresBoundaryQuestion,
  });
}
