import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = const Color(0xFFF28C82)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    for (int i = 0; i < 20; i++) {
      final path = Path();

      double startY = size.height * 0.05 + (i * 30);
      path.moveTo(size.width, startY);

      path.quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.4 + (i * 10),
        size.width * 0.5,
        size.height * 0.3 + (i * 10),
      );

      path.quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.2 + (i * 40),
        0,
        size.height * 0.3 + (i * 10),
      );

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
