import 'dart:math';
import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  final Animation<double> animation;

  WavePainter({required this.animation}) : super(repaint: animation);

  // Configurable colors for the waves
  static const List<Color> _waveColors = [
    Color(0xFFF28C82), // Original
    Color(0xFFF28C82), // Blue
    Color(0xFFF28C82), // Green
    Color(0xFFF28C82), // Red
    Color(0xFFF28C82), // Purple
    Color(0xFFF28C82), // Cyan
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint =
        Paint()
          ..color = Colors.white.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    final carPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round;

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

      // Draw the road
      canvas.drawPath(path, roadPaint);

      // Draw the car
      final pathMetrics = path.computeMetrics();
      for (final metric in pathMetrics) {
        final length = metric.length;
        
        // Use a seeded random generator for stable randomness per line
        final random = Random(i);
        
        // Randomize size between 5% and 15%
        final sizeFactor = 0.05 + (random.nextDouble() * 0.10);
        final carSize = length * sizeFactor;
        
        // Randomize offset
        final offset = random.nextDouble();
        
        // Randomize direction (some go forward, some backward)
        final isForward = random.nextBool();
        
        double progress;
        if (isForward) {
             progress = (animation.value + offset) % 1.0;
        } else {
             // For backward, we subtract animation value
             progress = (1.0 - animation.value + offset) % 1.0;
        }

        final currentPos = progress * length;
        
        double start = currentPos - carSize / 2;
        double end = currentPos + carSize / 2;

        // Apply opacity for lower visibility
        carPaint.color = _waveColors[i % _waveColors.length].withOpacity(0.5);

        // Handle wrapping if the car is at the start or end
        if (start < 0) {
          // Draw the tail at the end of the path
          canvas.drawPath(metric.extractPath(length + start, length), carPaint);
          // Draw the head at the start
          canvas.drawPath(metric.extractPath(0, end), carPaint);
        } else if (end > length) {
          // Draw the tail
          canvas.drawPath(metric.extractPath(start, length), carPaint);
          // Draw the head at the start
          canvas.drawPath(metric.extractPath(0, end - length), carPaint);
        } else {
          canvas.drawPath(metric.extractPath(start, end), carPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
