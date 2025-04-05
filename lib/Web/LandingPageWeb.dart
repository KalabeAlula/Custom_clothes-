import 'package:custom_ware_clothes/presentation/shared/widgets/CustomWidget.dart';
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
  final title;
  final route;
  const TabsWeb(this.title, {super.key, this.route});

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
          color: _isHovered ? Colors.red[200] : Colors.white,
          decoration:
              _isHovered ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.red[200],
          decorationThickness: 2,
        ),
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, widget.route),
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
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void didChangeDependencies() {
    // Correct method name
    super.didChangeDependencies();
    maxWidth = MediaQuery.of(context).size.width;
    maxHeight = MediaQuery.of(context).size.height / 2;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            CustomAnimatedGrid(maxWidth: maxWidth, maxHeight: maxHeight),
            Column(
              children: [
                // Custom Navbar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade800),
                    ),
                  ),
                  child: Row(
                    children: [
                      // Brand
                      Row(
                        children: [
                          const Icon(
                            Icons.layers,
                            color: Colors.red, // Primary color
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'ACME',
                            style: GoogleFonts.roboto(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                      // Center navigation items
                      if (MediaQuery.of(context).size.width > 600) ...[
                        const Spacer(),
                        TabsWeb("Home", route: '/'),
                        const SizedBox(width: 32),
                        TabsWeb("Products", route: '/Products'),
                        const SizedBox(width: 32),
                        TabsWeb(
                          "Clothing Customizer",
                          route: '/ClothingCustomizer',
                        ),
                        const SizedBox(width: 32),
                        TabsWeb("Contacts", route: '/contacts'),
                        const Spacer(),
                      ],
                      // End items
                      if (MediaQuery.of(context).size.width > 900)
                        TabsWeb("login", route: '/login'),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pushNamed('/register');
                        },
                        icon: const Icon(Icons.login, size: 18),
                        label: const Text('Sign Up'),
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.red.withOpacity(0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Main content
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildContent(context),
                        SizedBox(
                          height: 350,
                          child: HorizontalWheelScroll(
                            items: _exampleData,
                            itemExtent: 350,
                            containerHeight: 200,
                          ),
                        ),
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

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(height: MediaQuery.of(context).size.height * 0.2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Wear Your ',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Mona Sans',
                ),
              ),
              AnimatedTextWidget(
                words: _animatedWords,
                textStyle: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Mona Sans',
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            "Express Your Mind, Culture, Team.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              color: Colors.grey[200],
              fontFamily: 'Mona Sans',
              height: 1.4,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "Whatever is on your mind, we'll make sure you can wear it.",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              color: Colors.grey[200],
              fontFamily: 'Mona Sans',
              height: 1.4,
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
