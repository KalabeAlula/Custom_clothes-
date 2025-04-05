import 'package:custom_ware_clothes/Web/ProductVarinatSelector.dart';
import 'package:custom_ware_clothes/model/supabase_tables.dart';
import 'package:custom_ware_clothes/presentation/shared/widgets/CustomWidget.dart';
import 'package:custom_ware_clothes/provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomizableProductPage extends ConsumerWidget {
  const CustomizableProductPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productListAsync = ref.watch(productListProvider);
    final selectedProduct = ref.watch(selectedProductProvider);
    final selectedVariant = ref.watch(selectedVariantProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(size: 25, color: Colors.white),
        title: Text(
          'Customize Your Gear',
          style: GoogleFonts.oswald(color: Colors.white, fontSize: 25),
        ),
      ),
      body: productListAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (error, stack) => Center(
              child: Text(
                'Error loading products: $error',
                style: const TextStyle(color: Colors.white),
              ),
            ),
        data: (products) {
          if (products.isEmpty) {
            return const Center(
              child: Text(
                'No products available',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Selection Dropdown
                Text(
                  'Select Product',
                  style: GoogleFonts.oswald(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButton<Product>(
                  value: selectedProduct,
                  hint: Text(
                    'Choose a product',
                    style: GoogleFonts.oswald(color: Colors.grey),
                  ),
                  dropdownColor: Colors.black,
                  isExpanded: true,
                  items:
                      products.map((product) {
                        return DropdownMenuItem<Product>(
                          value: product,
                          child: Text(
                            product.name,
                            style: GoogleFonts.oswald(color: Colors.white),
                          ),
                        );
                      }).toList(),
                  onChanged: (product) {
                    ref.read(selectedProductProvider.notifier).state = product;
                    ref.read(selectedVariantProvider.notifier).state =
                        null; // Reset variant
                    ref.read(quantityProvider.notifier).state =
                        1; // Reset quantity
                  },
                ),
                const SizedBox(height: 16),

                // Customization Options (only shown if a product is selected)
                if (selectedProduct != null) ...[
                  buildCard(
                    child: ProductVariantSelector(product: selectedProduct),
                  ),
                  const SizedBox(height: 16),
                  buildCard(child: buildLogoUpload(ref)),
                  const SizedBox(height: 16),
                  buildCard(
                    child: buildProductPreviews(
                      ref,
                      selectedProduct,
                      selectedVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  buildAddToCartButton(
                    context,
                    ref,
                    selectedProduct,
                    selectedVariant,
                  ),
                  const SizedBox(height: 16),
                  buildCard(child: buildControlPanel(ref)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  // Placeholder for buildLogoUpload
  Widget buildLogoUpload(WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Upload Logo',
            style: GoogleFonts.oswald(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              // Implement logo upload logic here
              ScaffoldMessenger.of(ref.context).showSnackBar(
                const SnackBar(content: Text('Logo upload not implemented')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
            ),
            child: Text('Choose File', style: GoogleFonts.oswald()),
          ),
        ],
      ),
    );
  }

  // Placeholder for buildProductPreviews
  Widget buildProductPreviews(
    WidgetRef ref,
    Product product,
    ProductVariant? selectedVariant,
  ) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Product Preview',
            style: GoogleFonts.oswald(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: selectedVariant?.color ?? Colors.grey,
              borderRadius: BorderRadius.circular(8),
              image:
                  product.imageUrl.isNotEmpty
                      ? DecorationImage(
                        image: NetworkImage(product.imageUrl),
                        fit: BoxFit.cover,
                      )
                      : null,
            ),
            child: Center(
              child: Text(
                product.imageUrl.isEmpty ? 'No Image Available' : '',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Updated buildAddToCartButton
  Widget buildAddToCartButton(
    BuildContext context,
    WidgetRef ref,
    Product product,
    ProductVariant? selectedVariant,
  ) {
    final quantity = ref.watch(quantityProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ElevatedButton(
        onPressed: () {
          if (selectedVariant == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please select a variant')),
            );
            return;
          }

          if (selectedVariant.stockQuantity <= 0) {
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
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          minimumSize: const Size(double.infinity, 50),
        ),
        child: Text('Add to Cart', style: GoogleFonts.oswald(fontSize: 18)),
      ),
    );
  }

  // Placeholder for buildControlPanel
  Widget buildControlPanel(WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Control Panel',
            style: GoogleFonts.oswald(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Additional customization options can go here.',
            style: GoogleFonts.oswald(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
