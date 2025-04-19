import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SizeSelector extends StatelessWidget {
  final List<String> selectedSizes;
  final Function(String) onSizeAdded;
  final Function(String) onSizeRemoved;
  final bool isHat;

  const SizeSelector({
    Key? key,
    required this.selectedSizes,
    required this.onSizeAdded,
    required this.onSizeRemoved,
    required this.isHat,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sizes',
          style: GoogleFonts.oswald(color: Colors.red[200], fontSize: 18),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children:
              selectedSizes
                  .map(
                    (size) => Chip(
                      label: Text(
                        size,
                        style: GoogleFonts.oswald(color: Colors.red[200]),
                      ),
                      backgroundColor: Colors.grey[800],
                      deleteIcon:
                          !isHat
                              ? Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.red[200],
                              )
                              : null,
                      onDeleted: !isHat ? () => onSizeRemoved(size) : null,
                    ),
                  )
                  .toList(),
        ),
        if (!isHat) ...[
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () async {
              final newSize = await _showSizeInputDialog(context);
              if (newSize != null && newSize.isNotEmpty) onSizeAdded(newSize);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            child: Text(
              'Add Size',
              style: GoogleFonts.oswald(color: Colors.red[200]),
            ),
          ),
        ],
      ],
    );
  }

  Future<String?> _showSizeInputDialog(BuildContext context) async {
    final controller = TextEditingController();
    return await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Add Size',
              style: GoogleFonts.oswald(color: Colors.red[200]),
            ),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(hintText: 'Enter size'),
              style: const TextStyle(color: Colors.black),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.oswald(color: Colors.red[200]),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: Text(
                  'Add',
                  style: GoogleFonts.oswald(color: Colors.red[200]),
                ),
              ),
            ],
          ),
    );
  }
}
