import 'dart:math' as math;
import 'package:flutter/material.dart';

class StarMapPersonNode {
  final String friendId;
  final String name;
  final String avatarLetter;
  final Color color;
  final String status;
  final double x;
  final double y;
  final bool highlighted;

  const StarMapPersonNode({
    required this.friendId,
    required this.name,
    required this.avatarLetter,
    required this.color,
    required this.status,
    required this.x,
    required this.y,
    this.highlighted = false,
  });
}

class StarMapCanvas extends StatefulWidget {
  final List<StarMapPersonNode> nodes;
  final ValueChanged<String> onNodeTap;
  final VoidCallback? onCenterTap;
  final bool isExpanded;

  const StarMapCanvas({
    super.key,
    required this.nodes,
    required this.onNodeTap,
    this.onCenterTap,
    this.isExpanded = true,
  });

  @override
  State<StarMapCanvas> createState() => _StarMapCanvasState();
}

class _StarMapCanvasState extends State<StarMapCanvas> with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _breathController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    if (widget.isExpanded) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(StarMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded && !oldWidget.isExpanded) {
      _controller.forward(from: 0);
    } else if (!widget.isExpanded && oldWidget.isExpanded) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final center = Offset(size.width / 2, size.height * 0.52);

          return AnimatedBuilder(
            animation: Listenable.merge([_controller, _breathController]),
            builder: (context, child) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Background Orbits and Energy Lines
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _StarMapPainter(
                        nodes: widget.isExpanded ? widget.nodes : const [],
                        animationValue: _breathController.value,
                      ),
                    ),
                  ),

                  // 2. Center "Me" Node
                  Positioned(
                    left: center.dx - 48,
                    top: center.dy - 58,
                    child: _CenterNode(
                      onTap: widget.onCenterTap,
                      breathValue: _breathController.value,
                    ),
                  ),

                  // 3. Staggered Person Nodes
                  if (widget.isExpanded)
                    ...widget.nodes.asMap().entries.map((entry) {
                      final index = entry.key;
                      final node = entry.value;
                      final start = (index / widget.nodes.length) * 0.4;
                      final end = math.min(start + 0.5, 1.0);
                      final animation = CurvedAnimation(
                        parent: _controller,
                        curve: Interval(start, end, curve: Curves.easeOutBack),
                      );

                      return Positioned(
                        left: node.x * size.width - 40,
                        top: node.y * size.height - 44,
                        child: FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: animation,
                            child: _PersonNodeButton(
                              node: node,
                              onTap: () => widget.onNodeTap(node.friendId),
                              breathValue: _breathController.value,
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          );
        },
      );
  }
}

