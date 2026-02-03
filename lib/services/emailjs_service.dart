import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:custom_ware_clothes/model/contact_message.dart';
import 'package:custom_ware_clothes/config.dart';

class EmailJSService {
  // Your EmailJS service ID, template ID, and user ID
  // Get these from your EmailJS dashboard after creating an account
  // IMPORTANT: You MUST replace these values with your actual EmailJS credentials
  // Visit https://dashboard.emailjs.com/admin/account to get your Public Key (USER_ID)
  // Visit https://dashboard.emailjs.com/admin/services to get your SERVICE_ID
  // Visit https://dashboard.emailjs.com/admin/templates to get your TEMPLATE_ID
  static const String serviceId = 'service_6waqril';
  static const String templateId = 'template_zm801zn';
  static const String userId = 'wVSsLQSWA9FbscQDN';

  // Template variable names - MUST match your EmailJS template
  // If your template uses {{ .Name }}, set _useGoTemplateSyntax = true
  // If your template uses {{ Name }}, set _useGoTemplateSyntax = false
  static const bool _useGoTemplateSyntax = true;

  // Flag to show setup instructions only once per app session
  static bool _hasShownSetupInstructions = false;

  /// Send email using EmailJS
  static Future<Map<String, dynamic>> sendEmail({
    required ContactMessage message,
    String? toEmail,
  }) async {
    // Check if credentials are still the default ones
    if (serviceId.isEmpty || templateId.isEmpty || userId.isEmpty) {
      if (!_hasShownSetupInstructions) {
        _hasShownSetupInstructions = true;
        print('\n-------------------------------------------------');
        print('EMAILJS SETUP REQUIRED:');
        print('-------------------------------------------------');
        print('You need to set up your EmailJS credentials:');
        print('1. Create an account at https://www.emailjs.com/');
        print('2. Create an email service and template');
        print('3. Get your credentials from the EmailJS dashboard');
        print(
          '4. Update the following constants in lib/services/emailjs_service.dart:',
        );
        print('   - serviceId (from Services page)');
        print('   - templateId (from Email Templates page)');
        print('   - userId (Your Public Key from Account page)');
        print('5. See README_EMAILJS_SETUP.md for detailed instructions');
        print('-------------------------------------------------\n');
      }

      return {
        'success': false,
        'message':
            'EmailJS credentials not configured. See console for setup instructions.',
        'rateLimited': false,
      };
    }

    try {
      print('EmailJSService: Preparing to send email for ${message.id}');
      print(
        'EmailJSService: Message data - name: "${message.name}", email: "${message.email}", subject: "${message.subject}", message: "${message.message}"',
      );

      // Check if the service is accessible - EmailJS doesn't have a health endpoint
      // We'll do a simple connectivity check instead
      final isServiceUp = await _checkServiceConnectivity();
      if (!isServiceUp) {
        print('EmailJSService: Service is not reachable');
        return {
          'success': false,
          'message': 'Email service is not reachable',
          'rateLimited': false,
        };
      }

      // Build template params based on template syntax type
      // Go template syntax uses {{ .Name }} (with dot)
      // Standard EmailJS uses {{ Name }} (without dot)
      final templateParams =
          _useGoTemplateSyntax
              ? {
                'Name': message.name,
                'Email': message.email,
                'Subject': message.subject,
                'Message': message.message,
              }
              : {
                'from_name': message.name,
                'from_email': message.email,
                'subject': message.subject,
                'message': message.message,
                'to_name': 'Admin',
                'to_email': toEmail ?? EmailConfig.notificationEmail,
              };

      final payload = {
        'service_id': serviceId,
        'template_id': templateId,
        'user_id': userId,
        'template_params': templateParams,
      };

      print(
        'EmailJSService: Using ${_useGoTemplateSyntax ? "Go template" : "standard EmailJS"} syntax',
      );
      print('EmailJSService: Full payload: ${json.encode(payload)}');

      print('EmailJSService: Sending to EmailJS API');

      // Use the correct endpoint URL for EmailJS API
      final response = await http
          .post(
            Uri.parse('https://api.emailjs.com/api/v1.0/email/send'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print('EmailJSService: Email sent successfully');
        return {
          'success': true,
          'message': 'Email sent successfully',
          'rateLimited': false,
        };
      } else {
        final errorResponse = response.body;
        print(
          'EmailJSService: Failed to send email. Status: ${response.statusCode}, Body: $errorResponse',
        );

        // Check for common error cases
        if (errorResponse.contains('Public Key is invalid')) {
          print('\n-------------------------------------------------');
          print('EMAILJS CREDENTIAL ERROR:');
          print('-------------------------------------------------');
          print('Your EmailJS public key (userId) is invalid.');
          print('Please visit https://dashboard.emailjs.com/admin/account');
          print('Copy your Public Key and update the userId value in:');
          print('lib/services/emailjs_service.dart');
          print('-------------------------------------------------\n');
        } else if (errorResponse.contains('service_id') &&
            errorResponse.contains('invalid')) {
          print('\n-------------------------------------------------');
          print('EMAILJS SERVICE ID ERROR:');
          print('-------------------------------------------------');
          print('Your EmailJS service_id is invalid.');
          print('Please visit https://dashboard.emailjs.com/admin/services');
          print(
            'Create a service if needed and update the serviceId value in:',
          );
          print('lib/services/emailjs_service.dart');
          print('-------------------------------------------------\n');
        } else if (errorResponse.contains('template_id') &&
            errorResponse.contains('invalid')) {
          print('\n-------------------------------------------------');
          print('EMAILJS TEMPLATE ID ERROR:');
          print('-------------------------------------------------');
          print('Your EmailJS template_id is invalid.');
          print('Please visit https://dashboard.emailjs.com/admin/templates');
          print(
            'Create a template if needed and update the templateId value in:',
          );
          print('lib/services/emailjs_service.dart');
          print('-------------------------------------------------\n');
        }

        return {
          'success': false,
          'message': 'Failed to send email: $errorResponse',
          'rateLimited': response.statusCode == 429,
        };
      }
    } catch (e) {
      print('EmailJSService: Exception while sending email: $e');
      return {'success': false, 'message': 'Error: $e', 'rateLimited': false};
    }
  }

  /// Check if internet connectivity is available
  /// EmailJS does not have a health endpoint, so we just check if we can reach their domain
  static Future<bool> _checkServiceConnectivity() async {
    try {
      print('EmailJSService: Checking EmailJS API connectivity');

      // Try to fetch a non-existent endpoint that will return 404, but still shows the service is up
      final response = await http
          .get(Uri.parse('https://api.emailjs.com/ping'))
          .timeout(const Duration(seconds: 5));

      // Any response means the service is reachable, even if it's a 404
      final isReachable =
          response.statusCode >= 200 && response.statusCode < 600;
      print(
        'EmailJSService: EmailJS API ${isReachable ? "is" : "is not"} reachable (status: ${response.statusCode})',
      );
      return isReachable;
    } catch (e) {
      // Try an alternative domain if the first fails
      try {
        print(
          'EmailJSService: First connectivity check failed, trying alternative domain',
        );
        final response = await http
            .get(Uri.parse('https://www.emailjs.com'))
            .timeout(const Duration(seconds: 5));

        final isReachable = response.statusCode >= 200;
        print(
          'EmailJSService: Alternative domain ${isReachable ? "is" : "is not"} reachable',
        );
        return isReachable;
      } catch (fallbackError) {
        print('EmailJSService: All connectivity checks failed: $fallbackError');
        return false;
      }
    }
  }

  /// Send order notification email
  static Future<bool> sendOrderNotification({
    required Map<String, dynamic> orderDetails,
    required Map<String, dynamic> customerInfo,
    required Map<String, dynamic> paymentInfo,
    Map<String, dynamic>? uploadedLogo,
  }) async {
    try {
      print('EmailJSService: Sending order notification');

      // Create a formatted message with order details
      final formattedMessage = _formatOrderDetailsMessage(
        orderDetails,
        customerInfo,
        paymentInfo,
        uploadedLogo,
      );

      // Create a contact message object
      final message = ContactMessage(
        name: 'Order System',
        email: EmailConfig.smtpUsername,
        subject: 'New Order: #${orderDetails['orderId']}',
        message: formattedMessage,
      );

      // Send using the regular email sending method
      final result = await sendEmail(
        message: message,
        toEmail: EmailConfig.notificationEmail,
      );

      return result['success'] == true;
    } catch (e) {
      print('EmailJSService: Error sending order notification: $e');
      return false;
    }
  }

  /// Helper method to format order details into a nice email message
  static String _formatOrderDetailsMessage(
    Map<String, dynamic> orderDetails,
    Map<String, dynamic> customerInfo,
    Map<String, dynamic> paymentInfo,
    Map<String, dynamic>? uploadedLogo,
  ) {
    final buffer = StringBuffer();

    // Add order header
    buffer.writeln('ORDER DETAILS');
    buffer.writeln('=============');
    buffer.writeln('Order ID: ${orderDetails['orderId']}');
    buffer.writeln('Date: ${orderDetails['orderDate']}');
    buffer.writeln(
      'Total: ${orderDetails['totalAmount']} ${orderDetails['currency']}',
    );
    buffer.writeln();

    // Add customer info
    buffer.writeln('CUSTOMER INFORMATION');
    buffer.writeln('====================');
    buffer.writeln('Name: ${customerInfo['fullName']}');
    buffer.writeln('Email: ${customerInfo['email']}');
    buffer.writeln('Phone: ${customerInfo['phone']}');
    buffer.writeln('Address: ${customerInfo['address']}');
    buffer.writeln();

    // Add order items
    buffer.writeln('ITEMS');
    buffer.writeln('=====');
    final items = orderDetails['items'] as List;
    for (final item in items) {
      buffer.writeln('${item['quantity']}x ${item['name']} (${item['size']})');
      buffer.writeln(
        '  Price: ${item['unitPrice']} ${orderDetails['currency']}',
      );
      buffer.writeln(
        '  Total: ${item['totalPrice']} ${orderDetails['currency']}',
      );
      buffer.writeln();
    }

    // Add payment info
    buffer.writeln('PAYMENT INFORMATION');
    buffer.writeln('===================');
    buffer.writeln('Method: ${paymentInfo['method']}');
    buffer.writeln('Transaction ID: ${paymentInfo['transactionId']}');
    buffer.writeln('Status: ${paymentInfo['status']}');
    buffer.writeln();

    // Add logo info if available
    if (uploadedLogo != null) {
      buffer.writeln('CUSTOM LOGO');
      buffer.writeln('===========');
      buffer.writeln('File Name: ${uploadedLogo['fileName']}');
      buffer.writeln('URL: ${uploadedLogo['url']}');
      buffer.writeln();
    }

    return buffer.toString();
  }
}
