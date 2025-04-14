import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onPickImage,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white54),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          icon: const Icon(Icons.upload, size: 20),
          label: Text(
            'Choose File',
            style: GoogleFonts.roboto(color: Colors.white),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Recommended: PNG or JPG, max 5MB',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }
}
