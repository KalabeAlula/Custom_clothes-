import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PriceSummary extends StatelessWidget {
  final int totalItems;
  final double totalPrice;

  const PriceSummary({
    Key? key,
    required this.totalItems,
    required this.totalPrice,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Items: $totalItems',
              style: GoogleFonts.oswald(fontSize: 16, color: Colors.red[200]),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Price:',
              style: GoogleFonts.oswald(fontSize: 18, color: Colors.red[200]),
            ),
          ],
        ),
        Text(
          '\$${totalPrice.toStringAsFixed(2)}',
          style: GoogleFonts.oswald(fontSize: 18, color: Colors.red[200]),
        ),
      ],
    );
  }
}
