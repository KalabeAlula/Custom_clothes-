import 'dart:typed_data';
import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart'
    as viewModel;
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';
import 'package:custom_ware_clothes/widgets/grid/custom_animated_grid.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/Core/logo_storage_service.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'product_types_selector.dart';
import 'logo_uploader.dart';
import 'image_controls.dart';
import 'product_card_customizable.dart';
import 'price_summary.dart';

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
  CustomLogo? _currentLogo;

  // Services for logo handling
  final LogoStorageService _logoStorageService = LogoStorageService();
  final CustomLogoView _customLogoView = CustomLogoView();

  @override
  void initState() {
    super.initState();
    // Schedule a microtask to invalidate the product provider after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(productListProvider);

      // Load products and select the first category by default
      ref.read(productListProvider.future).then((products) {
        if (products.isNotEmpty) {
          final uniqueCategories =
              products
                  .map((p) => p.category)
                  .whereType<String>()
                  .toSet()
                  .toList();

          if (uniqueCategories.isNotEmpty && _selectedCategories.isEmpty) {
            setState(() {
              _selectedCategories = [uniqueCategories.first];
            });
          }
        }
      });
    });
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      // Watch the auth state to get current user
      final authState = ref.watch(authStateProvider);

      return authState.when(
        data: (user) async {
          if (user == null) {
            // Show login dialog instead of just a snackbar
            showDialog(
              context: context,
              builder:
                  (context) => AlertDialog(
                    title: Text(
                      'Login Required',
                      style: TextStyle(color: Colors.red[200]),
                    ),
                    content: const Text(
                      'You need to login to upload a custom logo.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/login');
                        },
                        child: const Text('Login'),
                      ),
                    ],
                    backgroundColor: Colors.black,
                    contentTextStyle: const TextStyle(color: Colors.white),
                  ),
            );
            return;
          }

          final bytes = await pickedFile.readAsBytes();

          try {
            // Store the logo temporarily - it will only be finalized after payment
            final tempFileName = await _logoStorageService.storeTemporaryLogo(
              bytes,
              user.id,
            );

            // Create a temporary record in the custom_logos table
            final customLogo = await _customLogoView.createTemporaryLogo(
              userId: user.id,
              fileName: tempFileName,
              publicUrl: '', // Will be updated after payment
              positionX: _imageLeft,
              positionY: _imageTop,
              width: _imageWidth,
              height: _imageHeight,
            );

            if (customLogo != null) {
              setState(() {
                _imageBytes = bytes;
                _currentLogo = customLogo;
                _imageTop = 100;
                _imageLeft = 100;
                _imageWidth = 100;
                _imageHeight = 100;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Logo uploaded! It will be saved permanently after payment.',
                  ),
                  duration: Duration(seconds: 4),
                ),
              );
            }
          } catch (e) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
            return;
          }
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (error, stack) => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Authentication error: $error')),
            ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No image selected')));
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
    // Watch the auth state provider to get real-time updates
    final authState = ref.watch(authStateProvider);
    return authState.when(
      data: (user) async {
        if (user == null) {
          // Show login dialog instead of just a snackbar
          showDialog(
            context: context,
            builder:
                (context) => AlertDialog(
                  title: Text(
                    'Login Required',
                    style: TextStyle(color: Colors.red[200]),
                  ),
                  content: const Text(
                    'You need to login to add items to your cart.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(context, '/login');
                      },
                      child: const Text('Login'),
                    ),
                  ],
                  backgroundColor: Colors.black,
                  contentTextStyle: const TextStyle(color: Colors.white),
                ),
          );
          return;
        }

        final cartViewModel = ref.read(viewModel.cartViewModelProvider);
        final productVariantViewModel = ref.read(
          viewModel.productVariantViewModelProvider,
        );

        // Use the currentUserProvider to get the full user profile
        final currentUserAsync = ref.watch(currentUserProvider);

        return currentUserAsync.when(
          data: (currentUser) async {
            if (currentUser == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please log in to add items to cart'),
                ),
              );
              return;
            }

            for (final productId in _quantities.keys) {
              final product = products.firstWhere(
                (p) => p.id.toString() == productId,
              );
              final variants = _quantities[productId]!;
              for (final variantKey in variants.keys) {
                final quantity = variants[variantKey]!;
                if (quantity > 0) {
                  final [colorHex, size] = variantKey.split('-');
                  final color = Color(
                    int.parse(colorHex.replaceFirst('#', '0xFF')),
                  );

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
                      currentUser.id,
                      product.id,
                      variantId,
                      quantity,
                      product.price,
                    );
                  }
                }
              }
            }

            // Update the cart provider to refresh the UI
            ref.read(cartProvider.notifier).fetchCart();

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Added to cart successfully')),
            );
            setState(() {
              _quantities.clear();
              _selectedColors.clear();
              _selectedSizes.clear();
            });
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, stack) => ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Error: $error'))),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, stack) => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Authentication error: $error')),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Watch the auth state to rebuild UI when user logs in/out
    ref.watch(authStateProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      endDrawer: const CartDrawer(),
      body: Stack(
        children: [
          // CustomAnimatedGrid(
          //   maxWidth: screenWidth,
          //   maxHeight: screenHeight / 2,
          // ),
          Column(
            children: [
              const LandingNavBar(),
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
                                    ProductTypesSelector(
                                      products: products,
                                      selectedCategories: _selectedCategories,
                                      onCategorySelected: (
                                        category,
                                        isSelected,
                                      ) {
                                        setState(() {
                                          if (isSelected) {
                                            _selectedCategories.add(category);
                                          } else {
                                            _selectedCategories.remove(
                                              category,
                                            );
                                          }
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 32),
                                    LogoUploader(onPickImage: _pickImage),
                                    if (_imageBytes != null) ...[
                                      const SizedBox(height: 20),
                                      ImageControls(
                                        onMove: _moveImage,
                                        onResize: _resizeImage,
                                      ),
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
                                            (product) =>
                                                _selectedCategories.isEmpty ||
                                                _selectedCategories.contains(
                                                  product.category,
                                                ),
                                          )
                                          .map(
                                            (
                                              product,
                                            ) => ProductCardCustomizable(
                                              product: product,
                                              imageBytes: _imageBytes,
                                              imageTop: _imageTop,
                                              imageLeft: _imageLeft,
                                              imageWidth: _imageWidth,
                                              imageHeight: _imageHeight,
                                              selectedColors:
                                                  _selectedColors[product.id
                                                      .toString()] ??
                                                  [],
                                              selectedSizes:
                                                  _selectedSizes[product.id
                                                      .toString()] ??
                                                  [],
                                              quantities:
                                                  _quantities[product.id
                                                      .toString()] ??
                                                  {},
                                              onColorSelected: (
                                                color,
                                                isSelected,
                                              ) {
                                                setState(() {
                                                  final updatedColors =
                                                      List<Color>.from(
                                                        _selectedColors[product
                                                                .id
                                                                .toString()] ??
                                                            [],
                                                      );
                                                  if (isSelected) {
                                                    updatedColors.add(color);
                                                  } else {
                                                    updatedColors.remove(color);
                                                  }
                                                  _selectedColors[product.id
                                                          .toString()] =
                                                      updatedColors;
                                                });
                                              },
                                              onSizeSelected: (
                                                size,
                                                isSelected,
                                              ) {
                                                setState(() {
                                                  final updatedSizes =
                                                      List<String>.from(
                                                        _selectedSizes[product
                                                                .id
                                                                .toString()] ??
                                                            [],
                                                      );
                                                  if (isSelected) {
                                                    updatedSizes.add(size);
                                                  } else {
                                                    updatedSizes.remove(size);
                                                  }
                                                  _selectedSizes[product.id
                                                          .toString()] =
                                                      updatedSizes;
                                                });
                                              },
                                              onQuantityChanged: (
                                                variantKey,
                                                quantity,
                                              ) {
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
                                                      quantity;
                                                  _quantities = newQuantities;
                                                });
                                              },
                                            ),
                                          )
                                          .toList(),
                                      const SizedBox(height: 16),
                                      const Divider(color: Colors.white54),
                                      PriceSummary(
                                        totalItems: totalItems,
                                        totalPrice: totalPrice,
                                      ),
                                      const SizedBox(height: 16),
                                      CustomButton(
                                        text: 'Add to Cart',
                                        onTap: () => _addToCart(products),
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
}
