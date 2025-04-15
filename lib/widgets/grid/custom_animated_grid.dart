import 'package:flutter/material.dart';
import 'custom_top_half_grid.dart';
import 'animated_grid_lines.dart';

class CustomAnimatedGrid extends StatefulWidget {
  final double maxWidth;
  final double maxHeight;

  const CustomAnimatedGrid({
    Key? key,
    required this.maxWidth,
    required this.maxHeight,
  }) : super(key: key);

  @override
  State<CustomAnimatedGrid> createState() => _CustomAnimatedGridState();
}

class _CustomAnimatedGridState extends State<CustomAnimatedGrid> {
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        const Positioned.fill(child: CustomTopHalfGrid()),
        if (!_isDisposed)
          Positioned.fill(
            child: AnimatedGridLines(
              maxWidth: widget.maxWidth,
              maxHeight: widget.maxHeight,
            ),
          ),
      ],
    );
  }
}
