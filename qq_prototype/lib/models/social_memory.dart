enum MemoryType { birthday, status, topic, event, dynamic, promise }
enum MemoryStatus { candidate, woven, muted }
enum MemoryVisibility { private, hidden }

class SocialMemory {
  final String id;
  final String friendId;
  final MemoryType type;
  final String title;
  final String detail;
  final String sourceText;
  final DateTime createdAt;
  final bool affectsTemperature;
  final MemoryStatus status;
  final MemoryVisibility visibility;

  SocialMemory({
    required this.id,
    required this.friendId,
    required this.type,
    required this.title,
    required this.detail,
    required this.sourceText,
    required this.createdAt,
    required this.affectsTemperature,
    required this.status,
    required this.visibility,
  });
}
