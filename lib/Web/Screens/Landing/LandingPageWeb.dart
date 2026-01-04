import 'package:custom_ware_clothes/model/example_data.dart';
import 'package:custom_ware_clothes/Provider/mobile_nav_provider.dart';

import 'package:custom_ware_clothes/widgets/landing/promo_section.dart';
import 'package:custom_ware_clothes/widgets/landing/services_about_section.dart';
import 'package:custom_ware_clothes/widgets/scroll/horizontal_wheel_scroll.dart';
import 'package:custom_ware_clothes/widgets/text/animated_text_widget.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';
import 'package:custom_ware_clothes/utils/navigation_helper.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
  ExampleData(
    title: 'Custom Cap',
    description: 'Top off your look with a personalized cap.',
    imagePath: 'assets/cap.jpg',
  ),
  ExampleData(
    title: 'Tote Bag',
    description: 'Carry your essentials in a custom-designed tote bag.',
    imagePath: 'assets/tote.jpg',
  ),
  ExampleData(
    title: 'Custom Apron',
    description: 'Cook in style with a personalized apron.',
    imagePath: 'assets/apron.jpg',
  ),
  ExampleData(
    title: 'Funky Socks',
    description: 'Step up your sock game with custom designs.',
    imagePath: 'assets/socks.jpg',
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
        style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: _isHovered ? Colors.red[200] : Colors.grey[800],
          decoration:
              _isHovered ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.red[200],
          decorationThickness: 2,
        ),
        child: InkWell(
          onTap: () {
            if (mounted) {
              // Use pushReplacementNamed for main tabs to avoid route stacking
              // This improves performance by not keeping old routes in memory
              switch (widget.title) {
                case "Login":
                  NavigationHelper.goToLogin(context);
                  break;
                case "Sign Up":
                  NavigationHelper.goToRegister(context);
                  break;
                default:
                  // Use go_router for main navigation tabs
                  NavigationHelper.goTo(context, widget.route);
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
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late double maxWidth;
  late double maxHeight;
  bool _isDisposed = false;
  bool _isInitialized = false;
  late ScrollController _scrollController;
  bool _isScrolled = false;

  @override
  bool get wantKeepAlive => true;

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
    // Required call for AutomaticKeepAliveClientMixin to work properly
    super.build(context);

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
                            Text(
                              'Custom Ware Clothes',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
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
                          NavigationHelper.goToHome(context);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.shopping_bag),
                        iconColor: Colors.red[200],
                        title: const Text('Products'),
                        onTap: () {
                          Navigator.pop(context);
                          NavigationHelper.goToProducts(context);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.star),
                        iconColor: Colors.red[200],
                        title: const Text('Reviews'),
                        onTap: () {
                          Navigator.pop(context);
                          NavigationHelper.goToReviews(context);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.contact_mail),
                        iconColor: Colors.red[200],
                        title: const Text('Contacts'),
                        onTap: () {
                          Navigator.pop(context);
                          NavigationHelper.goToContacts(context);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.info),
                        iconColor: Colors.red[200],
                        title: const Text('About'),
                        onTap: () {
                          Navigator.pop(context);
                          NavigationHelper.goToAbout(context);
                        },
                      ),
                    ],
                  ),
                ),
        body: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              expandedHeight: halfScreenHeight,
              floating: false,
              pinned: true,
              snap: false,
              elevation: _isScrolled ? 4 : 0,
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
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.red[200],
                        fontSize: 20,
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
                                  // We'll use GoogleFonts inside the build method usually, but here TextStyle is fine if we want custom shadow
                                  fontFamily: 'Poppins', 
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 20.0,
                                      color: Colors.black54,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                  height: 1.1,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                                ),
                                child: Text(
                                  'Custom apparel for your unique personality',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    fontSize: 18,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    shadows: [
                                      const Shadow(
                                        blurRadius: 4.0,
                                        color: Colors.black45,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            const SizedBox(height: 30),
                            ElevatedButton(
                              onPressed: () {
                                if (mounted && context.mounted) {
                                  // Check if we're in mobile view (MobileShell uses IndexedStack)
                                  final screenWidth =
                                      MediaQuery.of(context).size.width;
                                  if (screenWidth < 600) {
                                    // On mobile, we need to update the nav index instead of pushing route
                                    // Products is at index 1 in MobileShell's IndexedStack
                                    // Import and use the provider if available, otherwise fall back to route
                                    try {
                                      final container =
                                          ProviderScope.containerOf(context);
                                      container
                                          .read(mobileNavIndexProvider.notifier)
                                          .state = 1;
                                    } catch (e) {
                                      // Fallback to route navigation if provider not available
                                      NavigationHelper.goToProducts(context);
                                    }
                                  } else {
                                    NavigationHelper.goToProducts(context);
                                  }
                                }
                              },
                               style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.red[200],
                                  elevation: 8,
                                  shadowColor: Colors.red[200]!.withOpacity(0.5),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 40,
                                    vertical: 20,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(50),
                                  ),
                                ),
                                child: Text(
                                  'Explore Products',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.5,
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
                    // Nav bar removed - NavigationShell provides the top nav bar for desktop
                  ],
                ),
                collapseMode: CollapseMode.parallax,
              ),
              automaticallyImplyLeading: false,
            ),
            // Smooth transition spacing
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            // Introduction section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                        'Discover Our Custom Collections',
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          letterSpacing: -0.5,
                        ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                        'Browse through our innovative designs and customizable products',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          color: Colors.black54,
                          height: 1.5,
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
                      SizedBox(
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
                                      style: GoogleFonts.poppins(
                                        fontSize: fontSize,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.red[200],
                                      ),
                                    ),
                                    AnimatedTextWidget(
                                      words: _animatedWords,
                                      textStyle: GoogleFonts.poppins(
                                        fontSize: fontSize,
                                        fontWeight: FontWeight.w600,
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
                                      style: GoogleFonts.poppins(
                                        fontSize: fontSize,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.red[200],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Flexible(
                                       child: AnimatedTextWidget(
                                        words: _animatedWords,
                                        textStyle: GoogleFonts.poppins(
                                          fontSize: fontSize,
                                          fontWeight: FontWeight.w600,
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
    );
  }
}
