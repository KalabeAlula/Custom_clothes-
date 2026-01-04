import 'dart:convert';
import 'package:flutter/material.dart'; // Add import for Color
import 'package:http/http.dart' as http;
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/user.dart' as app_models;
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart'; // For colorToHex function
import 'package:custom_ware_clothes/services/emailjs_service.dart'; // Add EmailJS service
import 'package:custom_ware_clothes/utils/logger.dart'; // Import the logger

class OrderNotificationService {
  /// Sends an order confirmation email notification to the store admin/owner
  static Future<bool> sendOrderNotification({
    required Order order,
    required app_models.User user,
    required Payment payment,
    CustomLogo? customLogo,
    String? adminEmail,
  }) async {
    try {
      AppLogger.d(
        'OrderNotificationService: Preparing to send order notification for order #${order.id}',
      );

      // First check if server is reachable
      final isServerReachable = await _checkServerHealth();
      if (!isServerReachable) {
        AppLogger.d(
          'OrderNotificationService: Server is not reachable, trying EmailJS fallback',
        );
        // Use EmailJS as fallback
        return await _sendWithEmailJSFallback(
          order: order,
          user: user,
          payment: payment,
          customLogo: customLogo,
          adminEmail: adminEmail,
        );
      }

      // Convert internal order models to format expected by the notification API
      final customerInfo = {
        'customerId': user.id,
        'fullName': user.fullName ?? 'Unknown Customer',
        'email': user.email ?? 'No Email Provided',
        'phone': user.phone ?? 'No Phone Provided',
        'address': user.address ?? 'No Address Provided',
        'city': _extractCityFromAddress(user.address),
        'state': _extractStateFromAddress(user.address),
        'postalCode': _extractPostalCodeFromAddress(user.address),
        'country': 'Ethiopia', // Default value, adjust as needed
        'notes': '',
      };

      // Convert OrderItems to the format expected by the notification API
      final orderDetails = {
        'orderId': order.id.toString(),
        'orderDate':
            order.orderDate?.toIso8601String() ??
            DateTime.now().toIso8601String(),
        'currency': 'ETB', // Ethiopian Birr
        'subtotal': _calculateSubtotal(order.items),
        'shippingCost': 0.0, // Add if you have shipping cost data
        'tax': 0.0, // Add if you have tax data
        'totalAmount': order.totalPrice,
        'shippingMethod': 'Standard Delivery',
        'items':
            order.items
                .map(
                  (item) => {
                    'name': item.name,
                    'quantity': item.quantity,
                    'size': item.size,
                    'color': _colorToHexString(
                      item.color,
                    ), // Convert Color to hex string
                    'unitPrice': item.price,
                    'totalPrice': item.price * item.quantity,
                  },
                )
                .toList(),
      };

      final paymentInfo = {
        'method': payment.paymentMethod ?? 'Chapa',
        'transactionId': payment.chapaTxRef,
        'status': payment.status,
        'date': payment.createdAt.toIso8601String(),
      };

      // Add logo information if available
      Map<String, dynamic>? uploadedLogo;
      if (customLogo != null) {
        uploadedLogo = {
          'fileName': customLogo.fileName,
          'fileType': _guessFileTypeFromName(customLogo.fileName),
          'url': customLogo.publicUrl,
        };
      }

      // Build the final request payload
      final payload = {
        'customerInfo': customerInfo,
        'orderDetails': orderDetails,
        'paymentInfo': paymentInfo,
        'adminEmail': adminEmail ?? EmailConfig.notificationEmail,
      };

      // Add logo if available
      if (uploadedLogo != null) {
        payload['uploadedLogo'] = uploadedLogo;
      }

      final url = '${NodemailerConfig.apiUrl}/send-purchase-notification';
      AppLogger.d('OrderNotificationService: Sending to URL: $url');

      // Send the request
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          )
          .timeout(const Duration(seconds: 20));

      // Check the response
      if (response.statusCode == 200) {
        AppLogger.d(
          'OrderNotificationService: Order notification sent successfully',
        );
        return true;
      } else {
        AppLogger.e(
          'OrderNotificationService: Failed to send order notification. Status: ${response.statusCode}, Response: ${response.body}',
          criticalError: true,
        );

        // Try EmailJS as fallback if primary method fails
        AppLogger.d(
          'OrderNotificationService: Trying EmailJS fallback after primary method failed',
        );
        return await _sendWithEmailJSFallback(
          order: order,
          user: user,
          payment: payment,
          customLogo: customLogo,
          adminEmail: adminEmail,
        );
      }
    } catch (e) {
      AppLogger.e(
        'OrderNotificationService: Error sending order notification - $e',
        criticalError: true,
      );

      // Try EmailJS as a fallback if any other error occurs
      try {
        AppLogger.d(
          'OrderNotificationService: Trying EmailJS fallback after error',
        );
        return await _sendWithEmailJSFallback(
          order: order,
          user: user,
          payment: payment,
          customLogo: customLogo,
          adminEmail: adminEmail,
        );
      } catch (fallbackError) {
        AppLogger.e(
          'OrderNotificationService: EmailJS fallback also failed - $fallbackError',
          criticalError: true,
        );
        return false;
      }
    }
  }

  /// Send notification using EmailJS as a fallback method
  static Future<bool> _sendWithEmailJSFallback({
    required Order order,
    required app_models.User user,
    required Payment payment,
    CustomLogo? customLogo,
    String? adminEmail,
  }) async {
    try {
      // Convert data to format expected by EmailJSService
      final customerInfo = {
        'customerId': user.id,
        'fullName': user.fullName ?? 'Unknown Customer',
        'email': user.email ?? 'No Email Provided',
        'phone': user.phone ?? 'No Phone Provided',
        'address': user.address ?? 'No Address Provided',
      };

      final orderDetails = {
        'orderId': order.id.toString(),
        'orderDate':
            order.orderDate?.toIso8601String() ??
            DateTime.now().toIso8601String(),
        'currency': 'ETB',
        'totalAmount': order.totalPrice,
        'items':
            order.items
                .map(
                  (item) => {
                    'name': item.name,
                    'quantity': item.quantity,
                    'size': item.size,
                    'color': _colorToHexString(item.color),
                    'unitPrice': item.price,
                    'totalPrice': item.price * item.quantity,
                  },
                )
                .toList(),
      };

      final paymentInfo = {
        'method': payment.paymentMethod ?? 'Chapa',
        'transactionId': payment.chapaTxRef,
        'status': payment.status,
        'date': payment.createdAt.toIso8601String(),
      };

      Map<String, dynamic>? uploadedLogo;
      if (customLogo != null) {
        uploadedLogo = {
          'fileName': customLogo.fileName,
          'url': customLogo.publicUrl,
        };
      }

      // Use EmailJSService to send the notification
      return await EmailJSService.sendOrderNotification(
        orderDetails: orderDetails,
        customerInfo: customerInfo,
        paymentInfo: paymentInfo,
        uploadedLogo: uploadedLogo,
      );
    } catch (e) {
      AppLogger.e(
        'OrderNotificationService: Error in EmailJS fallback - $e',
        criticalError: true,
      );
      return false;
    }
  }

  /// Checks if the nodemailer server is online
  static Future<bool> _checkServerHealth() async {
    try {
      // Check if we're using EmailJS API or a custom Node.js server
      final isEmailJSApi = NodemailerConfig.apiUrl.contains('emailjs.com');

      if (isEmailJSApi) {
        AppLogger.d(
          'OrderNotificationService: Checking EmailJS API connectivity',
        );

        // For EmailJS, first try their API endpoint
        try {
          final response = await http
              .get(Uri.parse('https://api.emailjs.com/ping'))
              .timeout(const Duration(seconds: 5));

          // Any response means the service is reachable, even if it's a 404
          final isReachable =
              response.statusCode >= 200 && response.statusCode < 600;
          AppLogger.d(
            'OrderNotificationService: EmailJS API ${isReachable ? "is" : "is not"} reachable (status: ${response.statusCode})',
          );
          return isReachable;
        } catch (apiError) {
          // Try their main website as a backup
          AppLogger.d(
            'OrderNotificationService: API check failed, trying main website',
          );
          try {
            final fallbackResponse = await http
                .get(Uri.parse('https://www.emailjs.com'))
                .timeout(const Duration(seconds: 5));

            final isReachable = fallbackResponse.statusCode >= 200;
            AppLogger.d(
              'OrderNotificationService: EmailJS website ${isReachable ? "is" : "is not"} reachable',
            );
            return isReachable;
          } catch (fallbackError) {
            AppLogger.d(
              'OrderNotificationService: All connectivity checks failed',
            );
            return false;
          }
        }
      } else {
        // For custom Node.js server, use the health endpoint
        final healthUrl = '${NodemailerConfig.apiUrl}/health';
        AppLogger.d(
          'OrderNotificationService: Checking server health at $healthUrl',
        );

        final response = await http
            .get(Uri.parse(healthUrl))
            .timeout(const Duration(seconds: 5));

        return response.statusCode == 200;
      }
    } catch (e) {
      AppLogger.e(
        'OrderNotificationService: Server health check failed - $e',
        criticalError: true,
      );
      return false;
    }
  }

  /// Helper method to calculate order subtotal
  static double _calculateSubtotal(List<OrderItem> items) {
    return items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  }

  /// Helper to convert Color to hex string
  static String _colorToHexString(Color color) {
    return '#${color.value.toUnsigned(32).toRadixString(16).padLeft(8, '0').substring(2).toLowerCase()}';
  }

  /// Helper to extract city from address string
  static String _extractCityFromAddress(String? address) {
    if (address == null || address.isEmpty) return 'Unknown';

    // Simple extraction logic - adapt this to your address format
    final parts = address.split(',');
    return parts.length > 1 ? parts[1].trim() : 'Addis Ababa';
  }

  /// Helper to extract state/region from address string
  static String _extractStateFromAddress(String? address) {
    if (address == null || address.isEmpty) return 'Unknown';

    // Simple extraction logic - adapt this to your address format
    final parts = address.split(',');
    return parts.length > 2 ? parts[2].trim() : '';
  }

  /// Helper to extract postal code from address string
  static String _extractPostalCodeFromAddress(String? address) {
    if (address == null || address.isEmpty) return 'Unknown';

    // Try to extract a postal code (adapt this to your address format)
    final postalCodeRegex = RegExp(r'\b\d{5}\b');
    final match = postalCodeRegex.firstMatch(address);
    return match != null
        ? match.group(0)!
        : '1000'; // Default to Addis Ababa postal code
  }

  /// Helper to guess the file type from filename
  static String _guessFileTypeFromName(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'svg':
        return 'image/svg+xml';
      case 'pdf':
        return 'application/pdf';
      default:
        return 'application/octet-stream';
    }
  }

  /// Send an order notification for an order without a logo
  static Future<bool> sendOrderNotificationWithoutLogo({
    required Order order,
    required app_models.User user,
    required Payment payment,
  }) async {
    return await sendOrderNotification(
      order: order,
      user: user,
      payment: payment,
      customLogo: null,
    );
  }
}
