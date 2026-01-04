import 'dart:typed_data';
import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart'
    as viewModel;
import 'package:custom_ware_clothes/model/product.dart' as custom;

import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';
import 'package:custom_ware_clothes/utils/navigation_helper.dart';

import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:custom_ware_clothes/widgets/products/product_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/Core/logo_storage_service.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:custom_ware_clothes/widgets/LoadingIndicator.dart';
import 'product_types_selector.dart';
import 'logo_uploader.dart';
import 'image_controls.dart';
import 'product_card_customizable.dart';
import 'price_summary.dart';
import 'dart:async';

class CustomizableProductPage extends ConsumerStatefulWidget {
  const CustomizableProductPage({super.key});

  @override
  _CustomizableProductPageState createState() =>
      _CustomizableProductPageState();
}

class _CustomizableProductPageState
    extends ConsumerState<CustomizableProductPage>
    with AutomaticKeepAliveClientMixin {
  Uint8List? _imageBytes;
  double _imageTop = 10;
  double _imageLeft = 10;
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

  Timer? _debounceTimer;

  late ScrollController _scrollController;
  late ScrollController _leftPanelController;
  late ScrollController _rightPanelController;
  bool _isScrolled = false;

  // Loading state variables
  bool _isLoading = true;
  String _loadingMessage = 'Loading products...';
  bool _hasError = false;
  String _errorMessage = '';

  // Create a list of rotating loading messages
  final List<String> _loadingMessages = [
    'Loading your custom products...',
    'Preparing your personalization options...',
    'Getting the latest designs ready...',
    'Loading product catalog...',
    'Almost there...',
  ];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _leftPanelController = ScrollController();
    _rightPanelController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Set loading state immediately
    setState(() {
      _isLoading = true;
      _loadingMessage = _loadingMessages[0];
    });

    // Start a timer to rotate through loading messages
    int messageIndex = 0;
    Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!_isLoading) {
        timer.cancel();
        return;
      }
      setState(() {
        messageIndex = (messageIndex + 1) % _loadingMessages.length;
        _loadingMessage = _loadingMessages[messageIndex];
      });
    });

    // Schedule a microtask to load products after the first frame
    // NOTE: Removed ref.invalidate() - this was causing products to re-fetch on every tab switch
    // Products are now cached and only re-fetched when explicitly needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load products and select the first category by default
      // Uses cached data if available, only fetches if not already loaded
      ref
          .read(productListProvider.future)
          .then((products) {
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
                  _isLoading = false;
                });
              } else {
                setState(() {
                  _isLoading = false;
                });
              }
            } else {
              setState(() {
                _isLoading = false;
              });
            }
          })
          .catchError((error) {
            setState(() {
              _isLoading = false;
              _hasError = true;
              _errorMessage = 'Failed to load products: ${error.toString()}';
            });
          });
    });
  }

  void _onScroll() {
    // Use a larger threshold for the half-screen header
    final scrollThreshold = MediaQuery.of(context).size.height / 4;

    if (_scrollController.offset > scrollThreshold && !_isScrolled) {
      setState(() {
        _isScrolled = true;
      });
    } else if (_scrollController.offset <= scrollThreshold && _isScrolled) {
      setState(() {
        _isScrolled = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _leftPanelController.dispose();
    _rightPanelController.dispose();
    super.dispose();
  }

  // Method to retry loading products if there was an error
  void _retryLoading() {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = '';
      _loadingMessage = 'Retrying product load...';
    });

    ref.invalidate(productListProvider);

    ref
        .read(productListProvider.future)
        .then((products) {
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
                _isLoading = false;
              });
            } else {
              setState(() {
                _isLoading = false;
              });
            }
          } else {
            setState(() {
              _isLoading = false;
            });
          }
        })
        .catchError((error) {
          setState(() {
            _isLoading = false;
            _hasError = true;
            _errorMessage = 'Failed to load products: ${error.toString()}';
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
                          NavigationHelper.goToLogin(context);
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

          // Check if user session exists
          final supabase = Supabase.instance.client;
          final session = supabase.auth.currentSession;

          if (session == null || session.accessToken.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Authentication error: Please log in again.'),
                duration: Duration(seconds: 4),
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

            // Get the temporary public URL for preview purposes
            final tempPublicUrl = Supabase.instance.client.storage
                .from('temp-logos')
                .getPublicUrl(tempFileName);

            // Create a temporary record in the custom_logos table
            final customLogo = await _customLogoView.createTemporaryLogo(
              userId: user.id,
              fileName: tempFileName,
              publicUrl: tempPublicUrl, // Store temp URL for preview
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
      // Allow logo to move across the entire image width and height
      // Removed restrictive clamping that prevented moving past center
      _imageLeft = (_imageLeft + dx).clamp(0, 400 - _imageWidth);
      _imageTop = (_imageTop + dy).clamp(0, 400 - _imageHeight);

      // Update the temporary logo record if available
      if (_currentLogo != null) {
        _updateLogoPosition();
      }
    });
  }

  void _resizeImage(double dSize) {
    setState(() {
      // Allow logo to be sized appropriately for the full image dimensions
      _imageWidth = (_imageWidth + dSize).clamp(50, 400);
      _imageHeight = (_imageHeight + dSize).clamp(50, 400);

      // Update the temporary logo record if available
      if (_currentLogo != null) {
        _updateLogoPosition();
      }
    });
  }

  Future<void> _updateLogoPosition() async {
    if (_currentLogo == null) return;

    try {
      // Use debounce technique to avoid too many database calls
      // Only update database after user has stopped adjusting for a moment
      if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
      _debounceTimer = Timer(const Duration(milliseconds: 500), () async {
        await _customLogoView.updateLogoPosition(
          _currentLogo!.id,
          _imageLeft,
          _imageTop,
          _imageWidth,
          _imageHeight,
        );
      });
    } catch (e) {
      print('Error updating logo position: $e');
    }
  }

  // Insert this function for handling insufficient stock errors
  void _showInsufficientStockDialog(Map<String, dynamic> errorInfo) {
    if (!mounted) return;

    final requestedQuantity = errorInfo['requestedQuantity'] ?? 'unknown';
    final availableStock = errorInfo['availableStock'] ?? 'unknown';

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
                  'Available: $availableStock',
                  style: const TextStyle(color: Colors.white70),
                ),
                Text(
                  'Requested: $requestedQuantity',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Would you like us to notify you when more stock becomes available?',
                  style: TextStyle(color: Colors.white),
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
                  NavigationHelper.goToContacts(context);
                },
                child: const Text('Contact Us'),
                style: TextButton.styleFrom(foregroundColor: Colors.red[200]),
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

  // Update the addToCart method to handle insufficient stock errors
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
                        NavigationHelper.goToLogin(context);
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

            // Calculate total quantity to check if it exceeds 50
            int totalQuantity = 0;
            for (final productId in _quantities.keys) {
              final variants = _quantities[productId]!;
              for (final variantKey in variants.keys) {
                totalQuantity += variants[variantKey]!;
              }
            }

            try {
              // Add one variant at a time for better error handling
              bool hasStockError = false;
              Map<String, dynamic>? lastStockError;

              for (final productId in _quantities.keys) {
                final product = products.firstWhere(
                  (p) => p.id.toString() == productId,
                );
                final variants = _quantities[productId]!;

                for (final variantKey in variants.keys) {
                  final quantity = variants[variantKey]!;
                  if (quantity <= 0) continue;

                  // Extract color and size from variant key
                  final parts = variantKey.split('-');
                  if (parts.length != 2) continue;

                  final colorHex = parts[0];
                  final size = parts[1];

                  // Debug logging
                  print(
                    'Processing variant: key=$variantKey, colorHex=$colorHex, size=$size, quantity=$quantity',
                  );

                  // Fetch the product variants to find the one that matches our color and size
                  try {
                    // Get the product variant view model
                    final productVariantViewModel = ref.read(
                      viewModel.productVariantViewModelProvider,
                    );

                    // Get variants for this product
                    final productVariants = await productVariantViewModel
                        .getProductVariants(product.id);

                    // Find the variant that matches our color and size
                    final matchingVariant = productVariants.firstWhere(
                      (variant) {
                        // Pad to 8 chars to ensure consistent format (AARRGGBB)
                        // Use toUnsigned(32) and toLowerCase for consistent comparison
                        final variantColorHex =
                            '#${variant.color.value.toUnsigned(32).toRadixString(16).padLeft(8, '0').substring(2).toLowerCase()}';
                        final matches =
                            variantColorHex == colorHex.toLowerCase() &&
                            variant.size == size;
                        print(
                          'Comparing: variantColorHex=$variantColorHex vs colorHex=${colorHex.toLowerCase()}, variantSize=${variant.size} vs size=$size, matches=$matches',
                        );
                        return matches;
                      },
                      orElse:
                          () =>
                              throw Exception(
                                'Variant not found for color $colorHex and size $size',
                              ),
                    );

                    print(
                      'Found matching variant: id=${matchingVariant.id}, color=${matchingVariant.color}, size=${matchingVariant.size}',
                    );

                    final variantId = matchingVariant.id;

                    try {
                      final errorMessage = await ref
                          .read(cartProvider.notifier)
                          .addToCart(product.id, variantId, quantity, null);

                      if (errorMessage != null) {
                        if (errorMessage.contains('Insufficient stock')) {
                          hasStockError = true;
                          // Create a map with the error info since we don't get it from the provider
                          lastStockError = {
                            'error': 'insufficient_stock',
                            'productId': product.id,
                            'variantId': variantId,
                            'requestedQuantity': quantity,
                            'availableStock':
                                0, // We don't have the actual value
                          };
                        } else {
                          // Show generic error message
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(SnackBar(content: Text(errorMessage)));
                        }
                      }
                    } catch (e) {
                      print('Error adding variant $variantId to cart: $e');
                      // Continue to add other items
                    }
                  } catch (e) {
                    print(
                      'Error finding variant for color $colorHex and size $size: $e',
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error finding variant: $e')),
                    );
                  }
                }
              }

              // Show insufficient stock dialog if needed
              if (hasStockError && lastStockError != null) {
                _showInsufficientStockDialog(lastStockError);
              }

              // Rest of the existing code...
            } catch (e) {
              print('Error in customizable add to cart: $e');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error adding to cart: $e')),
              );
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                // Force UI update by invalidating provider
                ref.invalidate(cartProvider);
                // Refresh stock data to reflect potential changes
                refreshStockProviders(ref);
                // Fetch updated cart state
                ref.read(cartProvider.notifier).fetchCart();
              }
            });

            // Show 50% payment notification if total quantity is over 50
            if (totalQuantity > 50) {
              showDialog(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text(
                        'Bulk Order Payment Plan',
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
                            'For orders over 50 items, you only need to pay 50% upfront.',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'The remaining 50% will be due after delivery.',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'This payment plan will be automatically applied at checkout.',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Got it'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            NavigationHelper.goToCheckout(context);
                          },
                          child: const Text('Go to Cart'),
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
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to cart successfully')),
              );
            }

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
    // Required call for AutomaticKeepAliveClientMixin to work properly
    super.build(context);

    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final halfScreenHeight = screenHeight / 2;

    // Watch the auth state to rebuild UI when user logs in/out
    final authState = ref.watch(authStateProvider);

    // Check if we're in mobile view - hide drawer since bottom nav bar handles navigation
    final isMobile = ResponsiveUtils.isMobile(context);

    return SafeArea(
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.white,
        // Only show drawer on desktop - mobile uses bottom nav bar
        drawer: isMobile ? null : const AppDrawer(),
        body: NestedScrollView(
          controller: _scrollController,
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SliverAppBar(
                expandedHeight: halfScreenHeight,
                floating: true,
                pinned: true,
                snap: false,
                elevation: innerBoxIsScrolled ? 4 : 0,
                backgroundColor: Colors.white,
                title: AnimatedOpacity(
                  opacity: _isScrolled ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 300),
                  child: Row(
                    children: [
                      Image.asset('assets/logo-transparent.png', width: 30),
                      const SizedBox(width: 8),
                      Text(
                        'Custom Products',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.red[200],
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.zero,
                  title: const SizedBox.shrink(),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background image
                      Hero(
                        tag: 'product-header-image',
                        child: Image.asset(
                          'assets/sliverbar.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                        ),
                      ),
                      // Gradient overlay for better text readability
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.5),
                              Colors.black.withOpacity(0.2),
                              Colors.transparent,
                            ],
                            stops: const [0.1, 0.5, 0.9],
                          ),
                        ),
                      ),
                      // Centered text overlay
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Customize Your Products',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 10.0,
                                      color: Colors.black,
                                      offset: Offset(2.0, 2.0),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Add your logo and create personalized items',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 8.0,
                                      color: Colors.black,
                                      offset: Offset(2.0, 2.0),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),
                              ElevatedButton(
                                onPressed: () {
                                  // Use the existing _scrollController instead of PrimaryScrollController
                                  if (_scrollController.hasClients) {
                                    _scrollController.animateTo(
                                      halfScreenHeight,
                                      duration: const Duration(
                                        milliseconds: 500,
                                      ),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  backgroundColor: Colors.red[200],
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 30,
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Text(
                                  'Start Customizing',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Nav bar removed - NavigationShell provides the top nav bar for desktop
                    ],
                  ),
                  collapseMode: CollapseMode.parallax,
                ),
                automaticallyImplyLeading: false,
              ),
            ];
          },
          // Body with conditional loading indicator
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child:
                _isLoading
                    ? LoadingIndicator(
                      key: const ValueKey('loading'),
                      message: _loadingMessage,
                      showProgressBar: true,
                      backgroundColor: Colors.white,
                      isFullScreen: true,
                    )
                    : _hasError
                    ? Container(
                      key: const ValueKey('error'),
                      child: _buildErrorContent(),
                    )
                    : Container(
                      key: const ValueKey('content'),
                      child: _buildProductContent(),
                    ),
          ),
        ),
      ),
    );
  }

  // Error content widget
  Widget _buildErrorContent() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 24),
            const Text(
              'Failed to load products',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _retryLoading,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // Product content widget
  Widget _buildProductContent() {
    return ref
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

            // Get screen width to determine layout
            final screenWidth = MediaQuery.of(context).size.width;
            final isMobile = screenWidth < 800; // Threshold for mobile layout

            // Use Column for mobile, Row for desktop
            return isMobile
                ? _buildMobileLayout(products, totalItems, totalPrice)
                : _buildDesktopLayout(products, totalItems, totalPrice);
          },
          loading:
              () => LoadingIndicator(
                message: 'Loading products...',
                showProgressBar: true,
                backgroundColor: Colors.white,
                isFullScreen: true,
              ),
          error:
              (error, stack) => Container(
                color: Colors.white,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 60,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Error loading products',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          error.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(productListProvider);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
        );
  }

  // Mobile layout (stacked vertically)
  Widget _buildMobileLayout(
    List<custom.Product> products,
    int totalItems,
    double totalPrice,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Categories and Logo section
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductTypesSelector(
                      products: products,
                      selectedCategories: _selectedCategories,
                      onCategorySelected: (category, isSelected) {
                        setState(() {
                          if (isSelected) {
                            _selectedCategories.add(category);
                          } else {
                            _selectedCategories.remove(category);
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    LogoUploader(
                      onPickImage: _pickImage,
                      hasUploadedLogo: _imageBytes != null,
                    ),
                    if (_imageBytes != null) ...[
                      const SizedBox(height: 20),
                      ImageControls(onMove: _moveImage, onResize: _resizeImage),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Products section
            ...products
                .where(
                  (product) =>
                      _selectedCategories.isEmpty ||
                      _selectedCategories.contains(product.category),
                )
                .map(
                  (product) => ProductCardCustomizable(
                    product: product,
                    imageBytes: _imageBytes,
                    imageTop: _imageTop,
                    imageLeft: _imageLeft,
                    imageWidth: _imageWidth,
                    imageHeight: _imageHeight,
                    selectedColors:
                        _selectedColors[product.id.toString()] ?? [],
                    selectedSizes: _selectedSizes[product.id.toString()] ?? [],
                    quantities: _quantities[product.id.toString()] ?? {},
                    logoScale: 1.0, // Added missing parameter
                    logoOffsetX: 0.0, // Added missing parameter
                    logoOffsetY: 0.0, // Added missing parameter
                    isPreview: false, // Added missing parameter
                    onColorSelected: (color, isSelected) {
                      setState(() {
                        final updatedColors = List<Color>.from(
                          _selectedColors[product.id.toString()] ?? [],
                        );
                        if (isSelected) {
                          updatedColors.add(color);
                        } else {
                          updatedColors.remove(color);
                        }
                        _selectedColors[product.id.toString()] = updatedColors;
                      });
                    },
                    onSizeSelected: (size, isSelected) {
                      setState(() {
                        final updatedSizes = List<String>.from(
                          _selectedSizes[product.id.toString()] ?? [],
                        );
                        if (isSelected) {
                          updatedSizes.add(size);
                        } else {
                          updatedSizes.remove(size);
                        }
                        _selectedSizes[product.id.toString()] = updatedSizes;
                      });
                    },
                    onQuantityChanged: (variantKey, quantity) {
                      setState(() {
                        final newQuantities =
                            Map<String, Map<String, int>>.from(_quantities);
                        newQuantities[product.id.toString()] ??= {};
                        newQuantities[product.id.toString()]![variantKey] =
                            quantity;
                        _quantities = newQuantities;
                      });
                    },
                  ),
                )
                .toList(),

            const SizedBox(height: 16),
            const Divider(color: Colors.grey),

            // Summary and checkout
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    PriceSummary(
                      totalItems: totalItems,
                      totalPrice: totalPrice,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: CustomButton(
                        text: 'Add to Cart',
                        onTap:
                            () => _addToCart(products.cast<custom.Product>()),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Desktop layout (side-by-side)
  Widget _buildDesktopLayout(
    List<custom.Product> products,
    int totalItems,
    double totalPrice,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            controller: _leftPanelController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProductTypesSelector(
                  products: products,
                  selectedCategories: _selectedCategories,
                  onCategorySelected: (category, isSelected) {
                    setState(() {
                      if (isSelected) {
                        _selectedCategories.add(category);
                      } else {
                        _selectedCategories.remove(category);
                      }
                    });
                  },
                ),
                const SizedBox(height: 32),
                LogoUploader(
                  onPickImage: _pickImage,
                  hasUploadedLogo: _imageBytes != null,
                ),
                if (_imageBytes != null) ...[
                  const SizedBox(height: 20),
                  ImageControls(onMove: _moveImage, onResize: _resizeImage),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _rightPanelController,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...products
                      .where(
                        (product) =>
                            _selectedCategories.isEmpty ||
                            _selectedCategories.contains(product.category),
                      )
                      .map(
                        (product) => ProductCardCustomizable(
                          product: product,
                          imageBytes: _imageBytes,
                          imageTop: _imageTop,
                          imageLeft: _imageLeft,
                          imageWidth: _imageWidth,
                          imageHeight: _imageHeight,
                          selectedColors:
                              _selectedColors[product.id.toString()] ?? [],
                          selectedSizes:
                              _selectedSizes[product.id.toString()] ?? [],
                          quantities: _quantities[product.id.toString()] ?? {},
                          logoScale: 1.0, // Added missing parameter
                          logoOffsetX: 0.0, // Added missing parameter
                          logoOffsetY: 0.0, // Added missing parameter
                          isPreview: false, // Added missing parameter
                          onColorSelected: (color, isSelected) {
                            setState(() {
                              final updatedColors = List<Color>.from(
                                _selectedColors[product.id.toString()] ?? [],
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
                          onSizeSelected: (size, isSelected) {
                            setState(() {
                              final updatedSizes = List<String>.from(
                                _selectedSizes[product.id.toString()] ?? [],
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
                          onQuantityChanged: (variantKey, quantity) {
                            setState(() {
                              final newQuantities =
                                  Map<String, Map<String, int>>.from(
                                    _quantities,
                                  );
                              newQuantities[product.id.toString()] ??= {};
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
                  PriceSummary(totalItems: totalItems, totalPrice: totalPrice),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Add to Cart',
                    onTap: () => _addToCart(products.cast<custom.Product>()),
                  ),
                  const SizedBox(height: 40),
                  // Add product reviews
                  for (final product in products
                      .where((p) => _selectedCategories.contains(p.category))
                      .take(
                        1,
                      )) // Show reviews for the first product in the selected category
                    ProductReviews(productId: product.id),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
