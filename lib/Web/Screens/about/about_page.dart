import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check if we're in mobile view - hide drawer since bottom nav bar handles navigation
    final isMobile = ResponsiveUtils.isMobile(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        // Only show drawer on desktop - mobile uses bottom nav bar
        drawer: isMobile ? null : const AppDrawer(),
        endDrawer: const CartDrawer(),
        body: SingleChildScrollView(
          child: Column(
            children: [
              const LandingNavBar(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About Us',
                      style: GoogleFonts.roboto(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Custom Ware Clothes - Premium Customization Services',
                      style: GoogleFonts.roboto(
                        fontSize: 18,
                        color: Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 60),
                    _buildCompanyDescriptionSection(context),
                    const SizedBox(height: 80),
                    _buildCustomPrintingSection(context),
                    const SizedBox(height: 80),
                    _buildQualityServiceSection(context),
                    const SizedBox(height: 80),
                    _buildB2BSection(context),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompanyDescriptionSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    const content = _SectionContent(
      title: 'Who We Are',
      paragraph1:
          'Custom Ware Clothes is a premier apparel customization company founded in 2015 with a passion for turning ordinary clothing into unique personal expressions. Based in New York, we\'ve grown from a small local shop to an industry leader serving clients nationwide.',
      paragraph2:
          'Our team combines artistic vision with technical expertise to deliver exceptional custom apparel solutions. We pride ourselves on sustainability, using eco-friendly materials and processes whenever possible while maintaining the highest quality standards in the industry.',
      icon: Icons.people_outline,
    );

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: content),
            const SizedBox(width: 60),
            Expanded(
              child: Container(
                height: 550,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[900],
                  image: const DecorationImage(
                    image: AssetImage('assets/team.jpg'),
                    fit: BoxFit.cover,
                    opacity: 0.7,
                  ),
                ),
              ),
            ),
          ],
        )
        : Column(
          children: [
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey[900],
                image: const DecorationImage(
                  image: AssetImage('assets/team.jpg'),
                  fit: BoxFit.cover,
                  opacity: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 30),
            content,
          ],
        );
  }

  Widget _buildCustomPrintingSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    const content = _SectionContent(
      title: 'Custom Printing Excellence',
      paragraph1:
          'We specialize in premium custom printing on all types of clothing and apparel. From logos and graphics to personalized designs, our state-of-the-art printing technology ensures vibrant, long-lasting results on everything from t-shirts and hoodies to accessories.',
      paragraph2:
          'Our expert team can transform your creative vision into wearable art with precise detail and exceptional color accuracy. Whether you need a single custom piece or bulk orders for your team or business, we deliver consistent quality across all products.',
      icon: Icons.brush_outlined,
    );

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: content),
            const SizedBox(width: 60),
            Expanded(
              child: Container(
                height: 400,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[900],
                  image: const DecorationImage(
                    image: AssetImage('assets/t-shirts.jpg'),
                    fit: BoxFit.cover,
                    opacity: 0.7,
                  ),
                ),
              ),
            ),
          ],
        )
        : Column(
          children: [
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey[900],
                image: const DecorationImage(
                  image: AssetImage('assets/t-shirts.jpg'),
                  fit: BoxFit.cover,
                  opacity: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 30),
            content,
          ],
        );
  }

  Widget _buildQualityServiceSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    const content = _SectionContent(
      title: 'Fast, High-Quality Service',
      paragraph1:
          'We pride ourselves on combining rapid turnaround times with exceptional quality. Our efficient production process ensures your custom orders are completed quickly without compromising on craftsmanship or attention to detail.',
      paragraph2:
          'Using industry-leading equipment and premium materials, we maintain consistent quality standards that exceed expectations. Our dedicated quality control team inspects every item to ensure perfect results, and we stand behind our work with a satisfaction guarantee.',
      icon: Icons.rocket_launch_outlined,
    );

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                height: 400,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[900],
                  image: const DecorationImage(
                    image: AssetImage('assets/hoodies.jpg'),
                    fit: BoxFit.cover,
                    opacity: 0.7,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 60),
            const Expanded(child: content),
          ],
        )
        : Column(
          children: [
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey[900],
                image: const DecorationImage(
                  image: AssetImage('assets/hoodies.jpg'),
                  fit: BoxFit.cover,
                  opacity: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 30),
            content,
          ],
        );
  }

  Widget _buildB2BSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;
    const content = _SectionContent(
      title: 'B2B Solutions',
      paragraph1:
          'Custom Ware Clothes offers specialized services for businesses of all sizes. From corporate uniforms and branded merchandise to event-specific apparel, we provide comprehensive B2B solutions tailored to your company\'s unique needs.',
      paragraph2:
          'Our dedicated account managers work closely with business clients to understand their requirements and deliver consistent results across multiple orders and campaigns. We offer volume discounts, streamlined reordering, and customized fulfillment options to support your business goals.',
      icon: Icons.business_outlined,
    );

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: content),
            const SizedBox(width: 60),
            Expanded(
              child: Container(
                height: 400,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.grey[900],
                  image: const DecorationImage(
                    image: AssetImage('assets/simple1.jpg'),
                    fit: BoxFit.cover,
                    opacity: 0.7,
                  ),
                ),
              ),
            ),
          ],
        )
        : Column(
          children: [
            Container(
              height: 250,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.grey[900],
                image: const DecorationImage(
                  image: AssetImage('assets/simple1.jpg'),
                  fit: BoxFit.cover,
                  opacity: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 30),
            content,
          ],
        );
  }
}

