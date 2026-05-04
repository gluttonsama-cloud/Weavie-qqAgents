import 'package:flutter/material.dart';
import 'contact.dart';
import 'message.dart';

enum ConversationType { private_, group }

class GroupInfo {
  final String id;
  final String name;
  final Color themeColor;
  final List<Contact> members;
  final String announcement;

  GroupInfo({
    required this.id,
    required this.name,
    required this.themeColor,
    required this.members,
    this.announcement = '',
  });
}

class Conversation {
  final String id;
  final ConversationType type;
  final Contact? contact;
  final GroupInfo? groupInfo;
  List<Message> messages;
  int unreadCount;
  bool isTyping;
  bool isPinned;

  Conversation({
    required this.id,
    required this.type,
    this.contact,
    this.groupInfo,
    List<Message>? messages,
    this.unreadCount = 0,
    this.isTyping = false,
    this.isPinned = false,
  }) : messages = messages ?? [];

  String get displayName =>
      type == ConversationType.private_ ? contact!.name : groupInfo!.name;

  String get nameWithCount => type == ConversationType.private_
      ? contact!.name
      : '${groupInfo!.name} (${groupInfo!.members.length + 1})';

  String get avatarLetter => type == ConversationType.private_
      ? contact!.avatarLetter
      : groupInfo!.name[0];

  Color get themeColor => type == ConversationType.private_
      ? contact!.themeColor
      : groupInfo!.themeColor;

  bool get isGroup => type == ConversationType.group;

  String get lastMessage {
    if (messages.isEmpty) return '';
    final msg = messages.last;
    if (isGroup && !msg.isMe && msg.senderName != null) {
      return '${msg.senderName}: ${msg.text}';
    }
    return msg.text;
  }

  String get lastTime {
    if (messages.isEmpty) return '';
    return messages.last.timeLabel;
  }

  DateTime get lastTimestamp {
    if (messages.isEmpty) return DateTime(2000);
    return messages.last.timestamp;
  }
}
