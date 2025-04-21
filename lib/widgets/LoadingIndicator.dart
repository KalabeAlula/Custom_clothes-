import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class LoadingIndicator extends StatelessWidget {
  final String message;
  final bool isFullScreen;
  final bool showProgressBar;
  final double progressValue;
  final Color backgroundColor;

  const LoadingIndicator({
    Key? key,
    this.message = 'Loading...',
    this.isFullScreen = false,
    this.showProgressBar = true,
    this.progressValue = -1, // -1 means indeterminate
    this.backgroundColor = Colors.black,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Animated logo container
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.blueAccent, Colors.purpleAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 3,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.shopping_bag_outlined,
              color: Colors.red[200],
              size: 35,
            ),
          ),
        ),

        const SizedBox(height: 25),

        // Progress indicator
        if (showProgressBar)
          Container(
            width: 180,
            height: 4,
            decoration: BoxDecoration(
              color:
                  backgroundColor == Colors.red[200]
                      ? Colors.grey[300]
                      : Colors.grey[800],
              borderRadius: BorderRadius.circular(2),
            ),
            child:
                progressValue >= 0
                    ? Stack(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 180 * progressValue.clamp(0.0, 1.0),
                          height: 4,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.blue, Colors.purple],
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    )
                    : ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        backgroundColor:
                            backgroundColor == Colors.white
                                ? Colors.grey[300]
                                : Colors.grey[800],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                        minHeight: 4,
                      ),
                    ),
          ),

        const SizedBox(height: 20),

        // Animated text
        if (message.isNotEmpty)
          DefaultTextStyle(
            style: TextStyle(
              fontSize: 14,
              color:
                  backgroundColor == Colors.white
                      ? Colors.grey[800]
                      : Colors.grey[300],
              fontWeight: FontWeight.w500,
            ),
            child: AnimatedTextKit(
              animatedTexts: [
                TyperAnimatedText(
                  message,
                  speed: const Duration(milliseconds: 80),
                ),
              ],
              isRepeatingAnimation: true,
              repeatForever: true,
              pause: const Duration(milliseconds: 1000),
            ),
          ),
      ],
    );

    if (isFullScreen) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Center(child: content),
      );
    } else {
      // For white background, don't use a container with decoration
      if (backgroundColor == Colors.white) {
        return Center(child: content);
      } else {
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 25),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 15,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: content,
          ),
        );
      }
    }
  }
}

// Overlay version to show loading indicator on top of current screen
class LoadingOverlay {
  BuildContext _context;
  bool _isVisible = false;
  OverlayEntry? _overlayEntry;

  LoadingOverlay._create(this._context);

  factory LoadingOverlay.of(BuildContext context) {
    return LoadingOverlay._create(context);
  }

  void show({
    String message = 'Loading...',
    bool showProgressBar = true,
    double progressValue = -1,
    Color backgroundColor = Colors.black,
  }) {
    if (_isVisible) {
      return;
    }
    _isVisible = true;
    _overlayEntry = OverlayEntry(
      builder:
          (context) => Material(
            type: MaterialType.transparency,
            color:
                backgroundColor == Colors.white
                    ? Colors.transparent
                    : Colors.black.withOpacity(0.5),
            child: LoadingIndicator(
              message: message,
              showProgressBar: showProgressBar,
              progressValue: progressValue,
              backgroundColor: backgroundColor,
            ),
          ),
    );
    Overlay.of(_context).insert(_overlayEntry!);
  }

  void hide() {
    if (!_isVisible) {
      return;
    }
    _isVisible = false;
    _overlayEntry?.remove();
  }

  bool get isVisible => _isVisible;
}
