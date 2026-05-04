import '../models/action_guide.dart';
import '../models/detected_signal.dart';
import '../models/relationship.dart';

class ExplanationBuilder {
  String buildSignalExplanation(DetectedSignal signal) {
    return switch (signal.type) {
      SignalType.birthday => '${signal.summary}，这个日子值得记住。',
      SignalType.emotion => '${signal.summary}，适合轻轻关心一下，不需要追问太多。',
      SignalType.project => '${signal.summary}，可以同步一下进度。',
      SignalType.reconnect => '${signal.summary}，适合找个轻松的话题聊聊。',
      SignalType.topic => '${signal.summary}，可以作为聊天的切入点。',
      SignalType.event => '${signal.summary}，这些信息适合织入记忆。',
      SignalType.status => signal.summary,
    };
  }

  String buildTemperatureExplanation(RelationshipProfile profile) {
    final reasons = profile.changeReasons;
    if (reasons.isEmpty) {
      return '${profile.friendName}的关系温度目前是 ${profile.temperature} 度，状态稳定。';
    }

    final reasonText = reasons.join('，');
    final statusLabel = _statusLabel(profile.status);
    return '${profile.friendName}当前关系温度 ${profile.temperature} 度（$statusLabel），因为$reasonText。';
  }

  String buildActionExplanation(ActionScenario scenario) {
    return switch (scenario) {
      ActionScenario.birthdayCare => '生日是个特别的日子，一条轻松的祝福就很好。',
      ActionScenario.reconnect => '顺着上次的话题聊聊，自然又不刻意。',
      ActionScenario.lightCare => '对方可能需要一点温暖，但不要追问太多，轻轻关心就好。',
      ActionScenario.projectSync => '项目需要推进，适合主动同步一下进展。',
      ActionScenario.conflictSoften => '对话里出现误会时，先缓和语气会更稳妥。',
    };
  }

  String buildFullExplanation({
    required List<DetectedSignal> signals,
    required RelationshipProfile profile,
    ActionScenario? scenario,
  }) {
    final parts = <String>[
      for (final signal in signals) buildSignalExplanation(signal),
      if (profile.changeReasons.isNotEmpty) buildTemperatureExplanation(profile),
      if (scenario != null) buildActionExplanation(scenario),
    ];
    return parts.join('\n');
  }

  String _statusLabel(RelationshipStatus status) {
    return switch (status) {
      RelationshipStatus.birthdaySoon => '生日将近',
      RelationshipStatus.longUnseen => '久未照看',
      RelationshipStatus.lightCare => '适合轻关心',
      RelationshipStatus.stable => '关系稳定',
      RelationshipStatus.collaborationSmooth => '协作顺畅',
      RelationshipStatus.cared => '互动升温中',
    };
  }
}
