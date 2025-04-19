import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/services/order_notification_service.dart';

class TestOrderNotificationCommand {
  /// Executes a test order notification with sample data
  static Future<void> execute(BuildContext context) async {
    try {
      // Show a loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const AlertDialog(
            title: Text('Sending Test Order Notification'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Sending test order notification email...\nThis may take a few moments.',
                ),
              ],
            ),
          );
        },
      );

      // Send the test notification
      final result = await OrderNotificationService.sendTestOrderNotification();

      // Close the loading dialog
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // Show the result
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(result ? 'Success' : 'Failed'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result
                          ? 'Test order notification was sent successfully. Check your email inbox.'
                          : 'Failed to send test order notification. Check the console logs for details.',
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Note: This test sends a sample notification with mock data including:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('• Customer details'),
                    const Text('• 2 ordered products with sizes and colors'),
                    const Text('• Payment information'),
                    const Text('• A sample uploaded logo'),
                    const SizedBox(height: 16),
                    const Text(
                      'The real notification system will use actual order data from your database.',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      // Close the loading dialog if open
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // Show error dialog
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Error'),
              content: Text('An error occurred: $e'),
              actions: [
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }
    }
  }
}
