import '../models/action_guide.dart';
import '../models/conversation.dart';
import '../models/detected_signal.dart';
import '../models/qzone_dynamic.dart';

class SignalDetector {
  List<DetectedSignal> detectForConversation(Conversation conversation) {
    final signals = <DetectedSignal>[];
    final friendId = conversation.contact?.id ?? '';
    final friendName = conversation.contact?.name ?? '';
    final otherTexts = conversation.messages
        .where((message) => !message.isMe)
        .map((message) => message.text)
        .toList();
    final allText = otherTexts.join(' ');

    if (allText.contains('生日')) {
      final timePart = _extractBirthdayTime(allText);
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_birthday',
          friendId: friendId,
          source: SignalSource.chat,
          type: SignalType.birthday,
          summary: '$friendName生日${timePart.isNotEmpty ? '：$timePart' : ''}',
          evidenceSnippet: otherTexts.firstWhere(
            (text) => text.contains('生日'),
            orElse: () => '',
          ),
          sensitivity: SensitivityLevel.low,
          confidence: 0.95,
          suggestedScenario: ActionScenario.birthdayCare,
        ),
      );
    }

    if (allText.contains('AIGC')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_topic_aigc',
          friendId: friendId,
          source: SignalSource.chat,
          type: SignalType.topic,
          summary: '共同话题：AIGC 比赛',
          evidenceSnippet: otherTexts.firstWhere(
            (text) => text.contains('AIGC'),
            orElse: () => '',
          ),
          sensitivity: SensitivityLevel.low,
          confidence: 0.85,
        ),
      );
    }

    if (allText.contains('赶') && allText.contains('比赛')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_event_rush',
          friendId: friendId,
          source: SignalSource.chat,
          type: SignalType.event,
          summary: '近期状态：正在赶比赛',
          evidenceSnippet: otherTexts.firstWhere(
            (text) => text.contains('赶'),
            orElse: () => '',
          ),
          sensitivity: SensitivityLevel.low,
          confidence: 0.80,
        ),
      );
    }

    if (allText.contains('实验报告') &&
        (allText.contains('周五') || allText.contains('截止'))) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_course_report',
          friendId: friendId,
          source: SignalSource.chat,
          type: SignalType.project,
          summary: '课程事项：数据结构实验报告周五截止',
          evidenceSnippet: otherTexts.firstWhere(
            (text) => text.contains('实验报告'),
            orElse: () => '',
          ),
          sensitivity: SensitivityLevel.low,
          confidence: 0.86,
          suggestedScenario: ActionScenario.projectSync,
        ),
      );
    }

    if (conversation.messages.isNotEmpty) {
      final lastMessage = conversation.messages.last;
      final daysSince = DateTime.now().difference(lastMessage.timestamp).inDays;
      if (daysSince >= 14) {
        signals.add(
          DetectedSignal(
            id: 'sig_${friendId}_reconnect',
            friendId: friendId,
            source: SignalSource.chat,
            type: SignalType.reconnect,
            summary: '已经 $daysSince 天没有联系了',
            evidenceSnippet: lastMessage.text,
            sensitivity: SensitivityLevel.low,
            confidence: 0.90,
            suggestedScenario: ActionScenario.reconnect,
          ),
        );
      }
    }

    return signals;
  }

  List<DetectedSignal> detectForDynamic(QzoneDynamic dynamic) {
    final signals = <DetectedSignal>[];
    final content = dynamic.content;
    final friendId = dynamic.friendId;
    final friendName = dynamic.friendName;

    if (content.contains('累') || content.contains('不想说话')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_emotion_low',
          friendId: friendId,
          source: SignalSource.dynamic,
          type: SignalType.emotion,
          summary: '$friendName刚发了低能量动态',
          evidenceSnippet: content,
          sensitivity: SensitivityLevel.medium,
          confidence: 0.88,
          suggestedScenario: ActionScenario.lightCare,
        ),
      );
    }

    if (content.contains('PPT') ||
        content.contains('周五') ||
        content.contains('同步')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_project',
          friendId: friendId,
          source: SignalSource.dynamic,
          type: SignalType.project,
          summary: '项目事项：答辩 PPT 初稿周五前同步',
          evidenceSnippet: content,
          sensitivity: SensitivityLevel.low,
          confidence: 0.85,
          suggestedScenario: ActionScenario.projectSync,
        ),
      );
    }

    if (content.contains('AIGC') && content.contains('ddl')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_event_ddl',
          friendId: friendId,
          source: SignalSource.dynamic,
          type: SignalType.event,
          summary: 'AIGC 比赛 ddl 将近',
          evidenceSnippet: content,
          sensitivity: SensitivityLevel.low,
          confidence: 0.82,
        ),
      );
    }

    if (content.contains('报上') &&
        content.contains('AIGC') &&
        content.contains('比赛')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_event_aigc_signup',
          friendId: friendId,
          source: SignalSource.dynamic,
          type: SignalType.event,
          summary: '报名了 AIGC 比赛',
          evidenceSnippet: content,
          sensitivity: SensitivityLevel.low,
          confidence: 0.92,
        ),
      );
    }

    if (content.contains('熬夜赶作品') || content.contains('赶作品')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_status_work_rush',
          friendId: friendId,
          source: SignalSource.dynamic,
          type: SignalType.status,
          summary: '这个月要赶作品',
          evidenceSnippet: content,
          sensitivity: SensitivityLevel.low,
          confidence: 0.88,
        ),
      );
    }

    if (content.contains('想去上海')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_event_shanghai_plan',
          friendId: friendId,
          source: SignalSource.dynamic,
          type: SignalType.project,
          summary: '比赛结束后想去上海',
          evidenceSnippet: content,
          sensitivity: SensitivityLevel.low,
          confidence: 0.84,
        ),
      );
    }

    if (content.contains('抹茶拿铁')) {
      signals.add(
        DetectedSignal(
          id: 'sig_${friendId}_topic_matcha_latte',
          friendId: friendId,
          source: SignalSource.dynamic,
          type: SignalType.topic,
          summary: '喜欢抹茶拿铁',
          evidenceSnippet: content,
          sensitivity: SensitivityLevel.low,
          confidence: 0.90,
        ),
      );
    }

    return signals;
  }

  String _extractBirthdayTime(String text) {
    for (final value in ['下周三', '周六', '今天', '明天', '下周']) {
      if (text.contains(value)) return value;
    }
    return '';
  }
}