class _CenterNode extends StatelessWidget {
  final VoidCallback? onTap;
  final double breathValue;
  const _CenterNode({this.onTap, this.breathValue = 0});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _StellarNode(
        color: const Color(0xFFBCD5FF),
        size: 96,
        highlighted: true,
        breathValue: breathValue,
        child: const Center(
          child: CircleAvatar(
            radius: 34,
            backgroundColor: Color(0xFFEAF3FF),
            child: Text(
              '我',
              style: TextStyle(
                color: Color(0xFF10285F),
                fontWeight: FontWeight.w800,
                fontSize: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StellarNode extends StatelessWidget {
  final Color color;
  final double size;
  final bool highlighted;
  final double breathValue;
  final Widget? child;

  const _StellarNode({
    required this.color,
    required this.size,
    this.highlighted = false,
    this.breathValue = 0,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StellarNodePainter(
        color: color,
        highlighted: highlighted,
        breathValue: breathValue,
      ),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _StellarNodePainter extends CustomPainter {
  final Color color;
  final bool highlighted;
  final double breathValue;

  _StellarNodePainter({
    required this.color,
    required this.highlighted,
    this.breathValue = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2.8;

    final farGlowPaint = Paint()
      ..color = color.withValues(alpha: highlighted ? 0.12 : 0.06)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(center, radius * (highlighted ? 2.2 : 1.8), farGlowPaint);

    final midGlowPaint = Paint()
      ..color = color.withValues(alpha: highlighted ? 0.25 : 0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(center, radius * (highlighted ? 1.5 : 1.3), midGlowPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = color.withValues(alpha: highlighted ? 0.45 : 0.2);
    canvas.drawCircle(center, radius * (highlighted ? 1.12 : 1.08), ringPaint);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = highlighted ? 2.5 : 1.8
      ..color = highlighted ? color.withValues(alpha: 0.9) : const Color(0xFFE5EBF7);
    canvas.drawCircle(center, radius, borderPaint);

    final basePaint = Paint()..color = Colors.white;
    canvas.drawCircle(center, radius - 0.5, basePaint);
  }

  @override
  bool shouldRepaint(covariant _StellarNodePainter oldDelegate) => true;
}

class _PersonNodeButton extends StatelessWidget {
  final StarMapPersonNode node;
  final VoidCallback onTap;
  final double breathValue;

  const _PersonNodeButton({
    required this.node,
    required this.onTap,
    this.breathValue = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ValueKey('star_node_${node.friendId}'),
      onTap: onTap,
      child: SizedBox(
        width: 92,
        child: Column(
          children: [
            _StellarNode(
              color: node.color,
              size: node.highlighted ? 70 : 58,
              highlighted: node.highlighted,
              breathValue: breathValue,
              child: CircleAvatar(
                radius: node.highlighted ? 27 : 23,
                backgroundColor: node.color,
                child: Text(
                  node.avatarLetter,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              node.name,
              style: const TextStyle(
                color: Color(0xFF273A67),
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    color: node.status.contains('℃')
                        ? const Color(0xFF7B8DFF)
                        : _statusColor(node.status),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  node.status,
                  style: TextStyle(
                    color: const Color(0xFF7A869F),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    if (status.contains('DDL')) return const Color(0xFFFF5252);
    if (status.contains('生日') || status.contains('任务')) {
      return const Color(0xFFFF8A00);
    }
    if (status.contains('提醒')) return const Color(0xFFDE8A17);
    return const Color(0xFF2676FF);
  }
}

class _StarMapPainter extends CustomPainter {
  final List<StarMapPersonNode> nodes;
  final double animationValue;

  _StarMapPainter({required this.nodes, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.52);

    // Ambient Stars
    _drawAmbientStars(canvas, size);

    // 2. Energy Lines (Curves + Particles)
    for (final node in nodes) {
      final nodeCenter = Offset(node.x * size.width, node.y * size.height);
      final delta = nodeCenter - center;
      final dist = delta.distance;
      final midPoint = center + delta * 0.5;
      final normal = Offset(-delta.dy, delta.dx) / dist;

      final curveIntensity = 0.12 * (node.x > 0.5 ? 1 : -1);
      final controlPoint = midPoint + normal * (dist * curveIntensity);

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo(
          controlPoint.dx,
          controlPoint.dy,
          nodeCenter.dx,
          nodeCenter.dy,
        );

      final curvePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = node.highlighted ? 1.8 : 1.2
        ..color = node.color.withValues(alpha: node.highlighted ? 0.45 : 0.25);
      canvas.drawPath(path, curvePaint);

      _drawFlowParticles(canvas, path, node.color, node.highlighted);
    }
  }

  void _drawAmbientStars(Canvas canvas, Size size) {
    final random = math.Random(555);
    
    // Sparkling Diamonds (Four-pointed stars) - Clean version
    for (int i = 0; i < 65; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      
      final individualPhase = random.nextDouble() * 2 * math.pi;
      final twinkle = 0.3 + 0.7 * ((math.sin(animationValue * 3.5 * math.pi + individualPhase) + 1) / 2);
      
      // Hero stars are larger
      final isHero = i < 8;
      final sizeFactor = (isHero ? 2.5 : 1.2) + random.nextDouble() * 2.0;
      final alpha = (0.2 + random.nextDouble() * 0.6) * twinkle;
      
      final color = random.nextBool() ? Colors.white : const Color(0xFFA6BCFF);
      
      // Draw Sparkling Cross (No glow)
      final sparklePaint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.fill;
      
      final path = Path();
      final halfSize = sizeFactor * (0.8 + 0.2 * twinkle);
      
      path.moveTo(x, y - halfSize * 2.5); // Top
      path.quadraticBezierTo(x, y, x + halfSize * 2.5, y); // Right
      path.quadraticBezierTo(x, y, x, y + halfSize * 2.5); // Bottom
      path.quadraticBezierTo(x, y, x - halfSize * 2.5, y); // Left
      path.quadraticBezierTo(x, y, x, y - halfSize * 2.5); // Back to top
      
      canvas.drawPath(path, sparklePaint);
    }
  }

  void _drawFlowParticles(Canvas canvas, Path path, Color color, bool highlighted) {
    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      final totalLen = metric.length;
      for (int i = 0; i < 2; i++) {
        final progress = (animationValue + i * 0.5) % 1.0;
        final tangent = metric.getTangentForOffset(totalLen * progress);
        if (tangent != null) {
          final pos = tangent.position;
          final particlePaint = Paint()
            ..color = Colors.white.withValues(alpha: highlighted ? 0.9 : 0.7);
          canvas.drawCircle(pos, highlighted ? 2.5 : 1.8, particlePaint);

          final particleGlow = Paint()
            ..color = color.withValues(alpha: highlighted ? 0.6 : 0.4)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
          canvas.drawCircle(pos, highlighted ? 7 : 5, particleGlow);
        }
      }
    }
  }


  @override
  bool shouldRepaint(covariant _StarMapPainter oldDelegate) => true;
}
