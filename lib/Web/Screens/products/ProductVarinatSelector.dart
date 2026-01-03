import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/model/product.dart';
import 'package:custom_ware_clothes/model/productVarinat.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProductVariantSelector extends ConsumerStatefulWidget {
  final Product product;

  const ProductVariantSelector({Key? key, required this.product})
    : super(key: key);

  @override
  ConsumerState<ProductVariantSelector> createState() =>
      _ProductVariantSelectorState();
}

class _ProductVariantSelectorState
    extends ConsumerState<ProductVariantSelector> {
  late TextEditingController quantityController;

  @override
  void initState() {
    super.initState();
    final quantity = ref.read(quantityProvider);
    quantityController = TextEditingController(text: quantity.toString());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    updateQuantityController();
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  void updateQuantityController() {
    final quantity = ref.read(quantityProvider);
    quantityController.text = quantity.toString();
  }

  void handleTextQuantityChange(String value) {
    if (value.isEmpty) return;

    try {
      final newQuantity = int.parse(value);
      handleQuantityChange(newQuantity);
    } catch (e) {
      // Reset to previous valid quantity if input is not a number
      updateQuantityController();
    }
  }

  void handleQuantityChange(int newQuantity) {
    final selectedVariant = ref.read(selectedVariantProvider);
    final maxQuantity = selectedVariant?.stockQuantity ?? 100;

    if (newQuantity >= 1 && newQuantity <= maxQuantity) {
      ref.read(quantityProvider.notifier).state = newQuantity;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fetch the product variants
    final variantsAsync = ref.watch(productVariantsProvider(widget.product.id));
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
      updateQuantityController();
    }

    void addToCart() async {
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

      try {
        final errorMessage = await ref
            .read(cartProvider.notifier)
            .addToCart(
              widget.product.id,
              selectedVariant.id,
              quantity,
              null, // Custom price, if applicable
            );

        // Check if there was an insufficient stock error
        if (errorMessage != null) {
          if (errorMessage.contains('Insufficient stock')) {
            // Create error info map
            final errorInfo = {
              'error': 'insufficient_stock',
              'productId': widget.product.id,
              'variantId': selectedVariant.id,
              'requestedQuantity': quantity,
              'availableStock': 0, // We don't have the actual value
            };

            // Show insufficient stock dialog
            if (mounted) {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text(
                        'Insufficient Stock',
                        style: TextStyle(
                          color: Colors.red[200],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sorry, we don\'t have enough stock to fulfill your request.',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Available: ${errorInfo['availableStock']}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          Text(
                            'Requested: ${errorInfo['requestedQuantity']}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Would you like us to notify you when more stock becomes available?',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Maybe Later'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            // Redirect to contact page
                            context.go('/contacts');
                          },
                          child: const Text('Contact Us'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red[200],
                          ),
                        ),
                      ],
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.red[200]!, width: 2),
                      ),
                    ),
              );
            }
          } else {
            // Show generic error message
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(errorMessage)));
          }
          return;
        }

        // Reset selections on success
        ref.read(selectedVariantProvider.notifier).state = null;
        ref.read(quantityProvider.notifier).state = 1;
        updateQuantityController();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Added to cart successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error adding to cart: $e')));
      }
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
                          ? () {
                            handleQuantityChange(quantity - 1);
                            updateQuantityController();
                          }
                          : null,
                  color: quantity > 1 ? null : Colors.grey,
                ),
                Container(
                  width: 50,
                  alignment: Alignment.center,
                  child: TextField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: handleTextQuantityChange,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed:
                      quantity < maxQuantity
                          ? () {
                            handleQuantityChange(quantity + 1);
                            updateQuantityController();
                          }
                          : null,
                  color: quantity < maxQuantity ? null : Colors.grey,
                ),
                const Spacer(),
                CustomButton(text: 'Add to Cart', onTap: addToCart),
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
