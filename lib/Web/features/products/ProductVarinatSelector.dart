import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/model/product.dart';
import 'package:custom_ware_clothes/model/productVarinat.dart';
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductVariantSelector extends ConsumerWidget {
  final Product product;

  const ProductVariantSelector({Key? key, required this.product})
    : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Fetch the product variants
    final variantsAsync = ref.watch(productVariantsProvider(product.id));
    final selectedVariant = ref.watch(selectedVariantProvider);
    final quantity = ref.watch(quantityProvider);

    // Determine max quantity based on the selected variant's stock
    final maxQuantity = selectedVariant?.stockQuantity ?? 100;
    final isStockLimited = selectedVariant?.stockQuantity != null;
    final isOutOfStock =
        selectedVariant != null && selectedVariant.stockQuantity <= 0;

    void handleVariantChange(ProductVariant? variant) {
      ref.read(selectedVariantProvider.notifier).state = variant;
      ref.read(quantityProvider.notifier).state =
          1; // Reset quantity on variant change
    }

    void handleQuantityChange(int newQuantity) {
      if (newQuantity >= 1 && newQuantity <= maxQuantity) {
        ref.read(quantityProvider.notifier).state = newQuantity;
      }
    }

    void addToCart() {
      if (selectedVariant == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a variant')),
        );
        return;
      }

      if (isOutOfStock) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selected variant is out of stock')),
        );
        return;
      }

      ref
          .read(cartProvider.notifier)
          .addToCart(
            product.id,
            selectedVariant.id,
            quantity,
            null, // Custom price, if applicable
          );

      // Reset selections
      ref.read(selectedVariantProvider.notifier).state = null;
      ref.read(quantityProvider.notifier).state = 1;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to cart successfully')),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Variants Section
          const Text(
            'Select Variant',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          variantsAsync.when(
            data: (variants) {
              if (variants.isEmpty) {
                return const Text(
                  'No variants available',
                  style: TextStyle(color: Colors.grey),
                );
              }
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    variants.map((variant) {
                      return FilterChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: variant.color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      selectedVariant == variant
                                          ? Colors.black
                                          : Colors.grey,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('${variant.color.toHex()} - ${variant.size}'),
                          ],
                        ),
                        selected: selectedVariant == variant,
                        onSelected:
                            (isSelected) => handleVariantChange(
                              isSelected ? variant : null,
                            ),
                        selectedColor: Colors.grey[200],
                      );
                    }).toList(),
              );
            },
            loading: () => const CircularProgressIndicator(),
            error:
                (error, _) => Text(
                  'Error loading variants: $error',
                  style: const TextStyle(color: Colors.red),
                ),
          ),

          if (selectedVariant != null) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Quantity',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (isStockLimited)
                  Text(
                    'Available: ${selectedVariant.stockQuantity}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed:
                      quantity > 1
                          ? () => handleQuantityChange(quantity - 1)
                          : null,
                  color: quantity > 1 ? null : Colors.grey,
                ),
                Container(
                  width: 50,
                  alignment: Alignment.center,
                  child: Text(
                    quantity.toString(),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed:
                      quantity < maxQuantity
                          ? () => handleQuantityChange(quantity + 1)
                          : null,
                  color: quantity < maxQuantity ? null : Colors.grey,
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: addToCart,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  child: const Text('Add to Cart'),
                ),
              ],
            ),
          ],

          if (isOutOfStock)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                'Out of Stock',
                style: TextStyle(color: Colors.red[700]),
              ),
            ),
        ],
      ),
    );
  }
}
