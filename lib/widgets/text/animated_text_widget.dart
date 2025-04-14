import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class AnimatedTextWidget extends StatefulWidget {
  final List<String> words;
  final TextStyle textStyle;
  final int typingSpeed;
  final int deletingSpeed;
  final int pauseDuration;

  const AnimatedTextWidget({
    Key? key,
    required this.words,
    required this.textStyle,
    this.typingSpeed = 150,
    this.deletingSpeed = 75,
    this.pauseDuration = 1500,
  }) : super(key: key);

  @override
  _AnimatedTextWidgetState createState() => _AnimatedTextWidgetState();
}

class _AnimatedTextWidgetState extends State<AnimatedTextWidget>
    with TickerProviderStateMixin {
  int _wordIndex = 0;
  String _displayText = '';
  bool _isDeleting = false;
  Timer? _timer;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    if (mounted) {
      _animationController.repeat();
    }
    _startTyping();
  }

  void _startTyping() {
    if (!mounted) return;
    _isDeleting = false;
    final currentWord = widget.words[_wordIndex];
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: widget.typingSpeed), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_displayText.length < currentWord.length) {
        setState(() {
          _displayText = currentWord.substring(0, _displayText.length + 1);
        });
      } else {
        _isDeleting = true;
        timer.cancel();
        _timer = Timer(
          Duration(milliseconds: widget.pauseDuration),
          _startDeleting,
        );
      }
    });
  }

  void _startDeleting() {
    if (!mounted) return;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: widget.deletingSpeed), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_displayText.isNotEmpty) {
        setState(() {
          _displayText = _displayText.substring(0, _displayText.length - 1);
        });
      } else {
        _isDeleting = false;
        timer.cancel();
        _wordIndex = (_wordIndex + 1) % widget.words.length;
        _startTyping();
      }
    });
  }

  @override
  void dispose() {
    print("AnimatedTextWidget disposing...");
    _timer?.cancel();
    _animationController.stop();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color1 = Colors.red[700];
    final color2 = Colors.red[200];

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        if (!mounted) {
          print("AnimatedBuilder skipped: not mounted");
          return const SizedBox.shrink();
        }
        final animationValue = _animationController.value;
        final gradient = LinearGradient(
          colors: [
            Color.lerp(color1, color2, (sin(animationValue * 2 * pi) + 1) / 2)!,
            Color.lerp(
              color2,
              color1,
              (sin((animationValue + 0.5) * 2 * pi) + 1) / 2,
            )!,
          ],
          stops: const [0.0, 1.0],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        );

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return gradient.createShader(bounds);
          },
          child: Text(_displayText, style: widget.textStyle),
        );
      },
    );
  }
}