/// A widget to display a section with a title, icon, text, and a "Learn More" button.
/// This is a StatefulWidget to properly manage the state of the "Learn More" button.
class _SectionContent extends StatefulWidget {
  final String title;
  final String paragraph1;
  final String paragraph2;
  final IconData icon;

  const _SectionContent({
    Key? key,
    required this.title,
    required this.paragraph1,
    required this.paragraph2,
    required this.icon,
  }) : super(key: key);

  @override
  State<_SectionContent> createState() => _SectionContentState();
}

class _SectionContentState extends State<_SectionContent> {
  bool _showMore = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          // Using CrossAxisAlignment.start to align the icon with the top of the text,
          // which looks better if the title wraps to a new line.
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(widget.icon, color: Colors.red[200], size: 30),
            const SizedBox(width: 16),
            // FIX: Wrapped the Text with Expanded to prevent overflow.
            Expanded(
              child: Text(
                widget.title,
                style: GoogleFonts.roboto(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          widget.paragraph1,
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: Colors.black,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          widget.paragraph2,
          style: GoogleFonts.roboto(
            fontSize: 16,
            color: Colors.grey[800],
            height: 1.6,
          ),
        ),
        // The additional content is now part of the main layout,
        // controlled by the _showMore state variable.
        if (_showMore) ...[
          const SizedBox(height: 16),
          Text(
            'At Custom Ware Clothes, we believe that what you wear should reflect who you are. Our mission is to help individuals and businesses express their unique identity through high-quality customized apparel that stands the test of time.',
            style: GoogleFonts.roboto(
              fontSize: 16,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'With advanced printing technology, skilled designers, and a commitment to customer satisfaction, we guarantee results that exceed expectations on every order, whether it\'s a single piece or bulk production.',
            style: GoogleFonts.roboto(
              fontSize: 16,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
        const SizedBox(height: 30),
        TextButton.icon(
          onPressed: () {
            // Correctly update the state using setState.
            setState(() {
              _showMore = !_showMore;
            });
          },
          icon: Icon(
            _showMore ? Icons.arrow_upward : Icons.arrow_forward,
            size: 18,
          ),
          label: Text(_showMore ? 'Show Less' : 'Learn More'),
          style: TextButton.styleFrom(foregroundColor: Colors.red[200]),
        ),
      ],
    );
  }
}
