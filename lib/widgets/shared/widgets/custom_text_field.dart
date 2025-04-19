import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;
  final int maxLines;
  final Color? textColor;
  final Color? fillColor;

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.label,
    this.keyboardType,
    this.maxLines = 1,
    this.textColor,
    this.fillColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final actualTextColor = textColor ?? Colors.red[200];
    final actualFillColor = fillColor ?? Colors.black;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: TextStyle(color: actualTextColor),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.oswald(color: actualTextColor),
          filled: true,
          fillColor: actualFillColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        validator:
            (value) => (value == null || value.isEmpty) ? 'Enter $label' : null,
      ),
    );
  }
}
