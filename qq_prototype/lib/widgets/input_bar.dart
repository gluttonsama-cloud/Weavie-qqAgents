import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/contact.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../state/app_state.dart';

class InputBar extends StatefulWidget {
  final Conversation conv;
  final VoidCallback onSend;
  final VoidCallback onZhiyouPressed;

  const InputBar({
    super.key,
    required this.conv,
    required this.onSend,
    required this.onZhiyouPressed,
  });

  @override
  State<InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<InputBar> {
  final _controller = TextEditingController();
  bool _showActions = false;
  bool _showMentionPicker = false;

  void _send() {
    if (_controller.text.trim().isEmpty) return;
    context.read<AppState>().addMessage(
      widget.conv.id,
      Message(text: _controller.text, isMe: true),
    );
    _controller.clear();
    widget.onSend();
  }

  void _insertMention(Contact c) {
    final text = _controller.text;
    final lastAt = text.lastIndexOf('@');
    _controller.text = '${text.substring(0, lastAt)}@${c.name} ';
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
    setState(() => _showMentionPicker = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_showMentionPicker && widget.conv.isGroup) _buildMentionPicker(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          decoration: const BoxDecoration(
            color: Color(0xFFF7F8FA),
            border: Border(
              top: BorderSide(color: Color(0xFFE5E5E5), width: 0.5),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.mic_none, color: Colors.black87),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFE8E8E8)),
                  ),
                  child: TextField(
                    controller: _controller,
                    onSubmitted: (_) => _send(),
                    onChanged: (text) {
                      if (widget.conv.isGroup && text.endsWith('@')) {
                        setState(() => _showMentionPicker = true);
                      } else if (_showMentionPicker) {
                        setState(() => _showMentionPicker = false);
                      }
                    },
                    decoration: const InputDecoration(
                      hintText: '写消息...',
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ),
              Tooltip(
                message: '织友',
                child: IconButton(
                  onPressed: widget.onZhiyouPressed,
                  icon: const Icon(
                    Icons.auto_awesome,
                    color: Color(0xFF0099FF),
                  ),
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.emoji_emotions_outlined,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _showActions = !_showActions),
                icon: Icon(
                  _showActions
                      ? Icons.cancel_outlined
                      : Icons.add_circle_outline,
                  color: const Color(0xFF0099FF),
                  size: 28,
                ),
              ),
            ],
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: _showActions ? 220 : 0,
          color: const Color(0xFFF7F8FA),
          child: _showActions
              ? GridView.count(
                  crossAxisCount: 4,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _act(Icons.image_outlined, '照片'),
                    _act(Icons.videocam_outlined, '拍摄'),
                    _act(Icons.phone_enabled_outlined, '语音通话'),
                    _act(Icons.videocam_rounded, '视频通话'),
                    _act(Icons.location_on_outlined, '位置'),
                    _act(Icons.folder_open_outlined, '文件'),
                    _act(Icons.card_giftcard, '红包'),
                    _act(Icons.swap_horiz, '转账'),
                  ],
                )
              : null,
        ),
      ],
    );
  }

  Widget _buildMentionPicker() {
    final members = widget.conv.groupInfo!.members;
    return Container(
      height: 120,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(10),
        children: members
            .map(
              (c) => GestureDetector(
                onTap: () => _insertMention(c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundColor: c.themeColor,
                        child: Text(
                          c.avatarLetter,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(c.name, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _act(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 28, color: Colors.black87),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
