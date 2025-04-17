import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductTypesSelector extends StatelessWidget {
  final List<custom.Product> products;
  final List<String> selectedCategories;
  final Function(String, bool) onCategorySelected;

  const ProductTypesSelector({
    super.key,
    required this.products,
    required this.selectedCategories,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final uniqueCategories =
        products.map((p) => p.category).whereType<String>().toSet().toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            'Select Product Categories',
            style: GoogleFonts.oswald(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // List categories vertically with checkboxes
        ...uniqueCategories.map((category) {
          final isSelected = selectedCategories.contains(category);
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category,
                    style: TextStyle(color: Colors.black, fontSize: 16),
                  ),
                ),
                Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    onCategorySelected(category, value ?? false);
                  },
                  activeColor: Colors.red[200],
                  checkColor: Colors.black,
                  side: BorderSide(color: Colors.red[200]!),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}
