import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/services/purchase_notification_service.dart';

class TestPurchaseNotificationCommand {
  /// Executes a test purchase notification
  static Future<void> execute(BuildContext context) async {
    try {
      // Show a loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Sending Test Notification'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Sending test purchase notification...'),
              ],
            ),
          );
        },
      );

      // Send the test notification
      final result =
          await PurchaseNotificationService.sendSamplePurchaseNotification();

      // Close the loading dialog
      Navigator.of(context, rootNavigator: true).pop();

      // Show the result
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(result ? 'Success' : 'Failed'),
            content: Text(
              result
                  ? 'Test purchase notification was sent successfully. Check your email inbox.'
                  : 'Failed to send test purchase notification. Please check the logs for details.',
            ),
            actions: [
              TextButton(
                child: Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    } catch (e) {
      // Close the loading dialog if open
      Navigator.of(context, rootNavigator: true).pop();

      // Show error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('An error occurred: $e'),
            actions: [
              TextButton(
                child: Text('OK'),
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
