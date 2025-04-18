import 'package:custom_ware_clothes/Core/chapa_service.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/Provider/color_mappings_provider.dart';
import 'package:custom_ware_clothes/View/orderView.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

// Helper function to format currency as Ethiopian Birr
String formatCurrency(double amount) {
  return 'Br ${amount.toStringAsFixed(2)}';
}

// This is kept for backward compatibility but we'll use the provider-based approach
String colorToName(Color color) {
  // Define common colors and their names
  final Map<int, String> colorNames = {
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
  };

  // Find closest named color by calculating color distance
  int minDistance = 0xFFFFFF;
  String closestName = 'Unknown';

  for (final entry in colorNames.entries) {
    final namedColor = entry.key;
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

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({Key? key}) : super(key: key);

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isProcessing = false;
  String? _errorMessage;

  // Form fields
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  final Orderview _orderView = Orderview();

  @override
  void dispose() {
    _emailController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Prefill form with user data if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userAsync = ref.read(currentUserProvider);
      userAsync.when(
        data: (user) {
          if (user != null) {
            setState(() {
              _emailController.text = user.email ?? '';
              _fullNameController.text = user.fullName ?? '';
              _phoneController.text = user.phone ?? '';
              _addressController.text = user.address ?? '';
            });
          }
        },
        loading: () {},
        error: (_, __) {},
      );
    });
  }

  // Generate a random transaction reference
  String _generateTxRef() {
    final random = Random();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final randomString =
        List.generate(
          10,
          (index) => chars[random.nextInt(chars.length)],
        ).join();
    return 'tx-$randomString-${DateTime.now().millisecondsSinceEpoch}';
  }

  // Process payment using Chapa
  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final cartItems = ref.read(cartProvider);
      final totalAmount = ref.read(cartProvider.notifier).totalPrice;

      if (cartItems.isEmpty) {
        setState(() {
          _isProcessing = false;
          _errorMessage = 'Your cart is empty';
        });
        return;
      }

      // Get current user
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) {
        setState(() {
          _isProcessing = false;
          _errorMessage = 'You need to be logged in to checkout';
        });
        return;
      }

      // Convert cart items to order items
      final orderItems =
          cartItems.map((item) {
            return OrderItem(
              productId: item.product.id,
              productVariantId: item.productVariantId,
              name: item.product.name,
              price: item.price,
              quantity: item.quantity,
              color: item.color,
              size: item.size,
            );
          }).toList();

      // Prepare the checkout
      final txRef = _generateTxRef();

      // Create an order entry in pending status
      final shippingAddress =
          '${_addressController.text}, ${_cityController.text}';
      final order = custom.Order(
        id: 0, // Will be assigned by the database
        userId: currentUser.id,
        email: _emailController.text,
        fullName: _fullNameController.text,
        items: orderItems,
        totalPrice: totalAmount,
        status: 'pending',
        paymentStatus: 'pending',
        chapaTxRef: txRef,
        orderDate: DateTime.now(),
        shippingAddress: shippingAddress,
      );

      // Create the order in the database
      final createdOrder = await _orderView.createOrder(order);
      if (createdOrder == null) {
        setState(() {
          _isProcessing = false;
          _errorMessage = 'Failed to create order';
        });
        return;
      }

      // Show debug info in the UI during development
      print('Starting payment process with txRef: $txRef');
      print('Total amount: $totalAmount');
      print('Currency: ${ChapaConfig.currency}');
      print('Callback URL: ${ChapaConfig.callbackUrl}');
      print('Using Chapa key: ${ChapaConfig.secretKey.substring(0, 10)}...');
      print('Created order with ID: ${createdOrder.id}');

      final result = await ChapaService.initializePayment(
        amount: totalAmount.toString(),
        currency: ChapaConfig.currency,
        email: _emailController.text,
        firstName: _fullNameController.text,
        lastName: "", // Passing empty string as we're now using full name
        txRef: txRef,
        callbackUrl: ChapaConfig.callbackUrl,
        title: 'Custom Ware Clothes - Birr Payment',
        description:
            'Payment of ${formatCurrency(totalAmount)} for ${cartItems.length} items from Custom Ware Clothes',
      );

      print('Chapa result: $result');

      if (result['success']) {
        // Open the checkout URL
        final checkoutUrl = result['data']['checkout_url'];

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening payment page: $checkoutUrl')),
          );
        }

        await ChapaService.openCheckoutUrl(checkoutUrl);

        // Navigate to success page or show success message
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(
            '/checkout/success',
            arguments: {
              'txRef': txRef,
              'items': cartItems,
              'total': totalAmount,
              'orderId': createdOrder.id,
            },
          );
        }
      } else {
        setState(() {
          _errorMessage = 'Payment error: ${result['message']}';
        });

        // For development purposes in case you need to bypass the error
        if (ChapaConfig.useMockResponse) {
          Future.delayed(Duration(seconds: 3), () {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Using mock success for development'),
                ),
              );

              Navigator.of(context).pushReplacementNamed(
                '/checkout/success',
                arguments: {
                  'txRef': txRef,
                  'items': cartItems,
                  'total': totalAmount,
                  'orderId': createdOrder.id,
                },
              );
            }
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: $e';
      });
      print('Exception in checkout: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartItems = ref.watch(cartProvider);
    final totalPrice = ref.read(cartProvider.notifier).totalPrice;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: GoogleFonts.oswald(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.white,
        child:
            cartItems.isEmpty
                ? const Center(
                  child: Text(
                    'Your cart is empty',
                    style: TextStyle(color: Colors.black, fontSize: 18),
                  ),
                )
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 800),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Order summary
                          Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order Summary',
                                    style: GoogleFonts.oswald(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  ...cartItems.map(
                                    (item) => _buildCartItemRow(item),
                                  ),
                                  const Divider(color: Colors.white30),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Total:',
                                        style: GoogleFonts.oswald(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      Text(
                                        formatCurrency(totalPrice),
                                        style: GoogleFonts.oswald(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Shipping and contact form
                          Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Contact Information',
                                      style: GoogleFonts.oswald(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Email
                                    TextFormField(
                                      controller: _emailController,
                                      decoration: const InputDecoration(
                                        labelText: 'Email',
                                        border: OutlineInputBorder(),
                                        filled: true,
                                        fillColor: Colors.white24,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your email';
                                        }
                                        if (!RegExp(
                                          r'^[^@]+@[^@]+\.[^@]+',
                                        ).hasMatch(value)) {
                                          return 'Please enter a valid email';
                                        }
                                        return null;
                                      },
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                    const SizedBox(height: 16),

                                    // Full Name
                                    TextFormField(
                                      controller: _fullNameController,
                                      decoration: const InputDecoration(
                                        labelText: 'Full Name',
                                        border: OutlineInputBorder(),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your full name';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),

                                    // Phone
                                    TextFormField(
                                      controller: _phoneController,
                                      decoration: const InputDecoration(
                                        labelText: 'Phone Number',
                                        border: OutlineInputBorder(),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your phone number';
                                        }
                                        return null;
                                      },
                                      keyboardType: TextInputType.phone,
                                    ),
                                    const SizedBox(height: 24),

                                    Text(
                                      'Shipping Address',
                                      style: GoogleFonts.oswald(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 16),

                                    // Address
                                    TextFormField(
                                      controller: _addressController,
                                      decoration: const InputDecoration(
                                        labelText: 'Address',
                                        border: OutlineInputBorder(),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your address';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 16),

                                    // City
                                    TextFormField(
                                      controller: _cityController,
                                      decoration: const InputDecoration(
                                        labelText: 'City',
                                        border: OutlineInputBorder(),
                                        filled: true,
                                        fillColor: Colors.white,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter your city';
                                        }
                                        return null;
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Display custom logo information if applicable
                          FutureBuilder<bool>(
                            future: _checkForCustomLogo(),
                            builder: (context, snapshot) {
                              final hasCustomLogo = snapshot.data ?? false;
                              if (hasCustomLogo) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 24),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red[900]!.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.red[300]!),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.info_outline,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Custom Logo Information',
                                            style: GoogleFonts.oswald(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'You have uploaded a custom logo for your products. This logo will be permanently saved with your order after successful payment.',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),

                          // Error message (if any)
                          if (_errorMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                          // Pay with Birr button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child:
                                _isProcessing
                                    ? const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    )
                                    : CustomButton(
                                      text: 'Pay with Birr',
                                      onTap: _processPayment,
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
      ),
    );
  }

  Widget _buildCartItemRow(CartItem item) {
    final colorLookup = ref.watch(colorNameProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(
            width: MediaQuery.of(context).size.width > 600 ? 60 : 40,
            height: MediaQuery.of(context).size.width > 600 ? 60 : 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(item.product.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'Size: ${item.size} | Color: ${colorLookup.getColorName(item.color)}',
                  style: TextStyle(color: Colors.grey[800], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${item.quantity} x ${formatCurrency(item.price)}',
            style: const TextStyle(color: Colors.black),
          ),
        ],
      ),
    );
  }

  Future<bool> _checkForCustomLogo() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) return false;

      final customLogoView = CustomLogoView();
      final unpaidLogos = await customLogoView.getUnpaidLogos(currentUser.id);

      return unpaidLogos.isNotEmpty;
    } catch (e) {
      print('Error checking for custom logo: $e');
      return false;
    }
  }
}
