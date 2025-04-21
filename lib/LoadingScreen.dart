import 'package:custom_ware_clothes/Web/features/Landing/LandingPageWeb.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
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
  bool _isLoading = true;
  double _loadingProgress = 0.0;

  @override
  void initState() {
    super.initState();
    AppLogger.debug("LoadingScreen initState");
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppLogger.debug("LoadingScreen postFrameCallback triggered");
      _simulateLoading();
    });
  }

  Future<void> _simulateLoading() async {
    AppLogger.debug("Starting loading simulation");

    // Simulate loading process with progress updates
    for (int i = 0; i <= 100; i += 5) {
      if (!mounted) return;

      await Future.delayed(const Duration(milliseconds: 150));
      setState(() {
        _loadingProgress = i / 100;
      });
    }

    await _precacheAssetsAndNavigate();
  }

  Future<void> _precacheAssetsAndNavigate() async {
    AppLogger.debug("Starting _precacheAssetsAndNavigate");
    final List<String> imageAssets = [];

    try {
      await Future.wait(
        imageAssets.map((asset) => precacheImage(AssetImage(asset), context)),
      );
      AppLogger.debug("Assets loaded successfully!");
    } catch (e) {
      AppLogger.debug("Asset loading failed: $e");
    }

    if (!mounted) {
      AppLogger.debug("Context is no longer mounted - aborting navigation!");
      return;
    }

    AppLogger.debug("Waiting for delay before navigation...");
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) {
      AppLogger.debug(
        "Context is no longer mounted after delay - aborting navigation!",
      );
      return;
    }

    setState(() {
      AppLogger.debug(
        "Transitioning out - setting _isLoading to false for transition effect",
      );
      _isLoading = false;
    });

    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;

    AppLogger.debug("Navigating to LandingPageWeb...");
    Navigator.of(context, rootNavigator: true).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: LayoutBuilder(
              builder: (context, constraints) {
                AppLogger.debug("LayoutBuilder constraints: $constraints");
                return constraints.maxWidth > 800
                    ? const LandingPageWeb()
                    : const LandingPageWeb();
              },
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
    AppLogger.debug("Navigation pushReplacement called");
  }

  @override
  void dispose() {
    AppLogger.debug("LoadingScreen disposing...");
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedOpacity(
        opacity: _isLoading ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 500),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo or Brand Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.blueAccent, Colors.purpleAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.shopping_bag_outlined,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Animated Progress Bar
              Container(
                width: 240,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Stack(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 240 * _loadingProgress,
                      height: 6,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.blue, Colors.purple],
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Loading Text Animation
              AnimatedTextKit(
                animatedTexts: [
                  TyperAnimatedText(
                    'Preparing your custom wardrobe...',
                    textStyle: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                    speed: const Duration(milliseconds: 80),
                  ),
                  TyperAnimatedText(
                    'Loading your fashion collection...',
                    textStyle: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                    speed: const Duration(milliseconds: 80),
                  ),
                  TyperAnimatedText(
                    'Tailoring your experience...',
                    textStyle: const TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                    speed: const Duration(milliseconds: 80),
                  ),
                ],
                repeatForever: true,
                pause: const Duration(milliseconds: 1500),
              ),

              const SizedBox(height: 20),

              // Progress Percentage
              Text(
                '${(_loadingProgress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
