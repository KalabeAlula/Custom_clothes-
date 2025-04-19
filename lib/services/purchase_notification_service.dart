import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:custom_ware_clothes/config.dart';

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
      print(
        'PurchaseNotificationService: Preparing to send purchase notification',
      );

      // First check if server is reachable
      final isServerReachable = await _checkServerHealth();
      if (!isServerReachable) {
        print('PurchaseNotificationService: Server is not reachable');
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
      print('PurchaseNotificationService: Sending to URL: $url');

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
        print(
          'PurchaseNotificationService: Purchase notification sent successfully',
        );
        return true;
      } else {
        print(
          'PurchaseNotificationService: Failed to send purchase notification. Status: ${response.statusCode}, Response: ${response.body}',
        );
        return false;
      }
    } catch (e) {
      print(
        'PurchaseNotificationService: Error sending purchase notification - $e',
      );
      return false;
    }
  }

  /// Check if the server is reachable
  static Future<bool> _checkServerHealth() async {
    try {
      final healthUrl = '${NodemailerConfig.apiUrl}/health';
      print(
        'PurchaseNotificationService: Checking server health at $healthUrl',
      );

      final response = await http
          .get(Uri.parse(healthUrl))
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('PurchaseNotificationService: Server health check failed - $e');
      return false;
    }
  }

  /// Creates a sample purchase notification (for testing purposes)
  static Future<bool> sendSamplePurchaseNotification() async {
    // Sample customer info
    final customerInfo = {
      'fullName': 'John Doe',
      'email': 'john.doe@example.com',
      'phone': '+1234567890',
      'address': '123 Main Street',
      'city': 'Anytown',
      'state': 'State',
      'postalCode': '12345',
      'country': 'Country',
      'notes': 'Please deliver in the morning.',
    };

    // Sample order details
    final orderDetails = {
      'orderId': 'ORD-${DateTime.now().millisecondsSinceEpoch}',
      'orderDate': DateTime.now().toIso8601String(),
      'currency': 'ETB',
      'subtotal': 1200.00,
      'shippingCost': 50.00,
      'tax': 0.00,
      'totalAmount': 1250.00,
      'shippingMethod': 'Standard Delivery',
      'items': [
        {
          'name': 'Custom T-Shirt',
          'quantity': 2,
          'size': 'L',
          'color': 'Blue',
          'unitPrice': 300.00,
          'totalPrice': 600.00,
        },
        {
          'name': 'Custom Cap',
          'quantity': 1,
          'size': 'One Size',
          'color': 'Black',
          'unitPrice': 200.00,
          'totalPrice': 200.00,
        },
        {
          'name': 'Custom Hoodie',
          'quantity': 1,
          'size': 'XL',
          'color': 'Gray',
          'unitPrice': 400.00,
          'totalPrice': 400.00,
        },
      ],
    };

    // Sample payment info
    final paymentInfo = {
      'method': 'Chapa',
      'transactionId': 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      'status': 'Completed',
      'date': DateTime.now().toIso8601String(),
    };

    // Sample logo info
    final uploadedLogo = {
      'fileName': 'company_logo.png',
      'fileType': 'image/png',
      'url': 'https://via.placeholder.com/300x200?text=Sample+Logo',
    };

    // Send the sample notification
    return await sendPurchaseNotification(
      customerInfo: customerInfo,
      orderDetails: orderDetails,
      paymentInfo: paymentInfo,
      uploadedLogo: uploadedLogo,
    );
  }
}
