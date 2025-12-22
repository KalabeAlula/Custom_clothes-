import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';
import 'package:custom_ware_clothes/Web/Screens/contact/widgets/index.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';
import 'package:google_fonts/google_fonts.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({Key? key}) : super(key: key);

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  @override
  Widget build(BuildContext context) {
    // Get screen width for responsive layout
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    // Check if we're in mobile view - hide drawer since bottom nav bar handles navigation
    final isMobileNav = ResponsiveUtils.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      // Only show drawer on desktop - mobile uses bottom nav bar
      drawer: isMobileNav ? null : const AppDrawer(),
      endDrawer: const CartDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const LandingNavBar(),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 24,
                  vertical: isMobile ? 24 : 40,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact Us',
                      style: GoogleFonts.roboto(
                        fontSize: isMobile ? 28 : 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Get in touch with our team',
                      style: GoogleFonts.roboto(
                        fontSize: isMobile ? 16 : 18,
                        color: Colors.grey[400],
                      ),
                    ),
                    const SizedBox(height: 60),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth > 900;

                        return isWide
                            ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SocialSection(isWide: isWide),
                                const SizedBox(width: 60),
                                const Expanded(child: ContactForm()),
                              ],
                            )
                            : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SocialSection(isWide: isWide),
                                const SizedBox(height: 40),
                                const ContactForm(),
                              ],
                            );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
