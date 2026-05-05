import '../models/detected_signal.dart';
import '../models/social_memory.dart';

enum MemoryCaptureItemStatus { pending, saved, ignored, editing }

class MemoryCaptureItem {
  final String id;
  final String frontTag;
  final String title;
  final String description;
  final String sourceLabel;
  final String sourceId;
  final SignalSource source;
  final String friendId;
  final String friendName;
  final String? timeHint;
  final String reminderMode;
  final List<String> relatedFriendIds;
  final List<String> relatedMemoryIds;
  final MemoryCaptureItemStatus status;
  final SocialMemory candidateMemory;

  const MemoryCaptureItem({
    required this.id,
    required this.frontTag,
    required this.title,
    required this.description,
    required this.sourceLabel,
    required this.sourceId,
    required this.source,
    required this.friendId,
    required this.friendName,
    this.timeHint,
    this.reminderMode = '仅记录',
    this.relatedFriendIds = const [],
    this.relatedMemoryIds = const [],
    this.status = MemoryCaptureItemStatus.pending,
    required this.candidateMemory,
  });

  MemoryCaptureItem copyWith({
    String? title,
    String? description,
    String? timeHint,
    String? reminderMode,
    MemoryCaptureItemStatus? status,
    SocialMemory? candidateMemory,
  }) {
    return MemoryCaptureItem(
      id: id,
      frontTag: frontTag,
      title: title ?? this.title,
      description: description ?? this.description,
      sourceLabel: sourceLabel,
      sourceId: sourceId,
      source: source,
      friendId: friendId,
      friendName: friendName,
      timeHint: timeHint ?? this.timeHint,
      reminderMode: reminderMode ?? this.reminderMode,
      relatedFriendIds: relatedFriendIds,
      relatedMemoryIds: relatedMemoryIds,
      status: status ?? this.status,
      candidateMemory: candidateMemory ?? this.candidateMemory,
    );
  }
}

class MemoryCaptureGroup {
  final String groupId;
  final String sourceId;
  final String friendId;
  final List<MemoryCaptureItem> items;
  final int currentIndex;
  final MemoryCaptureItemStatus status;

  const MemoryCaptureGroup({
    required this.groupId,
    required this.sourceId,
    required this.friendId,
    required this.items,
    this.currentIndex = 0,
    this.status = MemoryCaptureItemStatus.pending,
  });

  MemoryCaptureGroup copyWith({
    List<MemoryCaptureItem>? items,
    int? currentIndex,
    MemoryCaptureItemStatus? status,
  }) {
    return MemoryCaptureGroup(
      groupId: groupId,
      sourceId: sourceId,
      friendId: friendId,
      items: items ?? this.items,
      currentIndex: currentIndex ?? this.currentIndex,
      status: status ?? this.status,
    );
  }
}
