import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ImageControls extends StatelessWidget {
  final Function(double, double) onMove;
  final Function(double) onResize;

  const ImageControls({
    super.key,
    required this.onMove,
    required this.onResize,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Adjust Logo Position & Size',
          style: GoogleFonts.oswald(fontSize: 16, color: Colors.white),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_upward, color: Colors.white),
              onPressed: () => onMove(0, -10),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => onMove(-10, 0),
            ),
            const SizedBox(width: 60),
            IconButton(
              icon: const Icon(Icons.arrow_forward, color: Colors.white),
              onPressed: () => onMove(10, 0),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_downward, color: Colors.white),
              onPressed: () => onMove(0, 10),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.zoom_out, color: Colors.white),
              onPressed: () => onResize(-10),
            ),
            const SizedBox(width: 30),
            IconButton(
              icon: const Icon(Icons.zoom_in, color: Colors.white),
              onPressed: () => onResize(10),
            ),
          ],
        ),
      ],
    );
  }
}
