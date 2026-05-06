enum MessageType { text, image, system }

class Message {
  final String id;
  final String text;
  final bool isMe;
  final DateTime timestamp;
  final MessageType type;
  final String? senderName;
  final String? senderId;

  Message({
    String? id,
    required this.text,
    required this.isMe,
    DateTime? timestamp,
    this.type = MessageType.text,
    this.senderName,
    this.senderId,
  }) : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
       timestamp = timestamp ?? DateTime.now();

  String get timeLabel {
    final now = DateTime.now();
    if (timestamp.year != now.year ||
        timestamp.month != now.month ||
        timestamp.day != now.day) {
      return '${timestamp.month}月${timestamp.day}日';
    }
    return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
