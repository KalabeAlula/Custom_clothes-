import 'package:flutter/material.dart';

class CustomTopHalfGrid extends StatelessWidget {
  const CustomTopHalfGrid({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: GridPainter(), child: Container());
  }
}

class GridPainter extends CustomPainter {
  final double gridSpacing = 100;
  final Paint _gridPaint =
      Paint()
        ..color = Colors.white.withOpacity(0.0)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final halfHeight = size.height;

    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, halfHeight), _gridPaint);
    }

    for (double y = 0; y <= halfHeight; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), _gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
