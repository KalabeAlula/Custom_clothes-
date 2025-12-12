import 'package:custom_ware_clothes/Core/chapa_service.dart';
import 'package:custom_ware_clothes/Core/telebirr_service.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';

import 'package:custom_ware_clothes/View/orderView.dart';
import 'package:custom_ware_clothes/config.dart';

import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_logo_info.dart';
import 'package:custom_ware_clothes/widgets/utils/currency_formatter.dart';

import 'package:custom_ware_clothes/widgets/cart/large_order_disclaimer.dart';
import 'package:custom_ware_clothes/widgets/cart/order_summary_card.dart';
import 'package:custom_ware_clothes/widgets/cart/checkout_form.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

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
  String _selectedPaymentMethod = 'Chapa'; // Default payment method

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

  // Process payment using Chapa or Telebirr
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
      final totalCartAmount = ref.read(cartProvider.notifier).totalPrice;

      // Calculate total items and determine if this is a large order
      final totalItems = cartItems.fold<int>(
        0,
        (sum, item) => sum + item.quantity,
      );

      // For large orders (more than 50 items), only charge 50%
      final isLargeOrder = totalItems > 50;
      final totalAmount =
          isLargeOrder ? totalCartAmount * 0.5 : totalCartAmount;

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
        id: '', // Let database generate UUID
        userId: currentUser.id,
        email: _emailController.text,
        fullName: _fullNameController.text,
        items: orderItems,
        totalPrice: totalCartAmount, // Store the full price in the order
        status: 'pending',
        paymentStatus:
            isLargeOrder
                ? 'partial'
                : 'pending', // Mark as partial payment for large orders
        chapaTxRef: _selectedPaymentMethod == 'Chapa' ? txRef : null,
        teleBirrTxRef: _selectedPaymentMethod == 'Telebirr' ? txRef : null,
        orderDate: DateTime.now(),
        shippingAddress: shippingAddress,
        paymentMethod: _selectedPaymentMethod,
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
      print('Payment Method: $_selectedPaymentMethod');
      print('Total amount: $totalAmount');

      Map<String, dynamic> result;

      if (_selectedPaymentMethod == 'Chapa') {
        // Process with Chapa payment
        print('Currency: ${ChapaConfig.currency}');
        print('Callback URL: ${ChapaConfig.callbackUrl}');
        print('Using Chapa key: ${ChapaConfig.secretKey.substring(0, 10)}...');

        // Split full name into first and last name for Chapa
        final fullName = _fullNameController.text.trim();
        final nameParts = fullName.split(' ');
        final firstName = nameParts.isNotEmpty ? nameParts.first : 'Customer';
        final lastName =
            nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'User';

        result = await ChapaService.initializePayment(
          amount: totalAmount.toString(),
          currency: ChapaConfig.currency,
          email: _emailController.text,
          firstName: firstName,
          lastName: lastName,
          txRef: txRef,
          callbackUrl: ChapaConfig.callbackUrl,
          title: 'Custom Ware Clothes - Birr Payment',
          description:
              isLargeOrder
                  ? 'Initial 50% payment of ${CurrencyFormatter.formatCurrency(totalAmount)} for large order (${totalItems} items) from Custom Ware Clothes. Remaining balance due on delivery: ${CurrencyFormatter.formatCurrency(totalCartAmount - totalAmount)}'
                  : 'Payment of ${CurrencyFormatter.formatCurrency(totalAmount)} for ${cartItems.length} items from Custom Ware Clothes',
        );

        print('Chapa result: $result');
      } else {
        // Process with Telebirr payment
        print('Currency: ${TelebirrConfig.currency}');
        print('Using Telebirr credentials');

        result = await TelebirrService.initializePayment(
          amount: totalAmount.toString(),
          currency: TelebirrConfig.currency,
          phoneNumber: _phoneController.text,
          txRef: txRef,
          description:
              isLargeOrder
                  ? 'Initial 50% payment for large order (${totalItems} items) from Custom Ware Clothes'
                  : 'Payment for ${cartItems.length} items from Custom Ware Clothes',
        );

        print('Telebirr result: $result');
      }

      if (result['success']) {
        // Open the checkout URL
        final checkoutUrl = result['data']['checkout_url'];

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening payment page for $_selectedPaymentMethod'),
            ),
          );
        }

        if (_selectedPaymentMethod == 'Chapa') {
          await ChapaService.openCheckoutUrl(checkoutUrl);
        } else {
          await TelebirrService.openCheckoutUrl(checkoutUrl);
        }

        // Navigate to success page or show success message
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(
            '/checkout/success',
            arguments: {
              'txRef': txRef,
              'items': cartItems,
              'total': totalAmount,
              'orderId': createdOrder.id,
              'paymentMethod': _selectedPaymentMethod,
            },
          );
        }
      } else {
        setState(() {
          _errorMessage = 'Payment error: ${result['message']}';
        });

        // For development purposes in case you need to bypass the error
        if ((_selectedPaymentMethod == 'Chapa' &&
                ChapaConfig.useMockResponse) ||
            (_selectedPaymentMethod == 'Telebirr' &&
                TelebirrConfig.useMockResponse)) {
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
                  'paymentMethod': _selectedPaymentMethod,
                },
              );
            }
          });
        }
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorMessage = 'An error occurred: $e';
      });
      print('Payment processing error: $e');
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

    // Calculate total items
    final totalItems = cartItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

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
                          OrderSummaryCard(
                            items: cartItems,
                            totalPrice: totalPrice,
                          ),
                          const SizedBox(height: 24),

                          // Large order payment policy disclaimer
                          LargeOrderDisclaimer(
                            totalItems: totalItems,
                            totalPrice: totalPrice,
                          ),

                          // Shipping and contact form
                          CheckoutForm(
                            formKey: _formKey,
                            emailController: _emailController,
                            fullNameController: _fullNameController,
                            phoneController: _phoneController,
                            addressController: _addressController,
                            cityController: _cityController,
                          ),
                          const SizedBox(height: 24),

                          // Payment method selection
                          Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Payment Method',
                                    style: GoogleFonts.oswald(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Radio buttons for payment methods
                                  RadioListTile<String>(
                                    title: const Text(
                                      'Pay with Chapa (Credit/Debit Card)',
                                    ),
                                    value: 'Chapa',
                                    groupValue: _selectedPaymentMethod,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedPaymentMethod = value!;
                                      });
                                    },
                                    activeColor: Colors.blue,
                                  ),
                                  RadioListTile<String>(
                                    title: const Text(
                                      'Pay with Telebirr (Mobile Money)',
                                    ),
                                    value: 'Telebirr',
                                    groupValue: _selectedPaymentMethod,
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedPaymentMethod = value!;
                                      });
                                    },
                                    activeColor: Colors.blue,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Display custom logo information if applicable
                          const CustomLogoInfo(),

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

                          // Payment button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child:
                                _isProcessing
                                    ? const Center(
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.blue,
                                            ),
                                      ),
                                    )
                                    : CustomButton(
                                      text:
                                          'Purchase with ${_selectedPaymentMethod}',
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
}
