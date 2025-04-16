import 'package:custom_ware_clothes/Core/chapa_service.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';
import 'dart:math';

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
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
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
      final user = ref.read(authStateProvider).value;
      if (user != null) {
        _emailController.text = user.email ?? '';
      }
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

      // Prepare the checkout
      final txRef = _generateTxRef();

      // Show debug info in the UI during development
      print('Starting payment process with txRef: $txRef');
      print('Total amount: $totalAmount');
      print('Currency: ${ChapaConfig.currency}');
      print('Callback URL: ${ChapaConfig.callbackUrl}');
      print('Using Chapa key: ${ChapaConfig.secretKey.substring(0, 10)}...');

      final result = await ChapaService.initializePayment(
        amount: totalAmount.toString(),
        currency: ChapaConfig.currency,
        email: _emailController.text,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        txRef: txRef,
        callbackUrl: ChapaConfig.callbackUrl,
        title: 'Custom Ware Clothes Purchase',
        description:
            'Payment for ${cartItems.length} items from Custom Ware Clothes',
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
        backgroundColor: Colors.black,
      ),
      body: Container(
        color: Colors.black,
        child:
            cartItems.isEmpty
                ? const Center(
                  child: Text(
                    'Your cart is empty',
                    style: TextStyle(color: Colors.white, fontSize: 18),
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
                            color: Colors.grey[900],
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
                                      color: Colors.white,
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
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        '\$${totalPrice.toStringAsFixed(2)}',
                                        style: GoogleFonts.oswald(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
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
                            color: Colors.grey[900],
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
                                        color: Colors.white,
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
                                        fillColor: Colors.black45,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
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

                                    // First Name and Last Name
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TextFormField(
                                            controller: _firstNameController,
                                            decoration: const InputDecoration(
                                              labelText: 'First Name',
                                              border: OutlineInputBorder(),
                                              filled: true,
                                              fillColor: Colors.black45,
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Required';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: TextFormField(
                                            controller: _lastNameController,
                                            decoration: const InputDecoration(
                                              labelText: 'Last Name',
                                              border: OutlineInputBorder(),
                                              filled: true,
                                              fillColor: Colors.black45,
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return 'Required';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),

                                    // Phone
                                    TextFormField(
                                      controller: _phoneController,
                                      decoration: const InputDecoration(
                                        labelText: 'Phone Number',
                                        border: OutlineInputBorder(),
                                        filled: true,
                                        fillColor: Colors.black45,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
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
                                        color: Colors.white,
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
                                        fillColor: Colors.black45,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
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
                                        fillColor: Colors.black45,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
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

                          // Pay with Chapa button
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
                                      text: 'Pay with Chapa',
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
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Size: ${item.size} | Color: #${item.color.value.toRadixString(16).substring(2)}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${item.quantity} x \$${item.price.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
