import 'package:flutter/material.dart';
import '../models/feed_post.dart';
import '../agent/agent_suggestion.dart';

class QZoneZhiyouHintBar extends StatelessWidget {
  final FeedPost post;
  final AgentSuggestion suggestion;
  final VoidCallback onRemember;
  final VoidCallback onReply;
  final VoidCallback onLater;
  final VoidCallback onDismiss;

  const QZoneZhiyouHintBar({
    super.key,
    required this.post,
    required this.suggestion,
    required this.onRemember,
    required this.onReply,
    required this.onLater,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ValueKey('qzone_zhiyou_hint_${post.id}'),
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF), // 浅蓝灰背景
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome_outlined,
            size: 16,
            color: Color(0xFF0099FF),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              suggestion.narration,
              style: const TextStyle(fontSize: 13, color: Color(0xFF444444)),
            ),
          ),
          _HintAction(label: '记一下', onTap: onRemember),
          _HintAction(label: '帮我回', onTap: onReply),
          _HintAction(label: '稍后', onTap: onLater),
          _HintAction(label: '忽略', onTap: onDismiss),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onDismiss,
            child: const Icon(Icons.close, size: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class _HintAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _HintAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF0099FF),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
