import 'dart:math' as math;

import '../models/star_map.dart';
import '../models/relationship.dart';
import '../models/social_memory.dart';

/// 星图构建服务：根据关系画像和记忆生成星图数据。
class StarMapBuilder {
  // MVP 固定坐标
  static const _positions = {
    'c1': (0.35, 0.35), // 小陈
    'c4': (0.72, 0.42), // 阿杰
    'c2': (0.45, 0.68), // 小雨
    'c3': (0.68, 0.72), // 小林
  };

  StarMapData build({
    required List<RelationshipProfile> profiles,
    required List<SocialMemory> memories,
  }) {
    final nodes = <StarNode>[];
    final edges = <StarEdge>[];

    // 为每个好友创建主节点
    for (final profile in profiles) {
      final pos = _positions[profile.friendId] ?? (0.5, 0.5);
      final brightness = profile.temperature / 100.0;
      final friendNode = StarNode(
        id: 'node_${profile.friendId}',
        label: profile.friendName,
        type: StarNodeType.friend,
        friendId: profile.friendId,
        x: pos.$1,
        y: pos.$2,
        size: 24 + brightness * 16,
        brightness: brightness,
      );
      nodes.add(friendNode);
    }

    // 为已织入记忆创建记忆节点
    final wovenMemories = memories
        .where((m) => m.status == MemoryStatus.woven)
        .toList();
    int memIndex = 0;
    for (final mem in wovenMemories) {
      final friendPos = _positions[mem.friendId] ?? (0.5, 0.5);
      // 记忆节点围绕好友节点散布
      final angle = (memIndex * 1.2) % 6.28;
      final radius = 0.08;
      final mx = (friendPos.$1 + radius * _cos(angle)).clamp(0.05, 0.95);
      final my = (friendPos.$2 + radius * _sin(angle)).clamp(0.05, 0.95);

      final nodeType = _memTypeToStarType(mem.type);
      final memNode = StarNode(
        id: 'mem_${mem.id}',
        label: mem.title,
        type: nodeType,
        friendId: mem.friendId,
        x: mx,
        y: my,
        size: 10,
        brightness: 0.7,
      );
      nodes.add(memNode);

      // 连线：记忆 -> 好友
      edges.add(
        StarEdge(
          fromNodeId: 'node_${mem.friendId}',
          toNodeId: 'mem_${mem.id}',
          strength: mem.affectsTemperature ? 0.8 : 0.4,
        ),
      );

      memIndex++;
    }

    return StarMapData(nodes: nodes, edges: edges);
  }

  StarNodeType _memTypeToStarType(MemoryType type) => switch (type) {
    MemoryType.birthday => StarNodeType.birthdayMemory,
    MemoryType.topic || MemoryType.preference => StarNodeType.topic,
    MemoryType.dynamic => StarNodeType.dynamic,
    MemoryType.event => StarNodeType.event,
    MemoryType.status => StarNodeType.status,
    MemoryType.promise => StarNodeType.event,
  };

  double _cos(double a) => math.cos(a);
  double _sin(double a) => math.sin(a);
}
