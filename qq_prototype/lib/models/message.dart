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
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        timestamp = timestamp ?? DateTime.now();

  String get timeLabel {
    return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
  }
}
