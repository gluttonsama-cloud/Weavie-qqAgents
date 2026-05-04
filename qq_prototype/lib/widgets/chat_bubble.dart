import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../state/app_state.dart';
import '../screens/profile_page.dart';
import 'bubble_painter.dart';

class ChatBubble extends StatelessWidget {
  final Message msg;
  final Conversation conv;

  const ChatBubble({super.key, required this.msg, required this.conv});

  @override
  Widget build(BuildContext context) {
    if (msg.type == MessageType.system) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(msg.text, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!msg.isMe)
            GestureDetector(
              onTap: () {
                if (msg.senderId != null) {
                  final contact = context.read<AppState>().getContactById(msg.senderId!);
                  if (contact != null) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage(contact: contact)));
                  }
                }
              },
              child: _avatar(msg.senderName?[0] ?? '?', conv.themeColor),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!msg.isMe && conv.isGroup && msg.senderName != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4, left: 4),
                    child: Text(msg.senderName!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ),
                GestureDetector(
                  onLongPress: () => _showMessageMenu(context, msg),
                  child: CustomPaint(
                    painter: BubblePainter(color: msg.isMe ? const Color(0xFF009BFF) : Colors.white, isMe: msg.isMe),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: _buildMessageText(msg),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (msg.isMe) _avatar('我', Colors.blueGrey),
        ],
      ),
    );
  }

  Widget _buildMessageText(Message msg) {
    final text = msg.text;
    final regex = RegExp(r'@(\S+)');
    if (!regex.hasMatch(text)) {
      return Text(text, style: TextStyle(color: msg.isMe ? Colors.white : Colors.black87, fontSize: 16));
    }
    final spans = <InlineSpan>[];
    int lastEnd = 0;
    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      spans.add(TextSpan(text: match.group(0), style: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.w600)));
      lastEnd = match.end;
    }
    if (lastEnd < text.length) spans.add(TextSpan(text: text.substring(lastEnd)));
    return RichText(text: TextSpan(style: TextStyle(color: msg.isMe ? Colors.white : Colors.black87, fontSize: 16), children: spans));
  }

  void _showMessageMenu(BuildContext context, Message msg) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.copy), title: const Text('复制'), onTap: () { Clipboard.setData(ClipboardData(text: msg.text)); Navigator.pop(context); }),
            ListTile(leading: const Icon(Icons.forward), title: const Text('转发'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.star_outline), title: const Text('收藏'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.auto_awesome_outlined), title: const Text('织入记忆'), onTap: () => Navigator.pop(context)),
          ],
        ),
      ),
    );
  }

  Widget _avatar(String label, Color color) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ),
    );
  }
}
