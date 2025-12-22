import 'package:custom_ware_clothes/model/example_data.dart';

import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:custom_ware_clothes/widgets/landing/promo_section.dart';
import 'package:custom_ware_clothes/widgets/landing/services_about_section.dart';
import 'package:custom_ware_clothes/widgets/scroll/horizontal_wheel_scroll.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/Signup.dart';
import 'package:custom_ware_clothes/widgets/text/animated_text_widget.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';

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
              // Use rootNavigator to ensure we're using the top-level navigator
              switch (widget.title) {
                case "Login":
                  print('Login TabsWeb - using MaterialPageRoute');
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(builder: (context) => const LoginPage()),
                  );
                  break;
                case "Sign Up":
                  print('Sign Up TabsWeb - using MaterialPageRoute');
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (context) => const RegistrationPage(),
                    ),
                  );
                  break;
                case "Products":
                  print('Products TabsWeb - using root navigator to /Products');
                  Navigator.of(
                    context,
                    rootNavigator: true,
                  ).pushNamed('/Products');
                  break;
                case "Contacts":
                  print('Contacts TabsWeb - using root navigator to /contacts');
                  Navigator.of(
                    context,
                    rootNavigator: true,
                  ).pushNamed('/contacts');
                  break;
                case "About":
                  print('About TabsWeb - using root navigator to /about');
                  Navigator.of(
                    context,
                    rootNavigator: true,
                  ).pushNamed('/about');
                  break;
                case "Home":
                  print('Home TabsWeb - using root navigator to /');
                  Navigator.of(context, rootNavigator: true).pushNamed('/');
                  break;
                default:
                  Navigator.of(
                    context,
                    rootNavigator: true,
                  ).pushNamed(widget.route);
              }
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
  late ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    print("LandingPageWeb initialized");
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Use a larger threshold since we have a bigger header now
    final scrollThreshold = MediaQuery.of(context).size.height / 4;

    if (_scrollController.offset > scrollThreshold && !_isScrolled) {
      setState(() {
        _isScrolled = true;
      });
    } else if (_scrollController.offset <= scrollThreshold && _isScrolled) {
      setState(() {
        _isScrolled = false;
      });
    }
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
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed || !mounted || !_isInitialized) {
      print("LandingPageWeb build aborted - not mounted or not initialized");
      return const SizedBox.shrink();
    }

    // Get the screen height to calculate half screen size
    final screenHeight = MediaQuery.of(context).size.height;
    final halfScreenHeight = screenHeight / 2;

    print("Building LandingPageWeb");
    // Check if we're in mobile view - hide drawer since bottom nav bar handles navigation
    final isMobile = ResponsiveUtils.isMobile(context);

    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.white,
        // Only show drawer on desktop - mobile uses bottom nav bar
        drawer:
            isMobile
                ? null
                : Drawer(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      DrawerHeader(
                        decoration: BoxDecoration(color: Colors.red[200]),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              'assets/logo-transparent.png',
                              height: 60,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Custom Ware Clothes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListTile(
                        leading: const Icon(Icons.home),
                        iconColor: Colors.red[200],
                        title: const Text('Home'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed('/');
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.shopping_bag),
                        iconColor: Colors.red[200],
                        title: const Text('Products'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed('/Products');
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.star),
                        iconColor: Colors.red[200],
                        title: const Text('Reviews'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed('/reviews');
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.contact_mail),
                        iconColor: Colors.red[200],
                        title: const Text('Contacts'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed('/contacts');
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.info),
                        iconColor: Colors.red[200],
                        title: const Text('About'),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.of(
                            context,
                            rootNavigator: true,
                          ).pushNamed('/about');
                        },
                      ),
                    ],
                  ),
                ),
        body: NestedScrollView(
          controller: _scrollController,
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SliverAppBar(
                expandedHeight: halfScreenHeight,
                floating: true,
                pinned: true,
                snap: false,
                elevation: innerBoxIsScrolled ? 4 : 0,
                backgroundColor: Colors.white,
                title: AnimatedOpacity(
                  opacity: _isScrolled ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Row(
                    children: [
                      Image.asset('assets/logo-transparent.png', width: 30),
                      const SizedBox(width: 8),
                      Text(
                        'CWC',
                        style: GoogleFonts.roboto(
                          fontWeight: FontWeight.bold,
                          color: Colors.red[200],
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.zero,
                  title: const SizedBox.shrink(),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background image
                      Hero(
                        tag: 'header-image',
                        child: Image.asset(
                          'assets/sliverbar.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                        ),
                      ),
                      // Gradient overlay for better text readability
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.5),
                              Colors.black.withOpacity(0.2),
                              Colors.transparent,
                            ],
                            stops: const [0.1, 0.5, 0.9],
                          ),
                        ),
                      ),
                      // Centered text overlay
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Design Your Style',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 10.0,
                                      color: Colors.black,
                                      offset: Offset(2.0, 2.0),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Custom apparel for your unique personality',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 8.0,
                                      color: Colors.black,
                                      offset: Offset(2.0, 2.0),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),
                              ElevatedButton(
                                onPressed: () {
                                  if (mounted && context.mounted) {
                                    print("Explore Products button pressed");
                                    Navigator.of(
                                      context,
                                      rootNavigator: true,
                                    ).pushNamed('/Products');
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.red[200],
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 30,
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Text(
                                  'Explore Products',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Brand logo positioned at the bottom right
                      Positioned(
                        bottom: 20,
                        right: 20,
                        child: Image.asset(
                          'assets/logo-transparent.png',
                          height: 80,
                        ),
                      ),
                      // Nav bar positioned at the top
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          opacity: _isScrolled ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                            ),
                            child: const LandingNavBar(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  collapseMode: CollapseMode.parallax,
                ),
                automaticallyImplyLeading: false,
              ),
            ];
          },
          body: CustomScrollView(
            slivers: [
              // Optional: For a smooth transition from AppBar to content
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              // Introduction section replacing HeroSection (already have hero content in header)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Discover Our Custom Collections',
                        style: GoogleFonts.roboto(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Browse through our innovative designs and customizable products',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          color: Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
              // Animated Text Widget
              SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20.0),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final isSmallScreen =
                                  MediaQuery.of(context).size.width < 600;
                              final fontSize = isSmallScreen ? 36.0 : 64.0;

                              return isSmallScreen
                                  ? Column(
                                    children: [
                                      Text(
                                        'Wear Your',
                                        style: GoogleFonts.roboto(
                                          fontSize: fontSize,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.red[200],
                                        ),
                                      ),
                                      AnimatedTextWidget(
                                        words: _animatedWords,
                                        textStyle: GoogleFonts.roboto(
                                          fontSize: fontSize,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  )
                                  : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Wear Your',
                                        style: GoogleFonts.roboto(
                                          fontSize: fontSize,
                                          fontWeight: FontWeight.w400,
                                          color: Colors.red[200],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: AnimatedTextWidget(
                                          words: _animatedWords,
                                          textStyle: GoogleFonts.roboto(
                                            fontSize: fontSize,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              // Horizontal Wheel Scroll
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 350,
                  child: HorizontalWheelScroll(
                    items: _exampleData,
                    itemExtent: 350,
                    containerHeight: 200,
                  ),
                ),
              ),
              // Spacing
              const SliverToBoxAdapter(child: SizedBox(height: 50)),
              // Promo Section
              const SliverToBoxAdapter(child: PromoSection()),
              // Spacing
              const SliverToBoxAdapter(child: SizedBox(height: 50)),
              // Services About Section
              const SliverToBoxAdapter(child: ServicesAboutSection()),
              // Bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }
}
