import 'package:flutter/material.dart';
import 'custom_top_half_grid.dart';
import 'animated_grid_lines.dart';

class CustomAnimatedGrid extends StatelessWidget {
  final double maxWidth;
  final double maxHeight;

  const CustomAnimatedGrid({
    Key? key,
    required this.maxWidth,
    required this.maxHeight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: CustomTopHalfGrid()),
        Positioned.fill(
          child: AnimatedGridLines(maxWidth: maxWidth, maxHeight: maxHeight),
        ),
      ],
    );
  }
}
