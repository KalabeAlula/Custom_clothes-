import 'package:custom_ware_clothes/Core/logo_payment_processor.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:custom_ware_clothes/model/payment_verification_result.dart';
import 'package:custom_ware_clothes/services/payment_verification_service.dart';
import 'package:custom_ware_clothes/utils/navigation_helper.dart';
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
    super.key,
    required this.txRef,
    required this.items,
    required this.total,
    this.orderId,
    required this.paymentMethod,
  });

  @override
  ConsumerState<CheckoutSuccessPage> createState() =>
      _CheckoutSuccessPageState();
}

class _CheckoutSuccessPageState extends ConsumerState<CheckoutSuccessPage> {
  bool _processingLogo = false;
  bool _verifyingPayment = false;
  String? _logoMessage;
  String? _paymentMessage;
  CustomLogo? _finalizedLogo;
  PaymentVerificationResult? _verificationResult;
  int _currentAttempt = 0;
  int _maxAttempts = 3;
  bool _showRetryButton = false;

  @override
  void initState() {
    super.initState();

    // Clear the cart and verify payment after successful payment
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(cartProvider.notifier).clearCart();

      // Verify payment first, then process logos
      _verifyPayment();
    });
  }

  Future<void> _verifyPayment() async {
    if (widget.orderId == null) return;

    setState(() {
      _verifyingPayment = true;
      _paymentMessage = "Verifying your payment...";
      _showRetryButton = false;
      _currentAttempt = 0;
    });

    try {
      final verificationService = PaymentVerificationService();
      final result = await verificationService.verifyAndProcessPaymentWithRetry(
        txRef: widget.txRef,
        orderId: widget.orderId!,
        paymentMethod: widget.paymentMethod,
      );

      setState(() {
        _verifyingPayment = false;
        _verificationResult = result;
        _currentAttempt = result.attemptCount;
        _maxAttempts = 3; // This matches the service's max attempts

        if (result.success) {
          _paymentMessage = "Payment verified successfully!";
          _showRetryButton = false;
        } else {
          _paymentMessage =
              result.errorMessage ?? "Payment verification failed";
          _showRetryButton = true;
        }
      });

      if (result.success) {
        // Only process logos after payment is verified
        _processLogos();
      }
    } catch (e) {
      setState(() {
        _verifyingPayment = false;
        _paymentMessage = "Error verifying payment: $e";
        _showRetryButton = true;
      });
    }
  }

  Future<void> _retryPaymentVerification() async {
    await _verifyPayment();
  }

  Future<void> _processLogos() async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      print('CheckoutSuccessPage: No current user, skipping logo processing');
      return;
    }

    setState(() {
      _processingLogo = true;
      _logoMessage = "Processing your uploaded logo...";
    });

    try {
      // Check if user has any unpaid logos
      final customLogoView = CustomLogoView();
      final unpaidLogos = await customLogoView.getUnpaidLogos(currentUser.id);

      print('CheckoutSuccessPage: Found ${unpaidLogos.length} unpaid logos');

      if (unpaidLogos.isEmpty) {
        setState(() {
          _processingLogo = false;
          _logoMessage = null;
        });
        return;
      }

      // Get most recent unpaid logo
      final latestLogo = unpaidLogos.first;
      print(
        'CheckoutSuccessPage: Processing logo ${latestLogo.id} with fileName: ${latestLogo.fileName}',
      );

      // Process the logo
      final logoProcessor = LogoPaymentProcessor();
      final processedLogo = await logoProcessor.processLogoAfterPayment(
        txRef: widget.txRef,
        logoId: latestLogo.id,
        userId: currentUser.id,
        orderId: widget.orderId ?? '0',
        paymentMethod: widget.paymentMethod,
      );

      if (processedLogo != null) {
        print(
          'CheckoutSuccessPage: Logo processed successfully with URL: ${processedLogo.publicUrl}',
        );
        setState(() {
          _processingLogo = false;
          _finalizedLogo = processedLogo;
          _logoMessage = "Your custom logo has been saved!";
        });
      } else {
        // If processing failed but we have a temp URL, try to finalize directly
        print(
          'CheckoutSuccessPage: Logo processing returned null, attempting direct finalization',
        );

        if (latestLogo.publicUrl.isNotEmpty && widget.orderId != null) {
          // Try to finalize the logo directly in the database
          final finalizedLogo = await customLogoView.finalizeLogoAfterPayment(
            logoId: latestLogo.id,
            orderId: widget.orderId!,
            newFileName: latestLogo.fileName,
            newPublicUrl: latestLogo.publicUrl,
          );

          if (finalizedLogo != null) {
            print('CheckoutSuccessPage: Direct finalization successful');
            setState(() {
              _processingLogo = false;
              _finalizedLogo = finalizedLogo;
              _logoMessage = "Your custom logo has been saved!";
            });
            return;
          }
        }

        setState(() {
          _processingLogo = false;
          _logoMessage =
              "There was an issue processing your logo. Please contact support.";
        });
      }
    } catch (e, stackTrace) {
      print('CheckoutSuccessPage: Error processing logo: $e');
      print('CheckoutSuccessPage: Stack trace: $stackTrace');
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

                // Payment verification status
                if (_verifyingPayment || _paymentMessage != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.grey[900],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _verificationResult?.success == true
                                    ? Icons.check_circle
                                    : _verifyingPayment
                                    ? Icons.payment
                                    : Icons.error_outline,
                                color:
                                    _verificationResult?.success == true
                                        ? Colors.green
                                        : _verifyingPayment
                                        ? Colors.white70
                                        : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Payment Status:',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              if (_verifyingPayment)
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

                          // Progress indicator for attempts
                          if (_verifyingPayment || _currentAttempt > 0) ...[
                            Row(
                              children: [
                                Text(
                                  'Attempt $_currentAttempt of $_maxAttempts',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: _currentAttempt / _maxAttempts,
                                    backgroundColor: Colors.grey[700],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      _verificationResult?.success == true
                                          ? Colors.green
                                          : Colors.blue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                          ],

                          if (_paymentMessage != null)
                            Text(
                              _paymentMessage!,
                              style: TextStyle(
                                color:
                                    _verificationResult?.success == true
                                        ? Colors.green
                                        : _verificationResult?.success == false
                                        ? Colors.red
                                        : Colors.white,
                              ),
                            ),

                          // Retry button for failed verifications
                          if (_showRetryButton && !_verifyingPayment) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: _retryPaymentVerification,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry Verification'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],

                          // Additional error details if available
                          if (_verificationResult?.success == false &&
                              _verificationResult?.chapaResponse != null) ...[
                            const SizedBox(height: 8),
                            ExpansionTile(
                              title: Text(
                                'Error Details',
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 12,
                                ),
                              ),
                              iconColor: Colors.grey[400],
                              collapsedIconColor: Colors.grey[400],
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    'Transaction Reference: ${widget.txRef}\n'
                                    'Order ID: ${widget.orderId}\n'
                                    'Payment Method: ${widget.paymentMethod}\n'
                                    'Attempts Made: ${_verificationResult?.attemptCount ?? 0}',
                                    style: TextStyle(
                                      color: Colors.grey[300],
                                      fontSize: 11,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],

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
                              Icon(
                                _finalizedLogo != null
                                    ? Icons.check_circle
                                    : _processingLogo
                                    ? Icons.image
                                    : Icons.image_outlined,
                                color:
                                    _finalizedLogo != null
                                        ? Colors.green
                                        : Colors.white70,
                              ),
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
                                        : _logoMessage!.contains('Error') ||
                                            _logoMessage!.contains('issue')
                                        ? Colors.red
                                        : Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 32),

                // Action buttons
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: CustomButton(
                        text: 'Continue Shopping',
                        onTap: () {
                          NavigationHelper.goToHome(context);
                        },
                      ),
                    ),

                    // Show additional help button if payment verification failed
                    if (_verificationResult?.success == false &&
                        !_verifyingPayment) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            // You could navigate to a support page or show contact info
                            showDialog(
                              context: context,
                              builder:
                                  (context) => AlertDialog(
                                    backgroundColor: Colors.grey[900],
                                    title: const Text(
                                      'Need Help?',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    content: Text(
                                      'If you continue to experience payment verification issues, please contact our support team with your transaction reference: ${widget.txRef}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed:
                                            () => Navigator.of(context).pop(),
                                        child: const Text('Close'),
                                      ),
                                    ],
                                  ),
                            );
                          },
                          icon: const Icon(Icons.help_outline),
                          label: const Text('Contact Support'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: BorderSide(color: Colors.grey[600]!),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
