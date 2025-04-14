import 'package:flutter/material.dart';
import 'dart:math';

class GridLinePainter extends CustomPainter {
  final List<int> horizontalLines;
  final List<int> verticalLines;
  final double animationValue;
  final double gridSpacing;
  final double maxWidth;
  final double maxHeight;

  GridLinePainter({
    required this.horizontalLines,
    required this.verticalLines,
    required this.animationValue,
    required this.gridSpacing,
    required this.maxWidth,
    required this.maxHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;

    LinearGradient _createSmoothGradient(double animationValue) {
      const int numColorStops = 10;
      List<Color> colors = [];
      List<double> stops = [];

      for (int i = 0; i <= numColorStops; i++) {
        double t = i / numColorStops;
        double sinValue = sin((animationValue + t) * 2 * pi);
        double normalizedSinValue = (sinValue + 1) / 2;
        Color color =
            Color.lerp(
              Colors.blue.withOpacity(0.4),
              const Color.fromRGBO(239, 154, 154, 1).withOpacity(0.2),
              normalizedSinValue,
            )!;
        colors.add(color);
        stops.add(t);
      }
      return LinearGradient(
        colors: colors,
        stops: stops,
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
    }

    for (final lineIndex in horizontalLines) {
      final y = lineIndex * gridSpacing;
      final gradient = _createSmoothGradient(animationValue);
      paint.shader = gradient.createShader(Rect.fromLTRB(0, y, maxWidth, y));
      canvas.drawLine(Offset(0, y), Offset(maxWidth, y), paint);
    }

    // for (final lineIndex in verticalLines) {
    //   final x = lineIndex * gridSpacing;
    //   final gradient = _createSmoothGradient(animationValue);
    //   paint.shader = gradient.createShader(Rect.fromLTRB(x, 0, x, maxHeight));
    //   canvas.drawLine(Offset(x, 0), Offset(x, maxHeight), paint);
    // }
  }

  @override
  bool shouldRepaint(covariant GridLinePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.horizontalLines != horizontalLines ||
        oldDelegate.verticalLines != verticalLines;
  }
}
