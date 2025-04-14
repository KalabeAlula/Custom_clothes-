import 'package:custom_ware_clothes/Provider/product_type_provider_example.dart';
import 'package:custom_ware_clothes/model/product_exmple.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Widget buildCard({required Widget child}) {
  return Card(
    color: Colors.grey[850],
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 4,
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

Widget buildProductDropdown(WidgetRef ref, List<Product> products) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Product Type:',
        style: TextStyle(
          fontFamily: 'Mona Sans',
          color: Colors.white,
          fontSize: 20,
        ),
      ),
      const SizedBox(height: 8),
      DropdownButton<Product>(
        value: ref.watch(selectedProductProvider),
        isExpanded: true,
        dropdownColor: Colors.grey[800],
        style: const TextStyle(fontFamily: 'Mona Sans', color: Colors.white),
        items:
            products
                .map(
                  (product) => DropdownMenuItem(
                    value: product,
                    child: Text(product.name),
                  ),
                )
                .toList(),
        onChanged:
            (product) =>
                ref.read(selectedProductProvider.notifier).state = product,
        underline: Container(),
      ),
    ],
  );
}
