import 'contact.dart';

class Comment {
  final String authorName;
  final String content;
  final DateTime timestamp;

  Comment({
    required this.authorName,
    required this.content,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  String get timeLabel {
    final now = DateTime.now();
    final diff = now.difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    return '${timestamp.month}月${timestamp.day}日';
  }
}

class FeedPost {
  final String id;
  final Contact author;
  final String content;
  final DateTime timestamp;
  final bool hasImage;
  int likeCount;
  bool isLiked;
  final List<String> likedByNames;
  final List<Comment> comments;

  FeedPost({
    required this.id,
    required this.author,
    required this.content,
    required this.timestamp,
    this.hasImage = false,
    this.likeCount = 0,
    this.isLiked = false,
    List<String>? likedByNames,
    List<Comment>? comments,
  })  : likedByNames = likedByNames ?? [],
        comments = comments ?? [];

  int get commentCount => comments.length;

  String get timeLabel {
    final now = DateTime.now();
    final diff = now.difference(timestamp);
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays == 1) return '昨天';
    return '${timestamp.month}月${timestamp.day}日';
  }
}
