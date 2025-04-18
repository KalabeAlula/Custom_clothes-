import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'stock_table.dart';

// Define the search term provider
final searchTermProvider = StateProvider<String>((ref) => '');

// Define a provider to fetch all product variants
final allProductVariantsProvider = FutureProvider<List<custom.ProductVariant>>((
  ref,
) async {
  final productVariantViewModel = ref.read(productVariantViewModelProvider);
  return await productVariantViewModel.getAllProductVariants();
});

class StockManagementTab extends ConsumerStatefulWidget {
  const StockManagementTab({super.key});

  @override
  _StockManagementTabState createState() => _StockManagementTabState();
}

class _StockManagementTabState extends ConsumerState<StockManagementTab> {
  @override
  Widget build(BuildContext context) {
    return ref
        .watch(productListProvider)
        .when(
          data: (products) {
            final productMap = {
              for (var product in products) product.id: product.name,
            };
            return ref
                .watch(allProductVariantsProvider)
                .when(
                  data: (variants) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              spreadRadius: 2,
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                'Stock Management',
                                style: GoogleFonts.roboto(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[200],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                              ),
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Search products...',
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    color: Colors.grey,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: BorderSide(
                                      color: Colors.red[200]!,
                                      width: 2,
                                    ),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey[50],
                                ),
                                onChanged: (value) {
                                  ref.read(searchTermProvider.notifier).state =
                                      value.toLowerCase();
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(child: _buildProductVariantList()),
                          ],
                        ),
                      ),
                    );
                  },
                  loading:
                      () => const Center(
                        child: CircularProgressIndicator(color: Colors.red),
                      ),
                  error:
                      (error, stack) => Center(
                        child: Text(
                          'Error: $error',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                );
          },
          loading:
              () => const Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
          error:
              (error, stack) => Center(
                child: Text(
                  'Error: $error',
                  style: TextStyle(color: Colors.red),
                ),
              ),
        );
  }

  Widget _buildProductVariantList() {
    final searchTerm = ref.watch(searchTermProvider);
    final productVariantsAsync = ref.watch(allProductVariantsProvider);
    return productVariantsAsync.when(
      data: (allVariants) {
        final List<custom.ProductVariant> filteredVariants;

        if (searchTerm.isEmpty) {
          filteredVariants = allVariants;
        } else {
          filteredVariants =
              allVariants.where((variant) {
                // First get the product for this variant
                final productsAsync = ref.read(productListProvider);
                if (productsAsync is AsyncData<List<custom.Product>>) {
                  final products = productsAsync.value;
                  final product = products.firstWhere(
                    (p) => p.id == variant.productId,
                    orElse:
                        () => custom.Product(
                          id: 0,
                          name: '',
                          description: '',
                          price: 0,
                          imageUrl: '',
                          availableColors: [],
                          sizes: [],
                          createdAt: DateTime.now(),
                          category: null,
                          stockQuantity: 0,
                        ),
                  );

                  // Search in product name or variant details
                  return product.name.toLowerCase().contains(searchTerm) ||
                      variant.color.toHex().toLowerCase().contains(
                        searchTerm,
                      ) ||
                      variant.size.toLowerCase().contains(searchTerm);
                }
                return false;
              }).toList();
        }

        if (filteredVariants.isEmpty) {
          return Center(
            child: Text(
              'No product variants found',
              style: GoogleFonts.roboto(color: Colors.grey[600]),
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredVariants.length,
          itemBuilder: (context, index) {
            final variant = filteredVariants[index];
            return _buildVariantItem(variant, context);
          },
        );
      },
      loading:
          () =>
              const Center(child: CircularProgressIndicator(color: Colors.red)),
      error:
          (error, _) => Center(
            child: Text(
              'Error loading variants: $error',
              style: GoogleFonts.roboto(color: Colors.red),
            ),
          ),
    );
  }

  Widget _buildVariantItem(
    custom.ProductVariant variant,
    BuildContext context,
  ) {
    final productsAsync = ref.watch(productListProvider);
    return productsAsync.when(
      data: (products) {
        final product = products.firstWhere(
          (p) => p.id == variant.productId,
          orElse:
              () => custom.Product(
                id: 0,
                name: '',
                description: '',
                price: 0,
                imageUrl: '',
                availableColors: [],
                sizes: [],
                createdAt: DateTime.now(),
                category: null,
                stockQuantity: 0,
              ),
        );

        if (product.id == 0) {
          return const SizedBox.shrink(); // Product not found
        }

        final bool isLowStock = variant.stockQuantity < 5;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isLowStock ? Colors.red[100]! : Colors.grey[200]!,
            ),
          ),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(width: 60, height: 60, color: variant.color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: GoogleFonts.roboto(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Size: ${variant.size}',
                        style: GoogleFonts.roboto(color: Colors.grey[700]),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Stock: ',
                            style: GoogleFonts.roboto(color: Colors.grey[700]),
                          ),
                          Text(
                            '${variant.stockQuantity}',
                            style: GoogleFonts.roboto(
                              fontWeight: FontWeight.bold,
                              color: isLowStock ? Colors.red : Colors.green,
                            ),
                          ),
                          if (isLowStock)
                            Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.warning_amber_rounded,
                                color: Colors.red[300],
                                size: 16,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showUpdateStockDialog(variant, context),
                      icon: const Icon(
                        Icons.edit,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: Text(
                        'Update',
                        style: GoogleFonts.roboto(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[200],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
      loading:
          () =>
              const Center(child: CircularProgressIndicator(color: Colors.red)),
      error:
          (error, _) => Center(
            child: Text(
              'Error loading product: $error',
              style: GoogleFonts.roboto(color: Colors.red),
            ),
          ),
    );
  }

  void _showUpdateStockDialog(
    custom.ProductVariant variant,
    BuildContext context,
  ) {
    final quantityController = TextEditingController(
      text: variant.stockQuantity.toString(),
    );

    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(
              'Update Stock',
              style: GoogleFonts.roboto(
                fontWeight: FontWeight.bold,
                color: Colors.red[200],
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: quantityController,
                  decoration: InputDecoration(
                    labelText: 'Quantity',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.red[200]!, width: 2),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.roboto(color: Colors.grey[700]),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final newQuantity = int.tryParse(quantityController.text);
                  if (newQuantity != null) {
                    _updateVariantStock(variant, newQuantity);
                    Navigator.pop(dialogContext);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[200],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'Save',
                  style: GoogleFonts.roboto(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  void _updateVariantStock(custom.ProductVariant variant, int newQuantity) {
    try {
      // Now we use the actual productVariantViewModel to update stock
      ref
          .read(productVariantViewModelProvider)
          .updateProductVariant(variant.copyWith(stockQuantity: newQuantity));

      // Refresh the variants list after update
      ref.refresh(allProductVariantsProvider);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Stock updated successfully')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating stock: $e')));
    }
  }
}
