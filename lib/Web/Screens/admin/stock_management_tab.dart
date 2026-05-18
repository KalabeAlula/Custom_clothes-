import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

// -----------------------------------------------------------------------------
// Providers
// -----------------------------------------------------------------------------

// Local provider for search term
final searchTermProvider = StateProvider<String>((ref) => '');

// Filter provider: 'All', 'Low Stock', 'Out of Stock'
final filterProvider = StateProvider<String>((ref) => 'All');

// Stream Provider for real-time stock updates
final allProductVariantsStreamProvider =
    StreamProvider<List<custom.ProductVariant>>((ref) {
      final productVariantViewModel = ref.watch(
        productVariantViewModelProvider,
      );
      return productVariantViewModel.getAllProductVariantsStream();
    });

// -----------------------------------------------------------------------------
// StockManagementTab Widget
// -----------------------------------------------------------------------------

class StockManagementTab extends ConsumerStatefulWidget {
  const StockManagementTab({super.key});

  @override
  ConsumerState<StockManagementTab> createState() => _StockManagementTabState();
}

class _StockManagementTabState extends ConsumerState<StockManagementTab> {
  // Optimistic local overrides: variantId -> stockQuantity
  final Map<int, int> _stockOverrides = {};

  @override
  Widget build(BuildContext context) {
    // We listen to the stream of variants
    final variantsAsync = ref.watch(allProductVariantsStreamProvider);
    // We also need products to resolve names/images
    final productsAsync = ref.watch(productListProvider);

    return Scaffold(
      backgroundColor:
          Colors.transparent, // Assumes parent background is handled
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Section ---
            _buildHeader(ref),
            const SizedBox(height: 24),
            // --- Controls Section ---
            _buildControls(ref),
            const SizedBox(height: 24),
            // --- Data Table Section ---
            Expanded(
              child: variantsAsync.when(
                data: (variants) {
                  return productsAsync.when(
                    data: (products) {
                      // Apply optimistic overrides on top of stream data
                      final patched =
                          variants.map((v) {
                            if (_stockOverrides.containsKey(v.id)) {
                              return v.copyWith(
                                stockQuantity: _stockOverrides[v.id]!,
                              );
                            }
                            return v;
                          }).toList();
                      final searchTerm = ref.watch(searchTermProvider);
                      final filter = ref.watch(filterProvider);
                      return _buildStockTable(
                        patched,
                        products,
                        searchTerm,
                        filter,
                      );
                    },
                    loading:
                        () => const Center(
                          child: CircularProgressIndicator(color: Colors.red),
                        ),
                    error:
                        (e, s) =>
                            Center(child: Text('Error loading products: $e')),
                  );
                },
                loading:
                    () => const Center(
                      child: CircularProgressIndicator(color: Colors.red),
                    ),
                error: (e, s) => Center(child: Text('Error loading stock: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock Management',
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage your inventory in real-time',
              style: GoogleFonts.outfit(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
        // Stats Summary (optional, adds modern touch)
        ref
            .watch(allProductVariantsStreamProvider)
            .when(
              data: (variants) {
                final lowStock =
                    variants
                        .where(
                          (v) => v.stockQuantity < 10 && v.stockQuantity > 0,
                        )
                        .length;
                final outOfStock =
                    variants.where((v) => v.stockQuantity == 0).length;
                return Row(
                  children: [
                    _buildStatCard(
                      'Low Stock',
                      lowStock.toString(),
                      Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      'Out of Stock',
                      outOfStock.toString(),
                      Colors.red,
                    ),
                  ],
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
      ],
    );
  }

  Widget _buildControls(WidgetRef ref) {
    final currentFilter = ref.watch(filterProvider);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // --- Search Bar ---
          Expanded(
            flex: 2,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search products, color or size...',
                hintStyle: GoogleFonts.outfit(color: Colors.grey[400]),
                prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[50],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),
              ),
              style: GoogleFonts.outfit(),
              onChanged: (value) {
                ref.read(searchTermProvider.notifier).state =
                    value.toLowerCase();
              },
            ),
          ),
          const SizedBox(width: 24),
          // --- Filters ---
          Row(
            children: [
              _buildFilterChip('All', currentFilter == 'All', ref),
              const SizedBox(width: 8),
              _buildFilterChip('Low Stock', currentFilter == 'Low Stock', ref),
              const SizedBox(width: 8),
              _buildFilterChip(
                'Out of Stock',
                currentFilter == 'Out of Stock',
                ref,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockTable(
    List<custom.ProductVariant> variants,
    List<custom.Product> products,
    String searchTerm,
    String filter,
  ) {
    // Filter Logic
    final filtered =
        variants.where((variant) {
          // 1. Resolve product
          final product = products.firstWhere(
            (p) => p.id == variant.productId,
            orElse: () => _emptyProduct(),
          );
          if (product.id == 0) return false;

          // 2. Apply Search
          final matchesSearch =
              product.name.toLowerCase().contains(searchTerm) ||
              variant.size.toLowerCase().contains(searchTerm) ||
              variant.color.toHex().toLowerCase().contains(searchTerm);

          if (!matchesSearch) return false;

          // 3. Apply Category Filter
          if (filter == 'Low Stock')
            return variant.stockQuantity < 10 && variant.stockQuantity > 0;
          if (filter == 'Out of Stock') return variant.stockQuantity == 0;

          return true;
        }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              'No items found',
              style: GoogleFonts.outfit(fontSize: 18, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Table Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Expanded(flex: 3, child: _headerText('Product')),
                Expanded(flex: 2, child: _headerText('Variant (Color/Size)')),
                Expanded(flex: 2, child: _headerText('Status')),
                Expanded(flex: 2, child: _headerText('Stock Level')),
                const SizedBox(width: 100), // Actions space
              ],
            ),
          ),
          const Divider(height: 1),
          // Table List
          Expanded(
            child: ListView.separated(
              itemCount: filtered.length,
              separatorBuilder:
                  (c, i) => const Divider(height: 1, indent: 24, endIndent: 24),
              itemBuilder: (context, index) {
                final variant = filtered[index];
                final product = products.firstWhere(
                  (p) => p.id == variant.productId,
                  orElse: () => _emptyProduct(),
                );
                return _buildStockRow(variant, product);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockRow(custom.ProductVariant variant, custom.Product product) {
    return HoverableRow(
      builder:
          (isHovered) => Container(
            color: isHovered ? Colors.grey[50] : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
              children: [
                // Product Column
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: 48,
                          height: 48,
                          color: Colors.grey[200],
                          child:
                              product.imageUrl.isNotEmpty
                                  ? Image.network(
                                    product.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (_, __, ___) => const Icon(
                                          Icons.image_not_supported,
                                        ),
                                  )
                                  : const Icon(Icons.image),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (product.description.isNotEmpty)
                              Text(
                                product.description,
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // Variant Column
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: variant.color,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          variant.size,
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Column
                Expanded(
                  flex: 2,
                  child: _buildStockStatusBadge(variant.stockQuantity),
                ),
                // Stock Level Column
                Expanded(
                  flex: 2,
                  child: Text(
                    '${variant.stockQuantity} units',
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                ),
                // Actions Column
                SizedBox(
                  width: 100,
                  child: ElevatedButton.icon(
                    onPressed:
                        () => _showUpdateStockDialog(variant, product.name),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  // Helper Widgets
  Widget _headerText(String text) {
    return Text(
      text.toUpperCase(),
      style: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.grey[500],
        letterSpacing: 1.0,
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: GoogleFonts.outfit(
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.outfit(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, WidgetRef ref) {
    return InkWell(
      onTap: () => ref.read(filterProvider.notifier).state = label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildStockStatusBadge(int quantity) {
    Color bg;
    Color text;
    String label;

    if (quantity == 0) {
      bg = Colors.red[50]!;
      text = Colors.red;
      label = 'Out of Stock';
    } else if (quantity < 10) {
      bg = Colors.orange[50]!;
      text = Colors.orange[800]!;
      label = 'Low Stock';
    } else {
      bg = Colors.green[50]!;
      text = Colors.green[700]!;
      label = 'In Stock';
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: GoogleFonts.outfit(
            color: text,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  void _showUpdateStockDialog(
    custom.ProductVariant variant,
    String productName,
  ) {
    final quantityController = TextEditingController(
      text: variant.stockQuantity.toString(),
    );

    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Stock',
                  style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '$productName - ${variant.size}',
                  style: GoogleFonts.outfit(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          final current =
                              int.tryParse(quantityController.text) ?? 0;
                          if (current > 0) {
                            quantityController.text = (current - 1).toString();
                          }
                        },
                        icon: const Icon(Icons.remove),
                        color: Colors.grey[600],
                      ),
                      Expanded(
                        child: TextField(
                          controller: quantityController,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                          ),
                          style: GoogleFonts.outfit(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          final current =
                              int.tryParse(quantityController.text) ?? 0;
                          quantityController.text = (current + 1).toString();
                        },
                        icon: const Icon(Icons.add),
                        color: Colors.black,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.outfit(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  final newQuantity = int.tryParse(quantityController.text);
                  if (newQuantity != null) {
                    Navigator.pop(dialogContext);
                    _updateVariantStock(variant, newQuantity);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Save Changes'),
              ),
            ],
          ),
    );
  }

  Future<void> _updateVariantStock(
    custom.ProductVariant variant,
    int newQuantity,
  ) async {
    // Optimistically update UI immediately
    setState(() => _stockOverrides[variant.id] = newQuantity);
    try {
      await ref
          .read(productVariantViewModelProvider)
          .updateProductVariant(variant.copyWith(stockQuantity: newQuantity));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Stock updated', style: GoogleFonts.outfit()),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            width: 200,
          ),
        );
      }
    } catch (e) {
      // Revert on failure
      setState(() => _stockOverrides.remove(variant.id));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  custom.Product _emptyProduct() {
    return custom.Product(
      id: 0,
      name: 'Unknown',
      description: '',
      price: 0,
      imageUrl: '',
      availableColors: [],
      sizes: [],
      createdAt: DateTime.now(),
      category: null,
      stockQuantity: 0,
    );
  }
}

// Simple hovering row wrapper
class HoverableRow extends StatefulWidget {
  final Widget Function(bool isHovered) builder;
  const HoverableRow({super.key, required this.builder});

  @override
  State<HoverableRow> createState() => _HoverableRowState();
}

class _HoverableRowState extends State<HoverableRow> {
  bool _isHovered = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: widget.builder(_isHovered),
    );
  }
}
