import 'package:custom_ware_clothes/Core/logo_payment_processor.dart';

import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CheckoutSuccessPage extends ConsumerStatefulWidget {
  final String txRef;
  final List<CartItem> items;
  final double total;
  final String? orderId;
  final String paymentMethod;

  const CheckoutSuccessPage({
    Key? key,
    required this.txRef,
    required this.items,
    required this.total,
    this.orderId,
    required this.paymentMethod,
  }) : super(key: key);

  @override
  ConsumerState<CheckoutSuccessPage> createState() =>
      _CheckoutSuccessPageState();
}

class _CheckoutSuccessPageState extends ConsumerState<CheckoutSuccessPage> {
  bool _processingLogo = false;
  String? _logoMessage;
  CustomLogo? _finalizedLogo;

  @override
  void initState() {
    super.initState();

    // Clear the cart after successful payment
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).clearCart();

      // Process any pending logos
      _processLogos();
    });
  }

  Future<void> _processLogos() async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) return;

    setState(() {
      _processingLogo = true;
      _logoMessage = "Processing your uploaded logo...";
    });

    try {
      // Check if user has any unpaid logos
      final customLogoView = CustomLogoView();
      final unpaidLogos = await customLogoView.getUnpaidLogos(currentUser.id);

      if (unpaidLogos.isEmpty) {
        setState(() {
          _processingLogo = false;
          _logoMessage = null;
        });
        return;
      }

      // Get most recent unpaid logo
      final latestLogo = unpaidLogos.first;

      // Process the logo
      final logoProcessor = LogoPaymentProcessor();
      final processedLogo = await logoProcessor.processLogoAfterPayment(
        txRef: widget.txRef,
        logoId: latestLogo.id,
        userId: currentUser.id,
        orderId: widget.orderId ?? '0',
        paymentMethod: widget.paymentMethod,
      );

      setState(() {
        _processingLogo = false;
        _finalizedLogo = processedLogo;
        _logoMessage =
            processedLogo != null
                ? "Your custom logo has been saved!"
                : "There was an issue processing your logo. Please contact support.";
      });
    } catch (e) {
      setState(() {
        _processingLogo = false;
        _logoMessage = "Error processing logo: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Payment Success',
          style: GoogleFonts.oswald(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.black,
      ),
      body: Container(
        color: Colors.black,
        width: double.infinity,
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 100,
                ),
                const SizedBox(height: 24),
                Text(
                  'Payment Successful!',
                  style: GoogleFonts.oswald(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Paid via ${widget.paymentMethod}',
                  style: TextStyle(fontSize: 16, color: Colors.grey[400]),
                ),
                const SizedBox(height: 16),
                Text(
                  'Thank you for your purchase',
                  style: TextStyle(fontSize: 18, color: Colors.grey[300]),
                ),
                const SizedBox(height: 24),
                Card(
                  color: Colors.grey[900],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Order Reference:',
                              style: TextStyle(color: Colors.white70),
                            ),
                            Text(
                              widget.txRef,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Items:',
                              style: TextStyle(color: Colors.white70),
                            ),
                            Text(
                              '${widget.items.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total:',
                              style: TextStyle(color: Colors.white70),
                            ),
                            Text(
                              '\$${widget.total.toStringAsFixed(2)}',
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
                ),
                if (_processingLogo || _logoMessage != null) ...[
                  const SizedBox(height: 24),
                  Card(
                    color: Colors.grey[900],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.image, color: Colors.white70),
                              const SizedBox(width: 8),
                              const Text(
                                'Custom Logo:',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              if (_processingLogo)
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_logoMessage != null)
                            Text(
                              _logoMessage!,
                              style: TextStyle(
                                color:
                                    _finalizedLogo != null
                                        ? Colors.green
                                        : Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: CustomButton(
                    text: 'Continue Shopping',
                    onTap: () {
                      Navigator.of(context).pushReplacementNamed('/');
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
