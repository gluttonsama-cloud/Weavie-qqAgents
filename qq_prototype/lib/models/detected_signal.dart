import 'action_guide.dart';

enum SignalSource { chat, dynamic, group, profile }
enum SignalType { birthday, status, topic, event, emotion, reconnect, project }
enum SensitivityLevel { low, medium, high }

class DetectedSignal {
  final String id;
  final String friendId;
  final SignalSource source;
  final SignalType type;
  final String summary;
  final String evidenceSnippet;
  final SensitivityLevel sensitivity;
  final double confidence;
  final ActionScenario? suggestedScenario;

  DetectedSignal({
    required this.id,
    required this.friendId,
    required this.source,
    required this.type,
    required this.summary,
    required this.evidenceSnippet,
    required this.sensitivity,
    required this.confidence,
    this.suggestedScenario,
  });
}
