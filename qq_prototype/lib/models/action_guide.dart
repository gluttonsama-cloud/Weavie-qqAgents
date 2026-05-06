enum ActionScenario {
  birthdayCare,
  reconnect,
  lightCare,
  projectSync,
  conflictSoften,
}

enum ActionOptionDepth { direct, boundary, passive }

enum DraftAdjustment { natural, restrained, closer, shorter }

class ActionGuideContext {
  final String friendId;
  final String friendName;
  final ActionScenario scenario;
  final List<String> signals;
  final String relationshipTone;

  const ActionGuideContext({
    required this.friendId,
    required this.friendName,
    required this.scenario,
    this.signals = const [],
    this.relationshipTone = '',
  });
}

class ActionOption {
  final String id;
  final String label;
  final ActionOptionDepth depth;

  ActionOption({
    required this.id,
    required this.label,
    this.depth = ActionOptionDepth.direct,
  });

  bool get requiresBoundaryQuestion => depth == ActionOptionDepth.boundary;
}

class ActionGuidePlan {
  final String id;
  final String friendId;
  final ActionScenario scenario;
  final String title;
  final String question;
  final String context;
  final List<ActionOption> options;

  ActionGuidePlan({
    required this.id,
    required this.friendId,
    required this.scenario,
    required this.title,
    required this.question,
    required this.context,
    required this.options,
  });
}

class GeneratedMessage {
  final ActionScenario scenario;
  final String optionId;
  final String text;
  final List<String> tweaks;
  final List<String> adjustments;

  GeneratedMessage({
    required this.scenario,
    required this.optionId,
    required this.text,
    this.tweaks = const [],
    this.adjustments = const ['更自然', '更克制', '稍微靠近', '发送'],
  });
}

class ActionSelectionResult {
  final ActionOption option;
  final bool requiresBoundaryQuestion;
  final String? boundaryQuestion;
  final List<ActionOption> boundaryOptions;
  final GeneratedMessage? generatedMessage;

  ActionSelectionResult({
    required this.option,
    required this.requiresBoundaryQuestion,
    this.boundaryQuestion,
    this.boundaryOptions = const [],
    this.generatedMessage,
  });
}
