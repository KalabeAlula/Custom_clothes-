import 'dart:typed_data';
import 'package:custom_ware_clothes/Provider/Product_type_provider.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';

import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/Web/features/Landing/CustomUI.dart';

import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart';
import 'package:custom_ware_clothes/presentation/shared/widgets/CustomWidget.dart';

import 'package:custom_ware_clothes/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TabsWeb extends StatefulWidget {
  final String title;
  final String route;
  const TabsWeb(this.title, {super.key, required this.route});

  @override
  State<TabsWeb> createState() => _TabsWebState();
}

class _TabsWebState extends State<TabsWeb> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        style: GoogleFonts.roboto(
          fontSize: 16,
          color: _isHovered ? Colors.red[200] : Colors.white,
          decoration:
              _isHovered ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.red[200],
          decorationThickness: 2,
        ),
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, widget.route),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Text(widget.title),
          ),
        ),
      ),
    );
  }
}

class CustomizableProductPage extends ConsumerStatefulWidget {
  const CustomizableProductPage({super.key});

  @override
  _CustomizableProductPageState createState() =>
      _CustomizableProductPageState();
}

class _CustomizableProductPageState
    extends ConsumerState<CustomizableProductPage> {
  Uint8List? _imageBytes;
  double _imageTop = 100;
  double _imageLeft = 100;
  double _imageWidth = 100;
  double _imageHeight = 100;
  List<String> _selectedCategories = [];
  Map<String, Map<String, int>> _quantities = {};
  final Map<String, List<Color>> _selectedColors = {};
  final Map<String, List<String>> _selectedSizes = {};

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final fileName =
          'logos/${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}';

      try {
        await Supabase.instance.client.storage
            .from('custom-uploads')
            .uploadBinary(fileName, bytes);

        setState(() {
          _imageBytes = bytes;
          _imageTop = 100;
          _imageLeft = 100;
          _imageWidth = 100;
          _imageHeight = 100;
        });
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
        return;
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No image selected',
            style: GoogleFonts.roboto(color: Colors.white),
          ),
        ),
      );
    }
  }

  void _moveImage(double dx, double dy) {
    setState(() {
      _imageLeft = (_imageLeft + dx).clamp(0, 300 - _imageWidth);
      _imageTop = (_imageTop + dy).clamp(0, 400 - _imageHeight);
    });
  }

  void _resizeImage(double dSize) {
    setState(() {
      _imageWidth = (_imageWidth + dSize).clamp(50, 300);
      _imageHeight = (_imageHeight + dSize).clamp(50, 400);
    });
  }

  Future<void> _addToCart(List<custom.Product> products) async {
    final cartViewModel = ref.read(cartViewModelProvider);
    final productVariantViewModel = ref.read(productVariantViewModelProvider);
    final currentUserAsync = ref.read(currentUserProvider);

    final currentUser = currentUserAsync.value; // Synchronous access
    if (currentUser == null) {
      // Handle unauthenticated user (e.g., redirect to login)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to add items to cart')),
      );
      return;
    }

    for (final productId in _quantities.keys) {
      final product = products.firstWhere((p) => p.id.toString() == productId);
      final variants = _quantities[productId]!;
      for (final variantKey in variants.keys) {
        final quantity = variants[variantKey]!;
        if (quantity > 0) {
          final [colorHex, size] = variantKey.split('-');
          final color = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

          final variantId =
              await productVariantViewModel.getProductVariantId(
                product.id,
                color,
                size,
              ) ??
              await (await productVariantViewModel.createProductVariant(
                ProductVariant(
                  id: 0,
                  productId: product.id,
                  color: color,
                  size: size,
                  stockQuantity: 100,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                ),
              ))?.id;

          if (variantId != null) {
            await cartViewModel.addToCart(
              currentUser.id, // Use unwrapped user ID
              product.id,
              variantId,
              quantity,
              product.price,
            );
          }
        }
      }
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Added to cart successfully')));
    setState(() {
      _quantities.clear();
      _selectedColors.clear();
      _selectedSizes.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          CustomAnimatedGrid(
            maxWidth: screenWidth,
            maxHeight: screenHeight / 2,
          ),
          Column(
            children: [
              const LandingNavBar(), // Assuming this is defined elsewhere
              Expanded(
                child: ref
                    .watch(productListProvider)
                    .when(
                      data: (products) {
                        int totalItems = 0;
                        double totalPrice = 0.0;
                        _quantities.forEach((productId, variants) {
                          final product = products.firstWhere(
                            (p) => p.id.toString() == productId,
                          );
                          variants.forEach((variant, quantity) {
                            totalItems += quantity;
                            totalPrice += quantity * product.price;
                          });
                        });

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 300,
                              padding: const EdgeInsets.all(16),
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildProductTypes(products),
                                    const SizedBox(height: 32),
                                    _buildLogoUploader(),
                                    if (_imageBytes != null) ...[
                                      const SizedBox(height: 20),
                                      _buildImageControls(),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      ...products
                                          .where(
                                            (product) => _selectedCategories
                                                .contains(product.category),
                                          )
                                          .map(
                                            (product) => _buildProductCard(
                                              context,
                                              product,
                                            ),
                                          )
                                          .toList(),
                                      const SizedBox(height: 16),
                                      const Divider(color: Colors.white54),
                                      _buildPriceSummary(
                                        totalItems,
                                        totalPrice,
                                      ),
                                      const SizedBox(height: 16),
                                      ElevatedButton(
                                        onPressed: () => _addToCart(products),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'Add to Cart',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 40),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                      loading:
                          () =>
                              const Center(child: CircularProgressIndicator()),
                      error:
                          (error, stack) =>
                              Center(child: Text('Error: $error')),
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductTypes(List<custom.Product> products) {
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
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children:
              uniqueCategories.map((category) {
                final isSelected = _selectedCategories.contains(category);
                return FilterChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (isSelected) {
                    setState(() {
                      if (isSelected) {
                        _selectedCategories.add(category);
                      } else {
                        _selectedCategories.remove(category);
                      }
                    });
                  },
                  selectedColor: Colors.red.withOpacity(0.3),
                  backgroundColor: Colors.grey[800],
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.red : Colors.white,
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, custom.Product product) {
    final selectedColors = _selectedColors[product.id.toString()] ?? [];
    final selectedSizes = _selectedSizes[product.id.toString()] ?? [];

    return Card(
      color: Colors.grey[900],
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
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (_, __, ___) => Image.network(
                                'https://images.unsplash.com/photo-1508057198894-247b23fe5ade?fit=crop&w=600&q=80',
                                fit: BoxFit.cover,
                              ),
                        ),
                      ),
                      if (_imageBytes != null)
                        Positioned(
                          top: _imageTop,
                          left: _imageLeft,
                          child: Image.memory(
                            _imageBytes!,
                            width: _imageWidth,
                            height: _imageHeight,
                            fit: BoxFit.contain,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Price: \$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.grey[400]),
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
                      color: Colors.white,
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
                              setState(() {
                                final updatedColors = List<Color>.from(
                                  selectedColors,
                                );
                                if (isSelected) {
                                  updatedColors.add(color);
                                } else {
                                  updatedColors.remove(color);
                                }
                                _selectedColors[product.id.toString()] =
                                    updatedColors;
                              });
                            },
                            selectedColor: Colors.red.withOpacity(0.3),
                            backgroundColor: Colors.grey[800],
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select Sizes',
                    style: GoogleFonts.oswald(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children:
                        product.sizes.map((size) {
                          return FilterChip(
                            label: Text(size),
                            selected: selectedSizes.contains(size),
                            onSelected: (isSelected) {
                              setState(() {
                                final updatedSizes = List<String>.from(
                                  selectedSizes,
                                );
                                if (isSelected) {
                                  updatedSizes.add(size);
                                } else {
                                  updatedSizes.remove(size);
                                }
                                _selectedSizes[product.id.toString()] =
                                    updatedSizes;
                              });
                            },
                            selectedColor: Colors.red.withOpacity(0.3),
                            backgroundColor: Colors.grey[800],
                            labelStyle: TextStyle(
                              color:
                                  selectedSizes.contains(size)
                                      ? Colors.red
                                      : Colors.white,
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Set Quantity',
                    style: GoogleFonts.oswald(
                      fontSize: 16,
                      color: Colors.white,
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
                            final quantity =
                                _quantities[product.id
                                    .toString()]?[variantKey] ??
                                0;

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
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        onPressed:
                                            quantity > 0
                                                ? () {
                                                  setState(() {
                                                    final newQuantities = Map<
                                                      String,
                                                      Map<String, int>
                                                    >.from(_quantities);
                                                    newQuantities[product.id
                                                            .toString()] ??=
                                                        {};
                                                    newQuantities[product.id
                                                            .toString()]![variantKey] =
                                                        quantity - 1;
                                                    _quantities = newQuantities;
                                                  });
                                                }
                                                : null,
                                      ),
                                      Text(
                                        '$quantity',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            final newQuantities = Map<
                                              String,
                                              Map<String, int>
                                            >.from(_quantities);
                                            newQuantities[product.id
                                                    .toString()] ??=
                                                {};
                                            newQuantities[product.id
                                                    .toString()]![variantKey] =
                                                quantity + 1;
                                            _quantities = newQuantities;
                                          });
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
        ),
      ),
    );
  }

  Widget _buildLogoUploader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Upload Your Logo',
          style: GoogleFonts.oswald(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pickImage,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            side: const BorderSide(color: Colors.white54),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          icon: const Icon(Icons.upload, size: 20),
          label: Text(
            'Choose File',
            style: GoogleFonts.roboto(color: Colors.white),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Recommended: PNG or JPG, max 5MB',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildImageControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Adjust Logo Position & Size',
          style: GoogleFonts.oswald(fontSize: 16, color: Colors.white),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_upward, color: Colors.white),
              onPressed: () => _moveImage(0, -10),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => _moveImage(-10, 0),
            ),
            const SizedBox(width: 60),
            IconButton(
              icon: const Icon(Icons.arrow_forward, color: Colors.white),
              onPressed: () => _moveImage(10, 0),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_downward, color: Colors.white),
              onPressed: () => _moveImage(0, 10),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.zoom_out, color: Colors.white),
              onPressed: () => _resizeImage(-10),
            ),
            const SizedBox(width: 30),
            IconButton(
              icon: const Icon(Icons.zoom_in, color: Colors.white),
              onPressed: () => _resizeImage(10),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPriceSummary(int totalItems, double totalPrice) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Total Items: $totalItems',
              style: GoogleFonts.oswald(fontSize: 16, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Price:',
              style: GoogleFonts.oswald(fontSize: 18, color: Colors.white),
            ),
          ],
        ),
        Text(
          '\$${totalPrice.toStringAsFixed(2)}',
          style: GoogleFonts.oswald(fontSize: 18, color: Colors.white),
        ),
      ],
    );
  }
}
