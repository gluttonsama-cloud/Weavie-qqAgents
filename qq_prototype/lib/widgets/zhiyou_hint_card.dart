import 'package:flutter/material.dart';
import '../agent/agent_suggestion.dart';
import '../agent/zhiyou_agent_orchestrator.dart';

class ZhiyouHintCard extends StatelessWidget {
  final AgentSuggestion suggestion;
  final ZhiyouAgentOrchestrator orchestrator;
  final VoidCallback onDismiss;

  const ZhiyouHintCard({
    super.key,
    required this.suggestion,
    required this.orchestrator,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE8E8E8), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 头部：标题 + 关闭按钮
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 8, top: 12),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFF0099FF), size: 18),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    '织友发现了值得记住的朋友信息',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.close, color: Colors.grey, size: 18),
                  onPressed: onDismiss,
                ),
              ],
            ),
          ),
          
          // 内容区域：提取的信号
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              suggestion.surfaceText,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF666666),
                height: 1.5,
              ),
            ),
          ),
          
          // 底部操作区
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF7F8FA),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('编辑功能将在下一步开放'), duration: Duration(seconds: 1)),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF666666),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 32),
                  ),
                  child: const Text('修改', style: TextStyle(fontSize: 13)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    orchestrator.weaveSuggestion(suggestion.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('这段关系被好好照看了一次'), duration: Duration(seconds: 2)),
                    );
                    onDismiss();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0099FF),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    minimumSize: const Size(0, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('织入', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
