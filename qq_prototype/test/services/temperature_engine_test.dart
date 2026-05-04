import 'package:flutter_test/flutter_test.dart';
import 'package:qq_prototype/models/social_memory.dart';
import 'package:qq_prototype/models/relationship.dart';
import 'package:qq_prototype/services/temperature_engine.dart';

void main() {
  late TemperatureEngine engine;

  setUp(() {
    engine = TemperatureEngine();
  });

  // 辅助方法：创建已织入的记忆
  SocialMemory woven(
    String id,
    String friendId,
    MemoryType type,
    String title,
  ) {
    return SocialMemory(
      id: id,
      friendId: friendId,
      type: type,
      title: title,
      detail: '',
      sourceText: '',
      createdAt: DateTime.now(),
      affectsTemperature: true,
      status: MemoryStatus.woven,
      visibility: MemoryVisibility.private,
    );
  }

  group('buildProfile', () {
    test('小陈温度为 61，状态为 birthdaySoon', () {
      final memories = [
        woven('m1', 'c1', MemoryType.birthday, '小陈生日'), // +6
        woven('m2', 'c1', MemoryType.topic, 'AIGC 比赛'), // +5
        woven('m3', 'c1', MemoryType.event, '正在赶比赛的近况'), // 生日关怀上下文，不额外升温
      ];
      // 基础 50 + 6(birthday) + 5(topic) = 61
      final profile = engine.buildProfile(friendId: 'c1', memories: memories);
      expect(profile.temperature, 61);
      expect(profile.status, RelationshipStatus.birthdaySoon);
      expect(profile.changeReasons, isNotEmpty);
    });

    test('阿杰温度为 48，状态为 longUnseen', () {
      final memories = [
        SocialMemory(
          id: 'm4',
          friendId: 'c4',
          type: MemoryType.status,
          title: '21天未联系',
          detail: '',
          sourceText: '',
          createdAt: DateTime.now(),
          affectsTemperature: true,
          status: MemoryStatus.woven,
          visibility: MemoryVisibility.private,
        ), // -7
        woven('m4_topic', 'c4', MemoryType.topic, '游戏更新'), // +5
      ];
      // 基础 50 - 7 + 5 = 48
      final profile = engine.buildProfile(friendId: 'c4', memories: memories);
      expect(profile.temperature, 48);
      expect(profile.status, RelationshipStatus.longUnseen);
    });

    test('小雨温度为 66，状态为 lightCare', () {
      final memories = [
        woven('m5', 'c2', MemoryType.dynamic, '低能量动态'), // +7 (crush)
        woven('m5_status', 'c2', MemoryType.status, '互动变多'), // +4
        woven('m5_topic', 'c2', MemoryType.topic, '音乐'), // +5
      ];
      // 基础 50 + 7 + 4 + 5 = 66
      final profile = engine.buildProfile(friendId: 'c2', memories: memories);
      expect(profile.temperature, 66);
      expect(profile.status, RelationshipStatus.lightCare);
    });

    test('小林温度为 72，状态为 collaborationSmooth', () {
      final memories = [
        woven('m6', 'c3', MemoryType.promise, 'PPT 初稿周五同步'), // +12
        woven('m6_event', 'c3', MemoryType.event, 'PPT 初稿周五同步'), // +5
        woven('m6_topic', 'c3', MemoryType.topic, '答辩'), // +5
      ];
      // 基础 50 + 12 + 5 + 5 = 72
      final profile = engine.buildProfile(friendId: 'c3', memories: memories);
      expect(profile.temperature, 72);
      expect(profile.status, RelationshipStatus.collaborationSmooth);
    });

    test('所有温度都在 0..100', () {
      for (final fid in ['c1', 'c2', 'c3', 'c4']) {
        final profile = engine.buildProfile(friendId: fid, memories: []);
        expect(profile.temperature, inInclusiveRange(0, 100));
      }
    });

    test('未知好友返回默认画像', () {
      final profile = engine.buildProfile(friendId: 'unknown', memories: []);
      expect(profile.temperature, 50);
      expect(profile.status, RelationshipStatus.stable);
    });
  });
}
