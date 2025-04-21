import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

class PurchaseNotificationService {
  /// Sends a detailed purchase notification email to the admin/owner
  static Future<bool> sendPurchaseNotification({
    required Map<String, dynamic> customerInfo,
    required Map<String, dynamic> orderDetails,
    required Map<String, dynamic> paymentInfo,
    Map<String, dynamic>? uploadedLogo,
    String? adminEmail,
  }) async {
    try {
      AppLogger.d(
        'PurchaseNotificationService: Preparing to send purchase notification',
      );

      // First check if server is reachable
      final isServerReachable = await _checkServerHealth();
      if (!isServerReachable) {
        AppLogger.d('PurchaseNotificationService: Server is not reachable');
        return false;
      }

      // Build the request payload
      final payload = {
        'customerInfo': customerInfo,
        'orderDetails': orderDetails,
        'paymentInfo': paymentInfo,
        'adminEmail': adminEmail ?? EmailConfig.notificationEmail,
      };

      // Add logo information if available
      if (uploadedLogo != null) {
        payload['uploadedLogo'] = uploadedLogo;
      }

      final url = '${NodemailerConfig.apiUrl}/send-purchase-notification';
      AppLogger.d('PurchaseNotificationService: Sending to URL: $url');

      // Send the request
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          )
          .timeout(
            const Duration(seconds: 20),
          ); // Allow more time for this complex operation

      // Check the response
      if (response.statusCode == 200) {
        AppLogger.d(
          'PurchaseNotificationService: Purchase notification sent successfully',
        );
        return true;
      } else {
        AppLogger.e(
          'PurchaseNotificationService: Failed to send purchase notification. Status: ${response.statusCode}, Response: ${response.body}',
          criticalError: true,
        );
        return false;
      }
    } catch (e) {
      AppLogger.e(
        'PurchaseNotificationService: Error sending purchase notification - $e',
        criticalError: true,
      );
      return false;
    }
  }

  /// Check if the server is reachable
  static Future<bool> _checkServerHealth() async {
    try {
      final healthUrl = '${NodemailerConfig.apiUrl}/health';
      AppLogger.d(
        'PurchaseNotificationService: Checking server health at $healthUrl',
      );

      final response = await http
          .get(Uri.parse(healthUrl))
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      AppLogger.e(
        'PurchaseNotificationService: Server health check failed - $e',
        criticalError: true,
      );
      return false;
    }
  }
}
