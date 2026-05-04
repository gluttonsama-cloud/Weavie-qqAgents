import 'package:flutter/material.dart';

class BubblePainter extends CustomPainter {
  final Color color;
  final bool isMe;

  BubblePainter({required this.color, required this.isMe});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(16),
    );
    canvas.drawRRect(rrect, paint);

    if (isMe) {
      path.moveTo(size.width, 14);
      path.lineTo(size.width + 8, 19);
      path.lineTo(size.width, 24);
    } else {
      path.moveTo(0, 14);
      path.lineTo(-8, 19);
      path.lineTo(0, 24);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
