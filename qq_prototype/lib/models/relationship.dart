import 'social_memory.dart';
import 'action_guide.dart';

enum RelationshipType { friend, crush, classmate, projectMate, teacher, family }
enum RelationshipStatus {
  birthdaySoon,
  longUnseen,
  lightCare,
  stable,
  collaborationSmooth,
  cared,
}

class TemperatureBreakdown {
  final int interaction;
  final int importantMemory;
  final int sharedTopic;
  final int activeCare;
  final int feedback;

  TemperatureBreakdown({
    required this.interaction,
    required this.importantMemory,
    required this.sharedTopic,
    required this.activeCare,
    required this.feedback,
  });
}

class RelationshipProfile {
  final String friendId;
  final String friendName;
  final List<RelationshipType> types;
  final int temperature;
  final RelationshipStatus status;
  final TemperatureBreakdown breakdown;
  final List<String> changeReasons;
  final List<SocialMemory> recentMemories;
  final ActionScenario? recommendedScenario;
  final String recommendedAction;

  RelationshipProfile({
    required this.friendId,
    required this.friendName,
    required this.types,
    required this.temperature,
    required this.status,
    required this.breakdown,
    required this.changeReasons,
    required this.recentMemories,
    this.recommendedScenario,
    required this.recommendedAction,
  });
}
