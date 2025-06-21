import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        drawer: const AppDrawer(),
        endDrawer: Drawer(child: Container(color: Colors.white)),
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

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _buildSectionContent(
                'Who We Are',
                'Custom Ware Clothes is a premier apparel customization company founded in 2015 with a passion for turning ordinary clothing into unique personal expressions. Based in New York, we\'ve grown from a small local shop to an industry leader serving clients nationwide.',
                'Our team combines artistic vision with technical expertise to deliver exceptional custom apparel solutions. We pride ourselves on sustainability, using eco-friendly materials and processes whenever possible while maintaining the highest quality standards in the industry.',
                Icons.people_outline,
              ),
            ),
            if (isWide) const SizedBox(width: 60),
            if (isWide)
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
            _buildSectionContent(
              'Who We Are',
              'Custom Ware Clothes is a premier apparel customization company founded in 2015 with a passion for turning ordinary clothing into unique personal expressions. Based in New York, we\'ve grown from a small local shop to an industry leader serving clients nationwide.',
              'Our team combines artistic vision with technical expertise to deliver exceptional custom apparel solutions. We pride ourselves on sustainability, using eco-friendly materials and processes whenever possible while maintaining the highest quality standards in the industry.',
              Icons.people_outline,
            ),
          ],
        );
  }

  Widget _buildCustomPrintingSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _buildSectionContent(
                'Custom Printing Excellence',
                'We specialize in premium custom printing on all types of clothing and apparel. From logos and graphics to personalized designs, our state-of-the-art printing technology ensures vibrant, long-lasting results on everything from t-shirts and hoodies to accessories.',
                'Our expert team can transform your creative vision into wearable art with precise detail and exceptional color accuracy. Whether you need a single custom piece or bulk orders for your team or business, we deliver consistent quality across all products.',
                Icons.brush_outlined,
              ),
            ),
            if (isWide) const SizedBox(width: 60),
            if (isWide)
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
            _buildSectionContent(
              'Custom Printing Excellence',
              'We specialize in premium custom printing on all types of clothing and apparel. From logos and graphics to personalized designs, our state-of-the-art printing technology ensures vibrant, long-lasting results on everything from t-shirts and hoodies to accessories.',
              'Our expert team can transform your creative vision into wearable art with precise detail and exceptional color accuracy. Whether you need a single custom piece or bulk orders for your team or business, we deliver consistent quality across all products.',
              Icons.brush_outlined,
            ),
          ],
        );
  }

  Widget _buildQualityServiceSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (isWide)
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
            if (isWide) const SizedBox(width: 60),
            Expanded(
              child: _buildSectionContent(
                'Fast, High-Quality Service',
                'We pride ourselves on combining rapid turnaround times with exceptional quality. Our efficient production process ensures your custom orders are completed quickly without compromising on craftsmanship or attention to detail.',
                'Using industry-leading equipment and premium materials, we maintain consistent quality standards that exceed expectations. Our dedicated quality control team inspects every item to ensure perfect results, and we stand behind our work with a satisfaction guarantee.',
                Icons.rocket_launch_outlined,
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
                  image: AssetImage('assets/hoodies.jpg'),
                  fit: BoxFit.cover,
                  opacity: 0.7,
                ),
              ),
            ),
            const SizedBox(height: 30),
            _buildSectionContent(
              'Fast, High-Quality Service',
              'We pride ourselves on combining rapid turnaround times with exceptional quality. Our efficient production process ensures your custom orders are completed quickly without compromising on craftsmanship or attention to detail.',
              'Using industry-leading equipment and premium materials, we maintain consistent quality standards that exceed expectations. Our dedicated quality control team inspects every item to ensure perfect results, and we stand behind our work with a satisfaction guarantee.',
              Icons.rocket_launch_outlined,
            ),
          ],
        );
  }

  Widget _buildB2BSection(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 900;

    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _buildSectionContent(
                'B2B Solutions',
                'Custom Ware Clothes offers specialized services for businesses of all sizes. From corporate uniforms and branded merchandise to event-specific apparel, we provide comprehensive B2B solutions tailored to your company\'s unique needs.',
                'Our dedicated account managers work closely with business clients to understand their requirements and deliver consistent results across multiple orders and campaigns. We offer volume discounts, streamlined reordering, and customized fulfillment options to support your business goals.',
                Icons.business_outlined,
              ),
            ),
            if (isWide) const SizedBox(width: 60),
            if (isWide)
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
            _buildSectionContent(
              'B2B Solutions',
              'Custom Ware Clothes offers specialized services for businesses of all sizes. From corporate uniforms and branded merchandise to event-specific apparel, we provide comprehensive B2B solutions tailored to your company\'s unique needs.',
              'Our dedicated account managers work closely with business clients to understand their requirements and deliver consistent results across multiple orders and campaigns. We offer volume discounts, streamlined reordering, and customized fulfillment options to support your business goals.',
              Icons.business_outlined,
            ),
          ],
        );
  }

  Widget _buildSectionContent(
    String title,
    String paragraph1,
    String paragraph2,
    IconData icon,
  ) {
    return StatefulBuilder(
      builder: (context, setState) {
        final ValueNotifier<bool> showMore = ValueNotifier<bool>(false);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.red[200], size: 30),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: GoogleFonts.roboto(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              paragraph1,
              style: GoogleFonts.roboto(
                fontSize: 16,
                color: Colors.black,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            ValueListenableBuilder<bool>(
              valueListenable: showMore,
              builder: (context, value, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paragraph2,
                      style: GoogleFonts.roboto(
                        fontSize: 16,
                        color: Colors.grey[800],
                        height: 1.6,
                      ),
                    ),
                    if (value) ...[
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
                        showMore.value = !showMore.value;
                      },
                      icon: Icon(
                        value ? Icons.arrow_upward : Icons.arrow_forward,
                        size: 18,
                      ),
                      label: Text(value ? 'Show Less' : 'Learn More'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red[200],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}
