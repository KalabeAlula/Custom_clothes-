import 'package:custom_ware_clothes/widgets/grid/grid_line_painter.dart';
import 'package:flutter/material.dart';

import 'dart:math';

class AnimatedGridLines extends StatefulWidget {
  final double maxWidth;
  final double maxHeight;

  const AnimatedGridLines({
    Key? key,
    required this.maxWidth,
    required this.maxHeight,
  }) : super(key: key);

  @override
  _AnimatedGridLinesState createState() => _AnimatedGridLinesState();
}

class _AnimatedGridLinesState extends State<AnimatedGridLines>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late List<int> _horizontalLines;
  late List<int> _verticalLines;
  final Random _random = Random();
  final double gridSpacing = 100;
  final int _numberOfLines = 15;
  bool _isAnimationStarted = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _initializeLines();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed && mounted) {
        setState(() {
          _isAnimationStarted = true;
          _controller.repeat();
        });
      }
    });
  }

  void _initializeLines() {
    _horizontalLines = [];
    _verticalLines = [];
    while (_horizontalLines.length < _numberOfLines / 2) {
      final lineIndex = _random.nextInt(
        (widget.maxHeight / gridSpacing).floor() + 1,
      );
      if (!_horizontalLines.contains(lineIndex)) {
        _horizontalLines.add(lineIndex);
      }
    }
    while (_verticalLines.length < _numberOfLines) {
      final lineIndex = _random.nextInt(
        (widget.maxWidth / gridSpacing).floor() + 1,
      );
      if (!_verticalLines.contains(lineIndex)) {
        _verticalLines.add(lineIndex);
      }
    }
  }

  @override
  void dispose() {
    print("AnimatedGridLines disposing...");
    _isDisposed = true;
    _controller.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  void deactivate() {
    _controller.stop();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed) {
      return const SizedBox.shrink();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        if (_isDisposed || !mounted || !_isAnimationStarted) {
          print(
            "AnimatedBuilder skipped: mounted=$mounted, started=$_isAnimationStarted, disposed=$_isDisposed",
          );
          return const SizedBox.shrink();
        }

        try {
          print("AnimatedBuilder rendering...");
          return CustomPaint(
            painter: GridLinePainter(
              horizontalLines: _horizontalLines,
              verticalLines: _verticalLines,
              animationValue: _controller.value,
              gridSpacing: gridSpacing,
              maxWidth: widget.maxWidth,
              maxHeight: widget.maxHeight,
            ),
          );
        } catch (e) {
          print("Error in AnimatedBuilder: $e");
          return const SizedBox.shrink();
        }
      },
    );
  }
}
