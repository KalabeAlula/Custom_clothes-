import 'package:custom_ware_clothes/Web/LandingPageWeb.dart';
import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({Key? key}) : super(key: key);

  @override
  _LoadingScreenState createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheAssetsAndNavigate();
    });
  }

  Future<void> _precacheAssetsAndNavigate() async {
    final List<String> imageAssets = [];

    try {
      await Future.wait(
        imageAssets.map((asset) {
          return precacheImage(AssetImage(asset), context);
        }),
      );
      debugPrint("Assets loaded successfully!");
    } catch (e) {
      debugPrint("Asset loading failed: $e");
    }

    if (!mounted) {
      debugPrint("Context is no longer mounted!");
      return;
    }

    debugPrint("Navigating to initial route...");
    Navigator.of(context, rootNavigator: true).pushReplacement(
      MaterialPageRoute(
        builder:
            (_) => LayoutBuilder(
              builder: (context, constraints) {
                return constraints.maxWidth > 800
                    ? LandingPageWeb()
                    : LandingPageWeb();
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Brand Logo
            RotationTransition(
              turns: const AlwaysStoppedAnimation(0 / 360),
              // child: Image.asset(
              //   // 'assets/front.png',
              //   width: 100,
              //   height: 100,
              //   errorBuilder: (context, error, stackTrace) =>
              //       const Icon(Icons.rocket_launch, size: 60),
              // ),
            ),
            const SizedBox(height: 30),

            // Gradient Progress Container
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
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Animated Loading Text
            AnimatedTextKit(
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
            ),
          ],
        ),
      ),
    );
  }
}
