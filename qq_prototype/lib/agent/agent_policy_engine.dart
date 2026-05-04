import '../models/detected_signal.dart';
import '../models/relationship.dart';

enum SurfaceType { chatCard, dynamicCard, starMapToday, none }
enum ReminderStrength { silent, low, medium, high }

/// 策略决策结果：Agent 是否出现、在哪出现、提醒强度如何。
class AgentPolicyDecision {
  final bool shouldSurface;
  final SurfaceType surfaceType;
  final ReminderStrength strength;
  final bool requiresBoundaryQuestion;
  final String reason;

  AgentPolicyDecision({
    required this.shouldSurface,
    required this.surfaceType,
    required this.strength,
    required this.requiresBoundaryQuestion,
    required this.reason,
  });
}

/// 策略层：决定 Agent 是否出现、出现在哪里、提醒强度如何。
///
/// 页面禁止自行判断提醒强度，必须通过本引擎获取决策。
class AgentPolicyEngine {
  AgentPolicyDecision decide({
    required DetectedSignal signal,
    required RelationshipProfile profile,
  }) {
    switch (signal.type) {
      // 生日信号 -> 聊天卡片，低强度
      case SignalType.birthday:
        return AgentPolicyDecision(
          shouldSurface: true,
          surfaceType: signal.source == SignalSource.chat
              ? SurfaceType.chatCard
              : SurfaceType.dynamicCard,
          strength: ReminderStrength.low,
          requiresBoundaryQuestion: false,
          reason: '${profile.friendName}的生日快到了',
        );

      // 情绪信号 -> 动态卡片，中强度，需要克制文案
      case SignalType.emotion:
        final isCrush = profile.types.contains(RelationshipType.crush);
        return AgentPolicyDecision(
          shouldSurface: true,
          surfaceType: SurfaceType.dynamicCard,
          strength: ReminderStrength.medium,
          requiresBoundaryQuestion: isCrush,
          reason: '${profile.friendName}可能需要一点关心',
        );

      // 项目信号 -> 动态卡片，低强度
      case SignalType.project:
        return AgentPolicyDecision(
          shouldSurface: true,
          surfaceType: SurfaceType.dynamicCard,
          strength: ReminderStrength.low,
          requiresBoundaryQuestion: false,
          reason: '项目有新进展',
        );

      // 久未联系 -> 星图今日提醒，低强度
      case SignalType.reconnect:
        return AgentPolicyDecision(
          shouldSurface: true,
          surfaceType: SurfaceType.starMapToday,
          strength: ReminderStrength.low,
          requiresBoundaryQuestion: false,
          reason: '已经很久没联系${profile.friendName}了',
        );

      // 事件信号 -> 根据来源决定卡片类型
      case SignalType.event:
        return AgentPolicyDecision(
          shouldSurface: true,
          surfaceType: signal.source == SignalSource.chat
              ? SurfaceType.chatCard
              : SurfaceType.dynamicCard,
          strength: ReminderStrength.low,
          requiresBoundaryQuestion: false,
          reason: '有值得关注的动向',
        );

      // 纯话题 -> 不单独弹强提醒
      case SignalType.topic:
        return AgentPolicyDecision(
          shouldSurface: false,
          surfaceType: SurfaceType.none,
          strength: ReminderStrength.silent,
          requiresBoundaryQuestion: false,
          reason: '话题信号，暂不单独提醒',
        );

      // 近况状态
      case SignalType.status:
        return AgentPolicyDecision(
          shouldSurface: false,
          surfaceType: SurfaceType.none,
          strength: ReminderStrength.silent,
          requiresBoundaryQuestion: false,
          reason: '近况状态，作为上下文记录',
        );
    }
  }
}
