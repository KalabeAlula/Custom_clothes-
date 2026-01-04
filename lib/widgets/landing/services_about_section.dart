import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class ServicesAboutSection extends StatelessWidget {
  const ServicesAboutSection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "Our Services",
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: const Color.fromARGB(255, 0, 0, 0),
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              // Check if we're on a mobile screen (width less than 600)
              final isMobile = MediaQuery.of(context).size.width < 600;

              // For mobile, use a Column layout
              if (isMobile) {
                return Column(
                  children: [
                    _buildServiceCard(
                      context: context,
                      icon: Icons.print,
                      title: "Custom T-Shirt Printing",
                      description:
                          "High-quality digital and screen printing for your custom designs",
                      onTap: () {
                        print("Tapped Custom T-Shirt Printing");
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildServiceCard(
                      context: context,
                      icon: Icons.support_agent,
                      title: "Customer Services",
                      description:
                          "Dedicated support to ensure your complete satisfaction",
                      onTap: () {
                        print("Tapped Customer Services");
                      },
                    ),
                    const SizedBox(width: 16),
                    _buildServiceCard(
                      context: context,
                      icon: Icons.inventory,
                      title: "Bulk Orders",
                      description:
                          "Special rates for bulk orders and business merchandise",
                      onTap: () {
                        print("Tapped Bulk Orders");
                      },
                    ),
                    const SizedBox(width: 16),
                    _buildServiceCard(
                      context: context,
                      icon: Icons.table_chart,
                      title: "Online Comfort",
                      description:
                          "All the work is done online, so you can order from anywhere",
                      onTap: () {
                        print("Tapped Online Comfort Table");
                      },
                    ),
                  ],
                );
              } else {
                // For larger screens, keep the horizontal scrolling layout
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildServiceCard(
                        context: context,
                        icon: Icons.print,
                        title: "Custom T-Shirt Printing",
                        description:
                            "High-quality digital and screen printing for your custom designs",
                        onTap: () {
                          print("Tapped Custom T-Shirt Printing");
                        },
                      ),
                      const SizedBox(width: 16),
                      _buildServiceCard(
                        context: context,
                        icon: Icons.support_agent,
                        title: "Customer Services",
                        description:
                            "Dedicated support to ensure your complete satisfaction",
                        onTap: () {
                          print("Tapped Customer Services");
                        },
                      ),
                      const SizedBox(width: 16),
                      _buildServiceCard(
                        context: context,
                        icon: Icons.inventory,
                        title: "Bulk Orders",
                        description:
                            "Special rates for bulk orders and business merchandise",
                        onTap: () {
                          print("Tapped Bulk Orders");
                        },
                      ),
                      const SizedBox(width: 16),
                      _buildServiceCard(
                        context: context,
                        icon: Icons.table_chart,
                        title: "Online Comfort",
                        description:
                            "All the work is done online, so you can order from anywhere",
                        onTap: () {
                          print("Tapped Online Comfort Table");
                        },
                      ),
                    ],
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 48),
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/logo-transparent.png',
                  width: 150,
                  height: 150,
                ),
                const SizedBox(height: 16),
                Text(
                  "About Us",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 0, 0, 0),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "With over a decade of experience in the printing industry, we specialize in delivering high-quality custom printed apparel. Our state-of-the-art printing facility ensures that your designs are reproduced with precision and vibrancy on every garment.",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: const Color.fromARGB(255, 0, 0, 0),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {
                        context.go('/contacts');
                      },
                      icon: Icon(Icons.phone, color: Colors.red[200]),
                      label: Text(
                        "Contact Us",
                        style: TextStyle(color: Colors.red[200]),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.go('/about');
                      },
                      icon: Icon(Icons.email, color: Colors.red[200]),
                      label: Text(
                        "Learn More",
                        style: TextStyle(color: Colors.red[200]),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.red[200]!),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Container(
      width: MediaQuery.of(context).size.width < 600 ? double.infinity : 300,
      child: Card(
        elevation: 4,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        surfaceTintColor: Colors.white,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50], // Very light red background
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 40, color: Colors.red[200]),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
