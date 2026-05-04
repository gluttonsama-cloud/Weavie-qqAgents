import 'action_guide.dart';

class QzoneDynamic {
  final String id;
  final String friendId;
  final String friendName;
  final String avatar;
  final String content;
  final DateTime publishedAt;
  final List<String> detectedMemoryIds;
  final bool isWoven;
  final ActionScenario? suggestedScenario;

  QzoneDynamic({
    required this.id,
    required this.friendId,
    required this.friendName,
    required this.avatar,
    required this.content,
    required this.publishedAt,
    required this.detectedMemoryIds,
    required this.isWoven,
    this.suggestedScenario,
  });
}
