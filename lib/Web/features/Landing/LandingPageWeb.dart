import 'package:custom_ware_clothes/model/example_data.dart';
import 'package:custom_ware_clothes/widgets/grid/custom_animated_grid.dart';
import 'package:custom_ware_clothes/widgets/landing/hero_section.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:custom_ware_clothes/widgets/landing/promo_section.dart';
import 'package:custom_ware_clothes/widgets/landing/services_about_section.dart';
import 'package:custom_ware_clothes/widgets/scroll/horizontal_wheel_scroll.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final List<ExampleData> _exampleData = [
  ExampleData(
    title: 'Custom T-Shirt',
    description: 'Design your own T-shirt with unique patterns and text.',
    imagePath: 'assets/image1.webp',
  ),
  ExampleData(
    title: 'Hoodie Creator',
    description: 'Create personalized hoodies with various colors and designs.',
    imagePath: 'assets/image2.webp',
  ),
  ExampleData(
    title: 'Mug Designer',
    description: 'Print your favorite photos or quotes on custom mugs.',
    imagePath: 'assets/mug.jpg',
  ),
  ExampleData(
    title: 'Phone Case Designer',
    description: 'Create unique phone cases that reflect your style.',
    imagePath: 'assets/phone.jpg',
  ),
  ExampleData(
    title: 'Pillow Designer',
    description: 'Design custom pillows for your home.',
    imagePath: 'assets/pillow.jpg',
  ),
  ExampleData(
    title: 'Sweater Designer',
    description: 'Design custom sweaters for your home.',
    imagePath: 'assets/sweater.jpg',
  ),
];

final List<String> _animatedWords = [
  'Hero',
  'Legend',
  'Legacy',
  'Creativity',
  'Innovation',
  'Message',
];

class TabsWeb extends StatefulWidget {
  final String title;
  final String route;
  const TabsWeb(this.title, {super.key, required this.route});

  @override
  State<TabsWeb> createState() => _TabsWebState();
}

class _TabsWebState extends State<TabsWeb> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        style: GoogleFonts.roboto(
          fontSize: 16,
          color: _isHovered ? Colors.red[200] : Colors.red[200],
          decoration:
              _isHovered ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.red[200],
          decorationThickness: 2,
        ),
        child: InkWell(
          onTap: () {
            if (mounted) {
              Navigator.pushNamed(context, widget.route);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Text(widget.title),
          ),
        ),
      ),
    );
  }
}

class LandingPageWeb extends StatefulWidget {
  const LandingPageWeb({Key? key}) : super(key: key);

  @override
  State<LandingPageWeb> createState() => _LandingPageWebState();
}

class _LandingPageWebState extends State<LandingPageWeb>
    with TickerProviderStateMixin {
  late double maxWidth;
  late double maxHeight;
  bool _isDisposed = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    print("LandingPageWeb initialized");
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isDisposed && mounted) {
      maxWidth = MediaQuery.of(context).size.width;
      maxHeight = MediaQuery.of(context).size.height / 1.5;
      _isInitialized = true;
    }
  }

  @override
  void dispose() {
    print("LandingPageWeb disposing...");
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed || !mounted || !_isInitialized) {
      print("LandingPageWeb build aborted - not mounted or not initialized");
      return const SizedBox.shrink();
    }
    print("Building LandingPageWeb");
    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // if (!_isDisposed)
            //   CustomAnimatedGrid(maxWidth: maxWidth, maxHeight: maxHeight),
            Column(
              children: [
                const LandingNavBar(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        HeroSection(animatedWords: _animatedWords),
                        SizedBox(
                          height: 350,
                          child: HorizontalWheelScroll(
                            items: _exampleData,
                            itemExtent: 350,
                            containerHeight: 200,
                          ),
                        ),
                        const SizedBox(height: 50),
                        const PromoSection(),
                        const SizedBox(height: 50),
                        const ServicesAboutSection(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
