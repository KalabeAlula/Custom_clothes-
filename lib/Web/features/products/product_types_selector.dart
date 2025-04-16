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
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Select Product Categories',
          style: GoogleFonts.oswald(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.red[200],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children:
              uniqueCategories.map((category) {
                final isSelected = selectedCategories.contains(category);
                return FilterChip(
                  label: Text(category),

                  selected: isSelected,
                  onSelected: (isSelected) {
                    onCategorySelected(category, isSelected);
                  },
                  selectedColor: Colors.red[200],
                  backgroundColor: Colors.black,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : Colors.red[200],
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.red[200]!),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }
}
