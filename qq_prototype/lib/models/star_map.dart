enum StarNodeType { friend, topic, birthdayMemory, dynamic, event, status }

class StarNode {
  final String id;
  final String label;
  final StarNodeType type;
  final String? friendId;
  final double x;
  final double y;
  final double size;
  final double brightness;

  StarNode({
    required this.id,
    required this.label,
    required this.type,
    this.friendId,
    required this.x,
    required this.y,
    required this.size,
    required this.brightness,
  });
}

class StarEdge {
  final String fromNodeId;
  final String toNodeId;
  final double strength;

  StarEdge({
    required this.fromNodeId,
    required this.toNodeId,
    required this.strength,
  });
}

class StarMapData {
  final List<StarNode> nodes;
  final List<StarEdge> edges;

  StarMapData({
    required this.nodes,
    required this.edges,
  });
}
