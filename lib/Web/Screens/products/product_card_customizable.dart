import 'dart:typed_data';
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:custom_ware_clothes/Core/image_optimization_service.dart';

class ProductCardCustomizable extends StatefulWidget {
  final custom.Product product;
  final Uint8List? imageBytes;
  final double imageTop;
  final double imageLeft;
  final double imageWidth;
  final double imageHeight;
  final double logoScale;
  final double logoOffsetX;
  final double logoOffsetY;
  final bool isPreview;
  final List<Color> selectedColors;
  final List<String> selectedSizes;
  final Map<String, int> quantities;
  final Function(Color, bool) onColorSelected;
  final Function(String, bool) onSizeSelected;
  final Function(String, int) onQuantityChanged;

  const ProductCardCustomizable({
    Key? key,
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
    required this.logoScale,
    required this.logoOffsetX,
    required this.logoOffsetY,
    required this.isPreview,
  }) : super(key: key);

  @override
  State<ProductCardCustomizable> createState() =>
      _ProductCardCustomizableState();
}

class _ProductCardCustomizableState extends State<ProductCardCustomizable> {
  // Map to store text controllers for each variant
  final Map<String, TextEditingController> _quantityControllers = {};

  @override
  void dispose() {
    // Dispose all controllers
    _quantityControllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  // Get or create controller for a variant
  TextEditingController _getControllerForVariant(String variantKey) {
    if (!_quantityControllers.containsKey(variantKey)) {
      final quantity = widget.quantities[variantKey] ?? 0;
      _quantityControllers[variantKey] = TextEditingController(
        text: quantity.toString(),
      );
    }
    return _quantityControllers[variantKey]!;
  }

  // Update controller text when quantity changes from buttons
  void _updateControllerText(String variantKey, int quantity) {
    final controller = _getControllerForVariant(variantKey);
    controller.text = quantity.toString();
  }

  // Handle text input changes
  void _handleTextQuantityChange(String variantKey, String value) {
    if (value.isEmpty) return;

    try {
      final newQuantity = int.parse(value);
      if (newQuantity >= 0) {
        widget.onQuantityChanged(variantKey, newQuantity);
      }
    } catch (e) {
      // Reset to previous valid quantity if input is not a number
      final quantity = widget.quantities[variantKey] ?? 0;
      _updateControllerText(variantKey, quantity);
    }
  }

  String _cleanImageUrl(String imageUrl) {
    // Strip full URL if present, keep only the file path
    if (imageUrl.startsWith('https://')) {
      return imageUrl.split('product-images/').last;
    }
    return imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    print('Sizes: ${widget.product.sizes}'); // Should print: [S, M, L, XL]
    print('Sizes type: ${widget.product.sizes.runtimeType}');
    final supabase = Supabase.instance.client;
    final cleanedImageUrl = _cleanImageUrl(widget.product.imageUrl);
    final String fullImageUrl = supabase.storage
        .from('product-images')
        .getPublicUrl(cleanedImageUrl);
    print('Loading image: $fullImageUrl');

    // Image optimization service
    final imageOptimizationService = ImageOptimizationService();

    // Check screen width for responsive layout
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 800; // Threshold for mobile layout

    // Ensure sizes is properly handled
    List<String> productSizes = [];
    if (widget.product.sizes is List) {
      productSizes = widget.product.sizes;
    } else if (widget.product.sizes is String) {
      // This should be handled by the model class now, but keeping as a safeguard
      try {
        if (widget.product.sizes.toString().startsWith('[') &&
            widget.product.sizes.toString().endsWith(']')) {
          final String cleaned = widget.product.sizes.toString().substring(
            1,
            widget.product.sizes.toString().length - 1,
          );
          productSizes =
              cleaned
                  .split(',')
                  .map((s) => s.trim().replaceAll('"', '').replaceAll("'", ''))
                  .where((s) => s.isNotEmpty)
                  .toList();
        } else {
          productSizes = [widget.product.sizes.toString()];
        }
      } catch (e) {
        print('Error parsing sizes in product card: $e');
        productSizes = [widget.product.sizes.toString()];
      }
    }

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 5,
      shadowColor: Colors.grey.shade300,
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child:
            isMobile
                ? _buildMobileLayout(
                  context,
                  fullImageUrl,
                  imageOptimizationService,
                  productSizes,
                )
                : _buildDesktopLayout(
                  context,
                  fullImageUrl,
                  imageOptimizationService,
                  productSizes,
                ),
      ),
    );
  }

  // Mobile layout - stacked vertically
  Widget _buildMobileLayout(
    BuildContext context,
    String fullImageUrl,
    ImageOptimizationService imageOptimizationService,
    List<String> productSizes,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product name with larger font for mobile
        Text(
          widget.product.name,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        // Product image with logo overlay
        Stack(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                clipBehavior: Clip.none,
                fit: StackFit.expand,
                children: [
                  imageOptimizationService.getOptimizedNetworkImage(
                    imageUrl: fullImageUrl,
                    width: MediaQuery.of(context).size.width,
                    height: 200,
                    fit: BoxFit.cover,
                    context: context,
                    placeholder: const Center(
                      child: CircularProgressIndicator(),
                    ),
                    errorWidget: const Icon(
                      Icons.broken_image,
                      size: 50,
                      color: Colors.grey,
                    ),
                  ),
                  if (widget.imageBytes != null)
                    Positioned.fill(
                      child: FractionallySizedBox(
                        widthFactor: widget.imageWidth / 100,
                        heightFactor: widget.imageHeight / 100,
                        alignment: Alignment(
                          (widget.imageLeft / 50) -
                              1, // Convert to Alignment range (-1 to 1)
                          (widget.imageTop / 50) -
                              1, // Convert to Alignment range (-1 to 1)
                        ),
                        child: Image.memory(
                          widget.imageBytes!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  // Preview badge if needed
                  if (widget.isPreview)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.shopping_cart_checkout,
                              color: Colors.white,
                              size: 14,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Preview Only',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Price with larger font for mobile
        Text(
          'Price: \Br${widget.product.price.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 20),
        // Color selection with larger touch targets
        Text(
          'Select Colors',
          style: GoogleFonts.oswald(fontSize: 18, color: Colors.black),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12, // More spacing for mobile
          runSpacing: 12,
          children:
              widget.product.availableColors.map((color) {
                return Tooltip(
                  message: color.colorName,
                  child: GestureDetector(
                    onTap: () {
                      widget.onColorSelected(
                        color,
                        !widget.selectedColors.contains(color),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.all(4),
                      width: 40, // Larger for mobile
                      height: 40, // Larger for mobile
                      child: Stack(
                        children: [
                          // Black border/background
                          Container(
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                            ),
                          ),
                          // Color with smaller size to show black border
                          Padding(
                            padding: const EdgeInsets.all(1),
                            child: Container(
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          // Selection highlight
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color:
                                    widget.selectedColors.contains(color)
                                        ? Colors.black
                                        : Colors.transparent,
                                width:
                                    widget.selectedColors.contains(color)
                                        ? 3
                                        : 0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
        const SizedBox(height: 20),
        // Size selection with larger touch targets
        Text(
          'Select Sizes',
          style: GoogleFonts.oswald(fontSize: 18, color: Colors.black),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children:
              productSizes.map((size) {
                return FilterChip(
                  label: Text(
                    size,
                    style: TextStyle(fontSize: 16), // Larger text for mobile
                  ),
                  selected: widget.selectedSizes.contains(size),
                  onSelected: (isSelected) {
                    widget.onSizeSelected(size, isSelected);
                  },
                  selectedColor: Colors.red[200],
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color:
                        widget.selectedSizes.contains(size)
                            ? Colors.white
                            : Colors.black,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.red[200]!),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ), // More padding for mobile
                );
              }).toList(),
        ),
        const SizedBox(height: 20),
        // Quantity selection with larger controls
        Text(
          'Set Quantity',
          style: GoogleFonts.oswald(fontSize: 18, color: Colors.black),
        ),
        const SizedBox(height: 12),
        // Quantity selectors with better spacing for mobile
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children:
              widget.selectedColors.expand((color) {
                return widget.selectedSizes.map((size) {
                  // Convert color to hex and create variant key using hex code
                  // Pad to 8 chars to ensure consistent format (AARRGGBB)
                  // Use toUnsigned(32) and toLowerCase() for consistent comparison
                  final colorHex =
                      '#${color.value.toUnsigned(32).toRadixString(16).padLeft(8, '0').substring(2).toLowerCase()}';
                  final variantKey = '$colorHex-$size';
                  // Debug: print variant key generation
                  // print('Generated variantKey: $variantKey for color: ${color.value.toRadixString(16)} size: $size');
                  final quantity = widget.quantities[variantKey] ?? 0;
                  return Container(
                    width:
                        MediaQuery.of(context).size.width > 400
                            ? 170
                            : MediaQuery.of(context).size.width * 0.8,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.red[200]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                                width: 16, // Larger for mobile
                                height: 16, // Larger for mobile
                              ),
                              Text(
                                "${color.colorName} - $size",
                                style: TextStyle(
                                  fontSize: 14, // Larger for mobile
                                  color: Colors.black,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.remove,
                                size: 18, // Larger for mobile
                                color: Colors.black,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 30, // Larger for mobile
                                minHeight: 30, // Larger for mobile
                              ),
                              onPressed:
                                  quantity > 0
                                      ? () {
                                        widget.onQuantityChanged(
                                          variantKey,
                                          quantity - 1,
                                        );
                                        _updateControllerText(
                                          variantKey,
                                          quantity - 1,
                                        );
                                      }
                                      : null,
                            ),
                            Container(
                              width: 30, // Larger for mobile
                              height: 30, // Larger for mobile
                              alignment: Alignment.center,
                              margin: const EdgeInsets.only(bottom: 3),
                              child: TextField(
                                controller: _getControllerForVariant(
                                  variantKey,
                                ),
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16, // Larger for mobile
                                  color: Colors.black,
                                  height: 1.0,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                ),
                                onChanged:
                                    (value) => _handleTextQuantityChange(
                                      variantKey,
                                      value,
                                    ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.add,
                                size: 18, // Larger for mobile
                                color: Colors.black,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 30, // Larger for mobile
                                minHeight: 30, // Larger for mobile
                              ),
                              onPressed: () {
                                widget.onQuantityChanged(
                                  variantKey,
                                  quantity + 1,
                                );
                                _updateControllerText(variantKey, quantity + 1);
                              },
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
    );
  }

  // Desktop layout - side by side
  Widget _buildDesktopLayout(
    BuildContext context,
    String fullImageUrl,
    ImageOptimizationService imageOptimizationService,
    List<String> productSizes,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side - Product image and info
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.product.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      clipBehavior: Clip.none,
                      fit: StackFit.expand,
                      children: [
                        imageOptimizationService.getOptimizedNetworkImage(
                          imageUrl: fullImageUrl,
                          width: MediaQuery.of(context).size.width * 0.4,
                          height: 250,
                          fit: BoxFit.cover,
                          context: context,
                          placeholder: const Center(
                            child: CircularProgressIndicator(),
                          ),
                          errorWidget: const Icon(
                            Icons.broken_image,
                            size: 50,
                            color: Colors.grey,
                          ),
                        ),
                        if (widget.imageBytes != null)
                          Positioned.fill(
                            child: FractionallySizedBox(
                              widthFactor: widget.imageWidth / 100,
                              heightFactor: widget.imageHeight / 100,
                              alignment: Alignment(
                                (widget.imageLeft / 50) -
                                    1, // Convert to Alignment range (-1 to 1)
                                (widget.imageTop / 50) -
                                    1, // Convert to Alignment range (-1 to 1)
                              ),
                              child: Image.memory(
                                widget.imageBytes!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Price: \Br${widget.product.price.toStringAsFixed(2)}',
                style: TextStyle(color: Colors.black),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Right side - Selection controls
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Colors',
                style: GoogleFonts.oswald(fontSize: 16, color: Colors.black),
              ),
              Wrap(
                spacing: 8,
                children:
                    widget.product.availableColors.map((color) {
                      return Tooltip(
                        message: color.colorName,
                        child: GestureDetector(
                          onTap: () {
                            widget.onColorSelected(
                              color,
                              !widget.selectedColors.contains(color),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.all(4),
                            width: 30,
                            height: 30,
                            child: Stack(
                              children: [
                                // Black border/background
                                Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                // Color with smaller size to show black border
                                Padding(
                                  padding: const EdgeInsets.all(1),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                                // Selection highlight
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color:
                                          widget.selectedColors.contains(color)
                                              ? Colors.black
                                              : Colors.transparent,
                                      width:
                                          widget.selectedColors.contains(color)
                                              ? 3
                                              : 0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 16),
              Text(
                'Select Sizes',
                style: GoogleFonts.oswald(fontSize: 16, color: Colors.black),
              ),
              Wrap(
                spacing: 8,
                children:
                    productSizes.map((size) {
                      return FilterChip(
                        label: Text(size),
                        selected: widget.selectedSizes.contains(size),
                        onSelected: (isSelected) {
                          widget.onSizeSelected(size, isSelected);
                        },
                        selectedColor: Colors.red[200],
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color:
                              widget.selectedSizes.contains(size)
                                  ? Colors.white
                                  : Colors.black,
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
                style: GoogleFonts.oswald(fontSize: 16, color: Colors.black),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children:
                    widget.selectedColors.expand((color) {
                      return widget.selectedSizes.map((size) {
                        // Convert color to hex and create variant key using hex code
                        // Pad to 8 chars to ensure consistent format (AARRGGBB)
                        // Use toUnsigned(32) and toLowerCase() for consistent comparison
                        final colorHex =
                            '#${color.value.toUnsigned(32).toRadixString(16).padLeft(8, '0').substring(2).toLowerCase()}';
                        final variantKey = '$colorHex-$size';
                        final quantity = widget.quantities[variantKey] ?? 0;
                        return Container(
                          width: 140,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.red[200]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                      width: 12,
                                      height: 12,
                                    ),
                                    Text(
                                      "${color.colorName} - $size",
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: Colors.black,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      Icons.remove,
                                      size: 14,
                                      color: Colors.black,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 20,
                                      minHeight: 20,
                                    ),
                                    onPressed:
                                        quantity > 0
                                            ? () {
                                              widget.onQuantityChanged(
                                                variantKey,
                                                quantity - 1,
                                              );
                                              _updateControllerText(
                                                variantKey,
                                                quantity - 1,
                                              );
                                            }
                                            : null,
                                  ),
                                  Container(
                                    width: 24,
                                    height: 20,
                                    alignment: Alignment.center,
                                    margin: const EdgeInsets.only(bottom: 3),
                                    child: TextField(
                                      controller: _getControllerForVariant(
                                        variantKey,
                                      ),
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black,
                                        height: 1.0,
                                      ),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.zero,
                                        isDense: true,
                                      ),
                                      onChanged:
                                          (value) => _handleTextQuantityChange(
                                            variantKey,
                                            value,
                                          ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.add,
                                      size: 14,
                                      color: Colors.black,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 20,
                                      minHeight: 20,
                                    ),
                                    onPressed: () {
                                      widget.onQuantityChanged(
                                        variantKey,
                                        quantity + 1,
                                      );
                                      _updateControllerText(
                                        variantKey,
                                        quantity + 1,
                                      );
                                    },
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
    );
  }
}
