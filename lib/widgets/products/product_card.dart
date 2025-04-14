import 'package:custom_ware_clothes/model/product_exmple.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final bool isSelected;
  final VoidCallback onSelect;

  const ProductCard({
    required this.product,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: Card(
        color: isSelected ? Colors.red[200] : Colors.grey[800],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.checkroom, size: 50, color: Colors.red[200]),
            const SizedBox(height: 10),
            Text(
              product.name,
              style: GoogleFonts.oswald(color: Colors.red[200], fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
