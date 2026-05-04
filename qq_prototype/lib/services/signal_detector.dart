import '../models/detected_signal.dart';
import '../models/action_guide.dart';
import '../models/conversation.dart';
import '../models/qzone_dynamic.dart';

/// 感知层：从聊天和动态中识别社交信号。
///
/// 输出候选信号 [DetectedSignal]，不直接写入记忆，不更新温度。
class SignalDetector {
  /// 从一段聊天会话中检测信号。
  List<DetectedSignal> detectForConversation(Conversation conversation) {
    final signals = <DetectedSignal>[];
    final friendId = conversation.contact?.id ?? '';
    final friendName = conversation.contact?.name ?? '';

    // 合并所有非自己发送的消息文本用于检测
    final otherTexts = conversation.messages
        .where((m) => !m.isMe)
        .map((m) => m.text)
        .toList();
    final allText = otherTexts.join(' ');

    // 规则：生日信号
    if (allText.contains('生日')) {
      // 尝试提取时间上下文
      String timePart = '';
      if (allText.contains('下周三')) {
        timePart = '下周三';
      } else if (allText.contains('下周')) {
        timePart = '下周';
      }
      signals.add(DetectedSignal(
        id: 'sig_${friendId}_birthday',
        friendId: friendId,
        source: SignalSource.chat,
        type: SignalType.birthday,
        summary: '$friendName生日${timePart.isNotEmpty ? "：$timePart" : ""}',
        evidenceSnippet: otherTexts.firstWhere(
          (t) => t.contains('生日'),
          orElse: () => '',
        ),
        sensitivity: SensitivityLevel.low,
        confidence: 0.95,
        suggestedScenario: ActionScenario.birthdayCare,
      ));
    }

    // 规则：共同话题 AIGC
    if (allText.contains('AIGC')) {
      signals.add(DetectedSignal(
        id: 'sig_${friendId}_topic_aigc',
        friendId: friendId,
        source: SignalSource.chat,
        type: SignalType.topic,
        summary: '共同话题：AIGC 比赛',
        evidenceSnippet: otherTexts.firstWhere(
          (t) => t.contains('AIGC'),
          orElse: () => '',
        ),
        sensitivity: SensitivityLevel.low,
        confidence: 0.85,
      ));
    }

    // 规则：赶比赛 -> 近期状态
    if (allText.contains('赶') && allText.contains('比赛')) {
      signals.add(DetectedSignal(
        id: 'sig_${friendId}_event_rush',
        friendId: friendId,
        source: SignalSource.chat,
        type: SignalType.event,
        summary: '近期状态：正在赶比赛',
        evidenceSnippet: otherTexts.firstWhere(
          (t) => t.contains('赶'),
          orElse: () => '',
        ),
        sensitivity: SensitivityLevel.low,
        confidence: 0.80,
      ));
    }

    // 规则：久未联系
    if (conversation.messages.isNotEmpty) {
      final lastMsg = conversation.messages.last;
      final daysSince = DateTime.now().difference(lastMsg.timestamp).inDays;
      if (daysSince >= 14) {
        signals.add(DetectedSignal(
          id: 'sig_${friendId}_reconnect',
          friendId: friendId,
          source: SignalSource.chat,
          type: SignalType.reconnect,
          summary: '已经 $daysSince 天没有联系了',
          evidenceSnippet: lastMsg.text,
          sensitivity: SensitivityLevel.low,
          confidence: 0.90,
          suggestedScenario: ActionScenario.reconnect,
        ));
      }
    }

    return signals;
  }

  /// 从一条动态中检测信号。
  List<DetectedSignal> detectForDynamic(QzoneDynamic dynamic) {
    final signals = <DetectedSignal>[];
    final content = dynamic.content;
    final friendId = dynamic.friendId;
    final friendName = dynamic.friendName;

    // 规则：低能量动态（累、不想说话）
    if (content.contains('累') || content.contains('不想说话')) {
      signals.add(DetectedSignal(
        id: 'sig_${friendId}_emotion_low',
        friendId: friendId,
        source: SignalSource.dynamic,
        type: SignalType.emotion,
        summary: '$friendName刚发了低能量动态',
        evidenceSnippet: content,
        sensitivity: SensitivityLevel.medium,
        confidence: 0.88,
        suggestedScenario: ActionScenario.lightCare,
      ));
    }

    // 规则：项目动态（PPT、周五、同步）
    if (content.contains('PPT') || content.contains('周五') || content.contains('同步')) {
      signals.add(DetectedSignal(
        id: 'sig_${friendId}_project',
        friendId: friendId,
        source: SignalSource.dynamic,
        type: SignalType.project,
        summary: '项目事项：答辩 PPT 初稿周五前同步',
        evidenceSnippet: content,
        sensitivity: SensitivityLevel.low,
        confidence: 0.85,
        suggestedScenario: ActionScenario.projectSync,
      ));
    }

    // 规则：AIGC + ddl
    if (content.contains('AIGC') && content.contains('ddl')) {
      signals.add(DetectedSignal(
        id: 'sig_${friendId}_event_ddl',
        friendId: friendId,
        source: SignalSource.dynamic,
        type: SignalType.event,
        summary: 'AIGC 比赛 ddl 将近',
        evidenceSnippet: content,
        sensitivity: SensitivityLevel.low,
        confidence: 0.82,
      ));
    }

    return signals;
  }
}
