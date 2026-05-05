import 'package:flutter/material.dart';
import '../models/feed_post.dart';
import '../agent/agent_suggestion.dart';

class QZoneZhiyouHintBar extends StatelessWidget {
  final FeedPost post;
  final AgentSuggestion suggestion;
  final VoidCallback onRemember;
  final VoidCallback onDismiss;
  final VoidCallback? onReply;
  final VoidCallback? onLater;
  final bool isSaved;
  final int savedCount;
  final VoidCallback? onViewSaved;

  const QZoneZhiyouHintBar({
    super.key,
    required this.post,
    required this.suggestion,
    required this.onRemember,
    required this.onDismiss,
    this.onReply,
    this.onLater,
    this.isSaved = false,
    this.savedCount = 0,
    this.onViewSaved,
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
          Icon(
            isSaved ? Icons.check_circle : Icons.auto_awesome_outlined,
            size: 18,
            color: isSaved ? const Color(0xFF22C55E) : const Color(0xFF0099FF),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isSaved ? '已记下 $savedCount 条' : '这条动态有几件事可以记下',
              style: const TextStyle(fontSize: 13, color: Color(0xFF444444)),
            ),
          ),
          if (isSaved) _HintAction(label: '查看', onTap: onViewSaved ?? () {}),
          if (!isSaved) _HintAction(label: '记一下', onTap: onRemember),
          const SizedBox(width: 4),
          if (isSaved)
            const Icon(Icons.chevron_right, size: 18, color: Colors.grey)
          else
            GestureDetector(
              key: ValueKey('qzone_hint_close_${post.id}'),
              onTap: onDismiss,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F2FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 16, color: Colors.grey),
              ),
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
