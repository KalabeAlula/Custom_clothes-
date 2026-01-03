import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Provider/color_mappings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';

class CartDrawer extends StatelessWidget {
  const CartDrawer({Key? key}) : super(key: key);

  /// Builds a reusable IconButton for the drawer with a disabled state.
  Widget _buildDrawerItem({
    required IconData icon,
    required VoidCallback? onPressed,
    bool isDisabled = false,
    Color color = Colors.white, // Default color for the icon
    Color? splashColor,
  }) {
    return IconButton(
      icon: Icon(
        icon,
        // Use a grey color if the button is disabled, otherwise use the provided color.
        color: isDisabled ? Colors.grey[600] : color,
        size: 20,
      ),
      // Set onPressed to null to automatically disable the button.
      onPressed: isDisabled ? null : onPressed,
      splashColor: splashColor,
      splashRadius: 20,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final cartItems = ref.watch(cartProvider);
        final cartNotifier = ref.read(cartProvider.notifier);
        final totalPrice = cartNotifier.totalPrice;
        final isCartEmpty = cartItems.isEmpty;
        final colorLookup = ref.watch(colorNameProvider);

        return Drawer(
          width:
              MediaQuery.of(context).size.width > 600
                  ? 400
                  : MediaQuery.of(context).size.width * 0.85,
          backgroundColor: Colors.white,

          elevation: 8,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Your Cart',
                      style: GoogleFonts.oswald(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black),
                      onPressed: () => Navigator.of(context).pop(),
                      splashColor: Colors.red[200],
                      splashRadius: 20,
                    ),
                  ],
                ),
                const Divider(color: Colors.white30),
                if (isCartEmpty) ...[
                  const Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 80,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Your cart is empty',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Add items to get started!',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return Card(
                          color: Colors.grey[900],
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              children: [
                                // Product image
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: CachedNetworkImage(
                                    imageUrl: item.product.imageUrl,
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                    placeholder:
                                        (context, url) => Container(
                                          width: 60,
                                          height: 60,
                                          color: Colors.grey[700],
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white54,
                                            ),
                                          ),
                                        ),
                                    errorWidget:
                                        (context, url, error) => Container(
                                          width: 60,
                                          height: 60,
                                          color: Colors.grey[700],
                                          child: const Icon(
                                            Icons.image_not_supported,
                                            color: Colors.white54,
                                          ),
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Product details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        'Size: ${item.size} | Color: ${colorLookup.getColorName(item.color)}',
                                        style: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 12,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            formatCurrency(item.price),
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                          const Text(
                                            ' x ',
                                            style: TextStyle(
                                              color: Colors.white54,
                                            ),
                                          ),
                                          Text(
                                            '${item.quantity}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            formatCurrency(
                                              item.price * item.quantity,
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Quantity controls using the new helper method
                                Column(
                                  children: [
                                    _buildDrawerItem(
                                      icon: Icons.add_circle_outline,
                                      onPressed:
                                          () => cartNotifier.updateQuantity(
                                            item.id,
                                            item.quantity + 1,
                                          ),
                                      splashColor: Colors.green[200],
                                    ),
                                    _buildDrawerItem(
                                      icon: Icons.remove_circle_outline,
                                      onPressed:
                                          () => cartNotifier.updateQuantity(
                                            item.id,
                                            item.quantity - 1,
                                          ),
                                      isDisabled: item.quantity <= 1,
                                      splashColor: Colors.amber[200],
                                    ),
                                    _buildDrawerItem(
                                      icon: Icons.delete_outline,
                                      onPressed:
                                          () => cartNotifier.removeFromCart(
                                            item.id,
                                          ),
                                      color: Colors.red,
                                      splashColor: Colors.red[200],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const Divider(color: Colors.white30),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: GoogleFonts.oswald(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          formatCurrency(totalPrice),
                          style: GoogleFonts.oswald(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Large order payment policy message
                  Builder(
                    builder: (context) {
                      // Calculate total items
                      final totalItems = cartItems.fold<int>(
                        0,
                        (sum, item) => sum + item.quantity,
                      );

                      // Show message for large orders
                      if (totalItems > 50) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.amber[900]!.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.amber[300]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: Colors.amber,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Large Order Policy',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'For orders with more than 50 items, only 50% payment is required at checkout. Remaining balance due on delivery.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(width: 8),
                      Expanded(
                        child: CustomButton(
                          text: 'Clear',
                          onTap: () => cartNotifier.clearCart(),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: CustomButton(
                          text: 'Checkout',
                          onTap: () {
                            Navigator.of(
                              context,
                            ).pop(); // Close the drawer first
                            context.go('/checkout');
                          },
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // The local colorToString method is kept for backward compatibility
  // but we'll use the provider-based approach above
  String colorToString(Color color) {
    // Map of common colors to their names
    final Map<int?, String> colorNames = {
      0xFFFFFFFF: 'White',
      0xFF000000: 'Black',
      0xFFFF0000: 'Red',
      0xFF00FF00: 'Green',
      0xFF0000FF: 'Blue',
      0xFFFFFF00: 'Yellow',
      0xFF00FFFF: 'Cyan',
      0xFFFF00FF: 'Magenta',
      0xFFFFA500: 'Orange',
      0xFF800080: 'Purple',
      0xFF008000: 'Green',
      0xFF808080: 'Gray',
      0xFFC0C0C0: 'Silver',
      0xFF800000: 'Maroon',
      0xFF808000: 'Olive',
      0xFF008080: 'Teal',
      0xFF000080: 'Navy',
      Colors.red.value: 'Red',
      Colors.red[100]?.value: 'Light Red',
      Colors.red[300]?.value: 'Red',
      Colors.red[500]?.value: 'Red',
      Colors.red[700]?.value: 'Dark Red',
      Colors.red[900]?.value: 'Dark Red',

      Colors.pink.value: 'Pink',
      Colors.pink[100]?.value: 'Light Pink',
      Colors.pink[300]?.value: 'Pink',
      Colors.pink[500]?.value: 'Pink',
      Colors.pink[700]?.value: 'Dark Pink',
      Colors.pink[900]?.value: 'Dark Pink',

      Colors.purple.value: 'Purple',
      Colors.purple[100]?.value: 'Light Purple',
      Colors.purple[300]?.value: 'Purple',
      Colors.purple[500]?.value: 'Purple',
      Colors.purple[700]?.value: 'Dark Purple',
      Colors.purple[900]?.value: 'Dark Purple',

      Colors.deepPurple.value: 'Deep Purple',
      Colors.indigo.value: 'Indigo',
      Colors.blue.value: 'Blue',
      Colors.lightBlue.value: 'Light Blue',
      Colors.cyan.value: 'Cyan',
      Colors.teal.value: 'Teal',
      Colors.green.value: 'Green',
      Colors.lightGreen.value: 'Light Green',
      Colors.lime.value: 'Lime',
      Colors.yellow.value: 'Yellow',
      Colors.amber.value: 'Amber',
      Colors.orange.value: 'Orange',
      Colors.orange[100]?.value: 'Light Orange',
      Colors.orange[300]?.value: 'Orange',
      Colors.orange[500]?.value: 'Orange',
      Colors.orange[700]?.value: 'Dark Orange',
      Colors.orange[900]?.value: 'Dark Orange',

      Colors.deepOrange.value: 'Deep Orange',
      Colors.brown.value: 'Brown',
      Colors.grey.value: 'Grey',
      Colors.blueGrey.value: 'Blue Grey',
    };

    // Try to find an exact matching color
    final exactMatch = colorNames[color.value];
    if (exactMatch != null) {
      return exactMatch;
    }

    // Find closest color by calculating color distance
    int minDistance = 0xFFFFFF;
    String closestName = 'Unknown';

    for (final entry in colorNames.entries) {
      final namedColor = entry.key;
      if (namedColor == null) continue;

      final colorDist = _colorDistance(color.value, namedColor);

      if (colorDist < minDistance) {
        minDistance = colorDist;
        closestName = entry.value;
      }
    }

    return closestName;
  }

  // Helper function to calculate "distance" between two colors
  int _colorDistance(int c1, int c2) {
    int r1 = (c1 >> 16) & 0xFF;
    int g1 = (c1 >> 8) & 0xFF;
    int b1 = c1 & 0xFF;

    int r2 = (c2 >> 16) & 0xFF;
    int g2 = (c2 >> 8) & 0xFF;
    int b2 = c2 & 0xFF;

    return (r1 - r2).abs() + (g1 - g2).abs() + (b1 - b2).abs();
  }
}

// Configure the scaffold in main app
class CartDrawerWrapper extends ConsumerStatefulWidget {
  final Widget child;

  const CartDrawerWrapper({Key? key, required this.child}) : super(key: key);

  @override
  ConsumerState<CartDrawerWrapper> createState() => _CartDrawerWrapperState();
}

class _CartDrawerWrapperState extends ConsumerState<CartDrawerWrapper> {
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    // Load cart data when component mounts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isDisposed) {
        // Explicitly force a refresh of the cart data
        ref.invalidate(cartProvider);
        ref.read(cartProvider.notifier).fetchCart();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refetch cart data when dependencies change (like user state)
    if (mounted && !_isDisposed) {
      // Use addPostFrameCallback to schedule the update after the current build cycle
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isDisposed) {
          ref.read(cartProvider.notifier).fetchCart();
        }
      });
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed) {
      return const SizedBox.shrink();
    }

    return Scaffold(body: widget.child, endDrawer: const CartDrawer());
  }
}

// Helper function to format currency as Ethiopian Birr
String formatCurrency(double amount) {
  return 'Br ${amount.toStringAsFixed(2)}';
}
