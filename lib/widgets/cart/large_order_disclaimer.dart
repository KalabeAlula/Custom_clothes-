import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/utils/currency_formatter.dart';

class LargeOrderDisclaimer extends StatelessWidget {
  final int totalItems;
  final double totalPrice;

  const LargeOrderDisclaimer({
    Key? key,
    required this.totalItems,
    required this.totalPrice,
  }) : super(key: key);

  bool get isLargeOrder => totalItems > 50;

  @override
  Widget build(BuildContext context) {
    if (!isLargeOrder) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[700]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.amber[900]),
              const SizedBox(width: 8),
              Text(
                'Large Order Policy',
                style: GoogleFonts.oswald(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'For orders with more than 50 items, only 50% payment is required now. The remaining balance will be due upon delivery.',
            style: TextStyle(
              color: Colors.amber[900],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total now: ${CurrencyFormatter.formatCurrency(totalPrice * 0.5)}',
            style: TextStyle(
              color: Colors.amber[900],
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
