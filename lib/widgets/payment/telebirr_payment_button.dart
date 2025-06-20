import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/Core/telebirr_service.dart';
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/widgets/utils/custom_button.dart';

class TelebirrPaymentButton extends StatefulWidget {
  final String amount;
  final String phoneNumber;
  final String txRef;
  final String description;
  final Function(Map<String, dynamic> result) onResult;
  final bool isLoading;

  const TelebirrPaymentButton({
    Key? key,
    required this.amount,
    required this.phoneNumber,
    required this.txRef,
    this.description = 'Payment for Custom Ware Clothes',
    required this.onResult,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<TelebirrPaymentButton> createState() => _TelebirrPaymentButtonState();
}

class _TelebirrPaymentButtonState extends State<TelebirrPaymentButton> {
  bool _isProcessing = false;
  String? _errorMessage;

  Future<void> _initiateTelebirrPayment() async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final result = await TelebirrService.initializePayment(
        amount: widget.amount,
        currency: TelebirrConfig.currency,
        phoneNumber: widget.phoneNumber,
        txRef: widget.txRef,
        description: widget.description,
      );

      if (result['success']) {
        // Open the checkout URL
        final checkoutUrl = result['data']['checkout_url'];

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening Telebirr payment page')),
          );
        }

        await TelebirrService.openCheckoutUrl(checkoutUrl);
      } else {
        setState(() {
          _errorMessage = 'Payment error: ${result['message']}';
        });
      }

      // Return the result to the parent widget
      widget.onResult(result);
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: $e';
      });
      widget.onResult({'success': false, 'message': 'An error occurred: $e'});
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              _errorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        SizedBox(
          width: double.infinity,
          height: 50,
          child:
              _isProcessing || widget.isLoading
                  ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                    ),
                  )
                  : CustomButton(
                    text: 'Pay with Telebirr',
                    onTap: _initiateTelebirrPayment,
                  ),
        ),
      ],
    );
  }
}
