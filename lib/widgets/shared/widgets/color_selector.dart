import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/shared/widgets/color_picker.dart';

class ColorSelector extends StatelessWidget {
  final List<Color> selectedColors;
  final Function(Color) onColorAdded;
  final Function(Color) onColorRemoved;

  const ColorSelector({
    Key? key,
    required this.selectedColors,
    required this.onColorAdded,
    required this.onColorRemoved,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Colors',
          style: GoogleFonts.oswald(color: Colors.red[200], fontSize: 18),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children:
              selectedColors
                  .map(
                    (color) => Chip(
                      backgroundColor: Colors.grey[800],
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            color.toHex(),
                            style: GoogleFonts.oswald(color: Colors.red[200]),
                          ),
                        ],
                      ),
                      deleteIcon: Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.red[200],
                      ),
                      onDeleted: () => onColorRemoved(color),
                    ),
                  )
                  .toList(),
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () async {
            final pickedColor = await _showColorPickerDialog(context);
            if (pickedColor != null) onColorAdded(pickedColor);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
          ),
          child: Text(
            'Add Color',
            style: GoogleFonts.oswald(color: Colors.red[200]),
          ),
        ),
      ],
    );
  }

  Future<Color?> _showColorPickerDialog(BuildContext context) async {
    Color selectedColor = Colors.white;
    return await showDialog<Color>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Pick a Color',
              style: GoogleFonts.oswald(color: Colors.red[200]),
            ),
            content: SingleChildScrollView(
              child: ColorPicker(
                pickerColor: selectedColor,
                onColorChanged: (color) => selectedColor = color,
              ),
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
                onPressed: () => Navigator.pop(context, selectedColor),
                child: Text(
                  'Select',
                  style: GoogleFonts.oswald(color: Colors.red[200]),
                ),
              ),
            ],
          ),
    );
  }
}

extension HexColor on Color {
  String toHex() {
    return '#${value.toRadixString(16).substring(2).toUpperCase()}';
  }
}
