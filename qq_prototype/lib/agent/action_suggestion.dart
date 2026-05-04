import '../models/action_guide.dart';
import '../models/detected_signal.dart';

enum ActionProactiveLevel { silent, low, medium }

class ActionSuggestion {
  final String id;
  final String friendId;
  final SignalSource source;
  final String triggerId;
  final ActionScenario scenario;
  final String narration;
  final ActionGuidePlan plan;
  final ActionProactiveLevel proactiveLevel;

  ActionSuggestion({
    required this.id,
    required this.friendId,
    required this.source,
    required this.triggerId,
    required this.scenario,
    required this.narration,
    required this.plan,
    this.proactiveLevel = ActionProactiveLevel.low,
  });
}
