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
          'Adjust Your Logo',
          style: GoogleFonts.oswald(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        // Position controls
        const Text(
          'Position',
          style: TextStyle(fontSize: 16, color: Colors.black),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Tooltip(
              message: 'Move logo up',
              child: IconButton(
                icon: const Icon(Icons.arrow_upward, color: Colors.black),
                onPressed: () => onMove(0, -10),
              ),
            ),
            Column(
              children: [
                Tooltip(
                  message: 'Move logo left',
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => onMove(-10, 0),
                  ),
                ),
                const SizedBox(width: 48, height: 48),
                Tooltip(
                  message: 'Move logo right',
                  child: IconButton(
                    icon: const Icon(Icons.arrow_forward, color: Colors.black),
                    onPressed: () => onMove(10, 0),
                  ),
                ),
              ],
            ),
            Tooltip(
              message: 'Move logo down',
              child: IconButton(
                icon: const Icon(Icons.arrow_downward, color: Colors.black),
                onPressed: () => onMove(0, 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Size controls
        const Text('Size', style: TextStyle(fontSize: 16, color: Colors.black)),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Tooltip(
              message: 'Decrease logo size',
              child: IconButton(
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.black,
                ),
                onPressed: () => onResize(-5),
              ),
            ),
            const SizedBox(width: 16),
            Tooltip(
              message: 'Increase logo size',
              child: IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Colors.black),
                onPressed: () => onResize(5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Your logo adjustments will be saved after payment.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.red,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }
}
