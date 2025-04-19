import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/services/order_completion_service.dart';
import 'package:custom_ware_clothes/services/purchase_notification_service.dart';

/// A widget for testing order notification functionality
class OrderNotificationTester extends StatefulWidget {
  const OrderNotificationTester({Key? key}) : super(key: key);

  @override
  State<OrderNotificationTester> createState() =>
      _OrderNotificationTesterState();
}

class _OrderNotificationTesterState extends State<OrderNotificationTester> {
  bool _isSending = false;
  String? _result;
  final OrderCompletionService _orderCompletionService =
      OrderCompletionService();
  final TextEditingController _orderIdController = TextEditingController();

  Future<void> _sendSampleNotification() async {
    setState(() {
      _isSending = true;
      _result = 'Sending sample notification...';
    });

    try {
      final success =
          await PurchaseNotificationService.sendSamplePurchaseNotification();

      setState(() {
        _isSending = false;
        _result =
            success
                ? 'Successfully sent sample notification!'
                : 'Failed to send sample notification';
      });
    } catch (e) {
      setState(() {
        _isSending = false;
        _result = 'Error: $e';
      });
    }
  }

  Future<void> _resendOrderNotification() async {
    final orderId = _orderIdController.text.trim();
    if (orderId.isEmpty) {
      setState(() {
        _result = 'Please enter an order ID';
      });
      return;
    }

    setState(() {
      _isSending = true;
      _result = 'Resending notification for order $orderId...';
    });

    try {
      final success = await _orderCompletionService.resendOrderNotification(
        orderId,
      );

      setState(() {
        _isSending = false;
        _result =
            success
                ? 'Successfully resent notification for order $orderId!'
                : 'Failed to resend notification for order $orderId';
      });
    } catch (e) {
      setState(() {
        _isSending = false;
        _result = 'Error: $e';
      });
    }
  }

  @override
  void dispose() {
    _orderIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Notification Testing Tools',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Sample notification button
          ElevatedButton(
            onPressed: _isSending ? null : _sendSampleNotification,
            child: const Text('Send Sample Order Notification'),
          ),

          const SizedBox(height: 24),
          const Text(
            'Resend Notification for Existing Order',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // Order ID input
          TextField(
            controller: _orderIdController,
            decoration: const InputDecoration(
              labelText: 'Order ID',
              hintText: 'Enter the order ID',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),

          // Resend button
          ElevatedButton(
            onPressed: _isSending ? null : _resendOrderNotification,
            child: const Text('Resend Order Notification'),
          ),

          // Status display
          if (_result != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    _result!.contains('Success')
                        ? Colors.green.shade50
                        : Colors.amber.shade50,
                border: Border.all(
                  color:
                      _result!.contains('Success')
                          ? Colors.green
                          : Colors.amber,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(_result!),
            ),
          ],

          // Loading indicator
          if (_isSending) ...[
            const SizedBox(height: 16),
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }
}
