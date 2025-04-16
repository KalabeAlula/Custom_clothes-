import 'dart:typed_data';
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductCardCustomizable extends StatelessWidget {
  final custom.Product product;
  final Uint8List? imageBytes;
  final double imageTop;
  final double imageLeft;
  final double imageWidth;
  final double imageHeight;
  final List<Color> selectedColors;
  final List<String> selectedSizes;
  final Map<String, int> quantities;
  final Function(Color, bool) onColorSelected;
  final Function(String, bool) onSizeSelected;
  final Function(String, int) onQuantityChanged;

  const ProductCardCustomizable({
    super.key,
    required this.product,
    this.imageBytes,
    required this.imageTop,
    required this.imageLeft,
    required this.imageWidth,
    required this.imageHeight,
    required this.selectedColors,
    required this.selectedSizes,
    required this.quantities,
    required this.onColorSelected,
    required this.onSizeSelected,
    required this.onQuantityChanged,
  });
  String _cleanImageUrl(String imageUrl) {
    // Strip full URL if present, keep only the file path
    if (imageUrl.startsWith('https://')) {
      return imageUrl.split('product-images/').last;
    }
    return imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    print('Sizes: ${product.sizes}'); // Should print: [S, M, L, XL]
    print('Sizes type: ${product.sizes.runtimeType}');
    final supabase = Supabase.instance.client;
    final cleanedImageUrl = _cleanImageUrl(product.imageUrl);
    final String fullImageUrl = supabase.storage
        .from('product-images')
        .getPublicUrl(cleanedImageUrl);
    print('Loading image: $fullImageUrl');

    // Ensure sizes is properly handled
    List<String> productSizes = [];
    if (product.sizes is List) {
      productSizes = product.sizes;
    } else if (product.sizes is String) {
      // This should be handled by the model class now, but keeping as a safeguard
      try {
        if (product.sizes.toString().startsWith('[') &&
            product.sizes.toString().endsWith(']')) {
          final String cleaned = product.sizes.toString().substring(
            1,
            product.sizes.toString().length - 1,
          );
          productSizes =
              cleaned
                  .split(',')
                  .map((s) => s.trim().replaceAll('"', '').replaceAll("'", ''))
                  .where((s) => s.isNotEmpty)
                  .toList();
        } else {
          productSizes = [product.sizes.toString()];
        }
      } catch (e) {
        print('Error parsing sizes in product card: $e');
        productSizes = [product.sizes.toString()];
      }
    }

    return Card(
      color: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[200],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.network(
                          fullImageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            print(
                              'Failed to load image: $fullImageUrl, Error: $error',
                            );
                            return const Icon(
                              Icons.broken_image,
                              size: 50,
                              color: Colors.grey,
                            );
                          },
                        ),
                      ),
                      if (imageBytes != null)
                        Positioned(
                          top: imageTop,
                          left: imageLeft,
                          child: Image.memory(
                            imageBytes!,
                            width: imageWidth,
                            height: imageHeight,
                            fit: BoxFit.contain,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Price: \$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.red[200]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Colors',
                    style: GoogleFonts.oswald(
                      fontSize: 16,
                      color: Colors.red[200],
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children:
                        product.availableColors.map((color) {
                          return FilterChip(
                            label: Container(
                              width: 20,
                              height: 20,
                              color: color,
                            ),
                            selected: selectedColors.contains(color),
                            onSelected: (isSelected) {
                              onColorSelected(color, isSelected);
                            },
                            selectedColor: Colors.red[200],
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: Colors.red[200]!),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Sizes',
                    style: GoogleFonts.oswald(
                      fontSize: 16,
                      color: Colors.red[200],
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children:
                        productSizes.map((size) {
                          return FilterChip(
                            label: Text(size),
                            selected: selectedSizes.contains(size),
                            onSelected: (isSelected) {
                              onSizeSelected(size, isSelected);
                            },
                            selectedColor: Colors.red[200],
                            backgroundColor: Colors.black,
                            labelStyle: TextStyle(
                              color:
                                  selectedSizes.contains(size)
                                      ? Colors.black
                                      : Colors.red[200],
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(color: Colors.red[200]!),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Set Quantity',
                    style: GoogleFonts.oswald(
                      fontSize: 16,
                      color: Colors.red[200],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        selectedColors.expand((color) {
                          return selectedSizes.map((size) {
                            final variantKey = '${color.toHex()}-$size';
                            final quantity = quantities[variantKey] ?? 0;
                            return Container(
                              width: 120,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[600]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        color: color,
                                      ),
                                      Text(
                                        size,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.red[200],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.remove,
                                          size: 16,
                                          color: Colors.red[200],
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed:
                                            quantity > 0
                                                ? () => onQuantityChanged(
                                                  variantKey,
                                                  quantity - 1,
                                                )
                                                : null,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4.0,
                                        ),
                                        child: Text(
                                          '$quantity',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.red[200],
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.add,
                                          size: 16,
                                          color: Colors.red[200],
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                        onPressed:
                                            () => onQuantityChanged(
                                              variantKey,
                                              quantity + 1,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList();
                        }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
