import 'dart:math';
import '../models/social_memory.dart';
import '../models/relationship.dart';
import '../models/action_guide.dart';

/// 关系建模层：根据社交记忆计算关系温度和生成关系画像。
class TemperatureEngine {
  static const _friendProfiles = {
    'c1': _FriendMeta('小陈', [RelationshipType.friend], 50),
    'c2': _FriendMeta('小雨', [
      RelationshipType.crush,
      RelationshipType.friend,
    ], 50),
    'c3': _FriendMeta('小林', [
      RelationshipType.projectMate,
      RelationshipType.classmate,
    ], 50),
    'c4': _FriendMeta('阿杰', [RelationshipType.friend], 50),
  };

  RelationshipProfile buildProfile({
    required String friendId,
    required List<SocialMemory> memories,
  }) {
    final meta = _friendProfiles[friendId];
    if (meta == null) return _defaultProfile(friendId);

    final active = memories
        .where(
          (m) =>
              m.friendId == friendId &&
              m.affectsTemperature &&
              m.status == MemoryStatus.woven,
        )
        .toList();

    int interaction = 0,
        importantMem = 0,
        sharedTopic = 0,
        activeCare = 0,
        feedback = 0;
    final reasons = <String>[];
    bool longUnseen = false;

    for (final mem in active) {
      switch (mem.type) {
        case MemoryType.birthday:
          importantMem += 6;
          reasons.add('记录了${meta.name}生日');
        case MemoryType.topic:
        case MemoryType.preference:
          sharedTopic += 5;
          reasons.add('你们最近聊过${mem.title}');
        case MemoryType.status:
          if (mem.title.contains('未联系')) break; // 久未联系在后续单独处理
          interaction += 4;
          reasons.add('对方表达了${mem.title}');
        case MemoryType.event:
          if (mem.title.contains('PPT') || mem.title.contains('同步')) {
            interaction += 5;
          }
          reasons.add('对方表达了${mem.title}');
        case MemoryType.dynamic:
          activeCare += meta.types.contains(RelationshipType.crush) ? 7 : 3;
          reasons.add('关注了${meta.name}的动态');
        case MemoryType.promise:
          feedback += 12;
          reasons.add('有项目协作承诺');
      }
    }

    for (final mem in memories.where((m) => m.friendId == friendId)) {
      if (mem.type == MemoryType.status && mem.title.contains('未联系')) {
        interaction -= 7;
        longUnseen = true;
        reasons.add('已经较久没有联系');
      }
    }

    final breakdown = TemperatureBreakdown(
      interaction: interaction,
      importantMemory: importantMem,
      sharedTopic: sharedTopic,
      activeCare: activeCare,
      feedback: feedback,
    );

    final temp = max(
      0,
      min(
        100,
        meta.baseTemp +
            interaction +
            importantMem +
            sharedTopic +
            activeCare +
            feedback,
      ),
    );
    final hasBirthday = active.any((m) => m.type == MemoryType.birthday);

    RelationshipStatus status;
    if (hasBirthday) {
      status = RelationshipStatus.birthdaySoon;
    } else if (longUnseen) {
      status = RelationshipStatus.longUnseen;
    } else if (meta.types.contains(RelationshipType.projectMate) &&
        active.any((m) => m.type == MemoryType.promise)) {
      status = RelationshipStatus.collaborationSmooth;
    } else if (meta.types.contains(RelationshipType.crush)) {
      status = RelationshipStatus.lightCare;
    } else if (temp >= 70) {
      status = RelationshipStatus.cared;
    } else {
      status = RelationshipStatus.stable;
    }

    final scenario = _scenarioFor(status);
    final actionText = _actionTextFor(status, meta.name);

    return RelationshipProfile(
      friendId: friendId,
      friendName: meta.name,
      types: meta.types,
      temperature: temp,
      status: status,
      breakdown: breakdown,
      changeReasons: reasons,
      recentMemories: active,
      recommendedScenario: scenario,
      recommendedAction: actionText,
    );
  }

  ActionScenario? _scenarioFor(RelationshipStatus s) => switch (s) {
    RelationshipStatus.birthdaySoon => ActionScenario.birthdayCare,
    RelationshipStatus.longUnseen => ActionScenario.reconnect,
    RelationshipStatus.lightCare => ActionScenario.lightCare,
    RelationshipStatus.collaborationSmooth => ActionScenario.projectSync,
    _ => null,
  };

  String _actionTextFor(RelationshipStatus s, String name) => switch (s) {
    RelationshipStatus.birthdaySoon => '生日将近，可以送上祝福',
    RelationshipStatus.longUnseen => '久未照看，适合轻联系',
    RelationshipStatus.lightCare => '适合轻关心',
    RelationshipStatus.collaborationSmooth => '协作顺畅，可以同步进度',
    RelationshipStatus.cared => '这段关系被好好照看了一次',
    RelationshipStatus.stable => '关系稳定',
  };

  RelationshipProfile _defaultProfile(String id) => RelationshipProfile(
    friendId: id,
    friendName: id,
    types: [RelationshipType.friend],
    temperature: 50,
    status: RelationshipStatus.stable,
    breakdown: TemperatureBreakdown(
      interaction: 0,
      importantMemory: 0,
      sharedTopic: 0,
      activeCare: 0,
      feedback: 0,
    ),
    changeReasons: [],
    recentMemories: [],
    recommendedAction: '关系稳定',
  );
}

class _FriendMeta {
  final String name;
  final List<RelationshipType> types;
  final int baseTemp;
  const _FriendMeta(this.name, this.types, this.baseTemp);
}
