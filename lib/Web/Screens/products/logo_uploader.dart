import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';

class LogoUploader extends StatelessWidget {
  final VoidCallback onPickImage;
  final bool hasUploadedLogo;

  const LogoUploader({
    super.key,
    required this.onPickImage,
    this.hasUploadedLogo = false,
  });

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
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        hasUploadedLogo
            ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Colors.green, size: 18),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Logo uploaded - you can change it if needed',
                    style: TextStyle(fontSize: 14, color: Colors.black),
                  ),
                ),
              ],
            )
            : CustomButton(text: 'Choose File', onTap: onPickImage),
        const SizedBox(height: 8),
        const Text(
          'Recommended: PNG or JPG, max 5MB',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.red.withOpacity(0.5)),
            borderRadius: BorderRadius.circular(4),
            color: Colors.red.withOpacity(0.1),
          ),
          child: const Text(
            'Your logo will be saved temporarily until payment is complete. After successful payment, your logo and customizations will be permanently stored.',
            style: TextStyle(fontSize: 12, color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
