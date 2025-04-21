import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class SocialSection extends StatelessWidget {
  final bool isWide;

  const SocialSection({Key? key, required this.isWide}) : super(key: key);

  Future<void> _launchUrl(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch the link')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: isWide ? 300 : double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connect With Us',
            style: GoogleFonts.roboto(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 24),
          _buildSocialItem(
            context: context,
            icon: FontAwesomeIcons.instagram,
            title: 'Instagram',
            subtitle: '@customwareclothes',
            url: 'https://instagram.com/customwareclothes',
          ),
          const SizedBox(height: 16),
          _buildSocialItem(
            context: context,
            icon: FontAwesomeIcons.facebook,
            title: 'Facebook',
            subtitle: 'Custom Ware Clothes',
            url: 'https://facebook.com/customwareclothes',
          ),
          const SizedBox(height: 16),
          _buildSocialItem(
            context: context,
            icon: FontAwesomeIcons.twitter,
            title: 'Twitter',
            subtitle: '@customwareclothes',
            url: 'https://twitter.com/customwareclothes',
          ),
          const SizedBox(height: 16),
          _buildSocialItem(
            context: context,
            icon: FontAwesomeIcons.linkedin,
            title: 'LinkedIn',
            subtitle: 'Custom Ware Clothes',
            url: 'https://linkedin.com/company/customwareclothes',
          ),
          const SizedBox(height: 32),
          Text(
            'Business Hours',
            style: GoogleFonts.roboto(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Monday - Friday: 9:00 AM - 6:00 PM\nSaturday: 10:00 AM - 4:00 PM\nSunday: Closed',
            style: GoogleFonts.roboto(
              fontSize: 16,
              color: Colors.grey[400],
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Phone: +251-942-120-480',
            style: GoogleFonts.roboto(
              fontSize: 16,
              color: Colors.grey[400],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required String url,
  }) {
    return InkWell(
      onTap: () => _launchUrl(context, url),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[800]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            FaIcon(icon, color: Colors.red[200], size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      color: Colors.grey[400],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
