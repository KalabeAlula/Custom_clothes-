import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';
import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({Key? key}) : super(key: key);

  @override
  _LoadingScreenState createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimatedTextController _textController;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    debugPrint("LoadingScreen initState");
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
    _textController = AnimatedTextController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint("LoadingScreen postFrameCallback triggered");
      _precacheAssetsAndNavigate();
    });
  }

  Future<void> _precacheAssetsAndNavigate() async {
    debugPrint("Starting _precacheAssetsAndNavigate");
    final List<String> imageAssets = [];

    try {
      await Future.wait(
        imageAssets.map((asset) => precacheImage(AssetImage(asset), context)),
      );
      debugPrint("Assets loaded successfully!");
    } catch (e) {
      debugPrint("Asset loading failed: $e");
    }

    if (!mounted) {
      debugPrint("Context is no longer mounted - aborting navigation!");
      return;
    }

    debugPrint("Waiting for delay before navigation...");
    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) {
      debugPrint(
        "Context is no longer mounted after delay - aborting navigation!",
      );
      return;
    }

    setState(() {
      _isNavigating = true; // Stop all animations
    });
    _progressController.stop();
    _textController.pause(); // Pause the AnimatedTextKit animation
    debugPrint("All animations paused/stopped before navigation");

    debugPrint("Navigating to LandingPageWeb...");
    Navigator.of(context, rootNavigator: true).pushReplacement(
      MaterialPageRoute(
        builder: (_) {
          debugPrint("Building LayoutBuilder for LandingPageWeb");
          return LayoutBuilder(
            builder: (context, constraints) {
              debugPrint("LayoutBuilder constraints: $constraints");
              return constraints.maxWidth > 800
                  ? const LandingPageWeb()
                  : const LandingPageWeb();
            },
          );
        },
      ),
    );
    debugPrint("Navigation pushReplacement called");
  }

  @override
  void dispose() {
    debugPrint("LoadingScreen disposing...");
    _progressController.stop();
    _progressController.dispose();
    _textController.pause(); // Pause animation before disposal
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 30),
            Container(
              width: 80,
              height: 80,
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
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child:
                    _isNavigating
                        ? const SizedBox.shrink()
                        : CircularProgressIndicator(
                          value: _progressController.value,
                          color: Colors.white,
                          strokeWidth: 3,
                          backgroundColor: Colors.white.withOpacity(0.2),
                        ),
              ),
            ),
            const SizedBox(height: 20),
            _isNavigating
                ? Text(
                  'Initializing Portfolio...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                )
                : AnimatedTextKit(
                  animatedTexts: [
                    TyperAnimatedText(
                      'Initializing Portfolio...',
                      textStyle: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                      speed: const Duration(milliseconds: 100),
                    ),
                  ],
                  repeatForever: true,
                  pause: const Duration(milliseconds: 2000),
                  controller: _textController,
                ),
          ],
        ),
      ),
    );
  }
}
