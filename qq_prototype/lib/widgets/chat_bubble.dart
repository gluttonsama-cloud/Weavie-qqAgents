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

    final bool isGroup = conv.isGroup;
    final String displayName = msg.isMe ? '我' : (msg.senderName ?? '朋友');
    
    return Padding(
      padding: EdgeInsets.zero, // 移除间距，由外部控制，方便高亮对齐
      child: Row(
        mainAxisAlignment: msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start, // 整体顶端对齐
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
                // 名字与头衔层：与头像顶端平齐
                if (isGroup || !msg.isMe) 
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!msg.isMe && isGroup) ...[
                          _tag('管理员', Colors.cyan),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          displayName,
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        if (msg.isMe && isGroup) ...[
                          const SizedBox(width: 4),
                          _tag('群主', Colors.orange),
                        ],
                      ],
                    ),
                  ),
                // 气泡层：自然位于名字下方，从而比头像低
                GestureDetector(
                  onLongPress: () => _showMessageMenu(context, msg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      CustomPaint(
                        painter: BubblePainter(
                          color: msg.isMe ? const Color(0xFF009BFF) : Colors.white, 
                          isMe: msg.isMe
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: _buildMessageText(msg),
                        ),
                      ),
                      if (msg.isMe)
                        const Padding(
                          padding: EdgeInsets.only(top: 2, right: 4),
                          child: Text(
                            '已读',
                            style: TextStyle(fontSize: 10, color: Color(0xFFBBBBBB)),
                          ),
                        ),
                    ],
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

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 0.5),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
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
