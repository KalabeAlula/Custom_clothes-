import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart'
    as viewModel;

class StockTable extends ConsumerWidget {
  final List<custom.ProductVariant> variants;
  final Map<int, String> productMap;

  const StockTable({
    super.key,
    required this.variants,
    required this.productMap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Expanded(
      child: SingleChildScrollView(
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[800]!,
          ),
          dataRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[900]!,
          ),
          columns: [
            DataColumn(
              label: Text(
                'PRODUCT',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'COLOR',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'SIZE',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'QUANTITY',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'ACTIONS',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
          ],
          rows:
              variants.map((variant) {
                final productName = productMap[variant.productId] ?? 'Unknown';
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        productName,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Container(width: 20, height: 20, color: variant.color),
                    ),
                    DataCell(
                      Text(
                        variant.size,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        variant.stockQuantity.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white),
                        onPressed:
                            () => _showEditStockDialog(context, ref, variant),
                      ),
                    ),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }

  Future<void> _showEditStockDialog(
    BuildContext context,
    WidgetRef ref,
    custom.ProductVariant variant,
  ) async {
    final controller = TextEditingController(
      text: variant.stockQuantity.toString(),
    );
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Edit Stock for ${variant.size} (${variant.color.toHex()})',
              style: GoogleFonts.oswald(),
            ),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'New Quantity'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: GoogleFonts.oswald()),
              ),
              TextButton(
                onPressed: () async {
                  final newQuantity = int.tryParse(controller.text);
                  if (newQuantity != null && newQuantity >= 0) {
                    final updatedVariant = variant.copyWith(
                      stockQuantity: newQuantity,
                    );
                    await ref
                        .read(viewModel.productVariantViewModelProvider)
                        .updateProductVariant(updatedVariant);
                    Navigator.pop(context);
                    ref.refresh(productVariantsProvider(0)); // Refresh data
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a valid quantity'),
                      ),
                    );
                  }
                },
                child: Text('Save', style: GoogleFonts.oswald()),
              ),
            ],
          ),
    );
  }
}
