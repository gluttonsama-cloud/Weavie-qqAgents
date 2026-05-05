enum MemoryType { birthday, status, topic, event, dynamic, promise, preference }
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
  
  // 新增字段
  final bool isProfileInfo;
  final String? profileField;
  final List<String> sourceIds;
  final List<String> topicIds;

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
    this.isProfileInfo = false,
    this.profileField,
    this.sourceIds = const [],
    this.topicIds = const [],
  });

  SocialMemory copyWith({
    MemoryStatus? status,
  }) {
    return SocialMemory(
      id: id,
      friendId: friendId,
      type: type,
      title: title,
      detail: detail,
      sourceText: sourceText,
      createdAt: createdAt,
      affectsTemperature: affectsTemperature,
      status: status ?? this.status,
      visibility: visibility,
      isProfileInfo: isProfileInfo,
      profileField: profileField,
      sourceIds: sourceIds,
      topicIds: topicIds,
    );
  }
}

class MemorySource {
  final String id;
  final String type; // e.g., 'qzone_post', 'chat'
  final String? externalId; // e.g., post_id
  final String authorId;
  final String textExcerpt;
  final DateTime sourceCreatedAt;
  final DateTime capturedAt;

  MemorySource({
    required this.id,
    required this.type,
    this.externalId,
    required this.authorId,
    required this.textExcerpt,
    required this.sourceCreatedAt,
    required this.capturedAt,
  });
}
