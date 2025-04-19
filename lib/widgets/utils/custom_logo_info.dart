import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomLogoInfo extends StatelessWidget {
  const CustomLogoInfo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkForCustomLogo(),
      builder: (context, snapshot) {
        final hasCustomLogo = snapshot.data ?? false;
        if (hasCustomLogo) {
          return Container(
            margin: const EdgeInsets.only(bottom: 24),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red[900]!.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      'Custom Logo Information',
                      style: GoogleFonts.oswald(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'You have uploaded a custom logo for your products. This logo will be permanently saved with your order after successful payment.',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Future<bool> _checkForCustomLogo() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) return false;

      final customLogoView = CustomLogoView();
      final unpaidLogos = await customLogoView.getUnpaidLogos(currentUser.id);

      return unpaidLogos.isNotEmpty;
    } catch (e) {
      print('Error checking for custom logo: $e');
      return false;
    }
  }
}
