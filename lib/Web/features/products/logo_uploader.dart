import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';

class LogoUploader extends StatelessWidget {
  final VoidCallback onPickImage;

  const LogoUploader({super.key, required this.onPickImage});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Upload Your Logo',
          style: GoogleFonts.oswald(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.red[200],
          ),
        ),
        const SizedBox(height: 8),
        CustomButton(text: 'Choose File', onTap: onPickImage),
        const SizedBox(height: 4),
        const Text(
          'Recommended: PNG or JPG, max 5MB',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}
