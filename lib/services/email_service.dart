import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/model/contact_message.dart';
import 'package:custom_ware_clothes/services/emailjs_service.dart';

class EmailService {
  /// Sends an email directly via Nodemailer server without Supabase
  static Future<Map<String, dynamic>> sendEmail({
    required String name,
    required String email,
    required String subject,
    required String message,
    String? toEmail,
  }) async {
    try {
      print('EmailService: Attempting to send email as fallback');

      // First check if server is reachable
      final isOnline = await isServerOnline();
      if (!isOnline) {
        print('EmailService: Server is not reachable');

        // Try EmailJS as a fallback
        return await _sendWithEmailJSFallback(
          name: name,
          email: email,
          subject: subject,
          message: message,
          toEmail: toEmail,
        );
      }

      final payload = {
        'name': name,
        'email': email,
        'subject': subject,
        'message': message,
        'toEmail': toEmail ?? EmailConfig.notificationEmail,
        'fromName': 'Custom Ware Clothes',
        // Pass the EmailConfig credentials to the server
        'smtpConfig': {
          'host': EmailConfig.smtpHostname,
          'port': EmailConfig.smtpPort,
          'secure': EmailConfig.smtpPort == 465, // 465 = SSL, 587 = TLS
          'auth': {
            'user': EmailConfig.smtpUsername,
            'pass': EmailConfig.smtpPassword,
          },
        },
      };

      final response = await http
          .post(
            Uri.parse(NodemailerConfig.sendEmailUrl),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(payload),
          )
          .timeout(const Duration(seconds: 10));

      // Parse the response body
      Map<String, dynamic> responseBody = {};
      try {
        responseBody = json.decode(response.body);
      } catch (e) {
        print('EmailService: Error parsing response body: $e');
      }

      // Check for rate limiting responses
      if (response.statusCode == 429) {
        print('EmailService: Rate limited: ${responseBody['message']}');
        return {
          'success': false,
          'message':
              responseBody['message'] ??
              'Rate limit exceeded. Please try again later.',
          'rateLimited': true,
        };
      }

      final success = response.statusCode == 200;
      print(
        'EmailService: Send attempt result - ${success ? "success" : "failed"}',
      );

      if (!success) {
        // Try EmailJS as a fallback if the primary method fails
        return await _sendWithEmailJSFallback(
          name: name,
          email: email,
          subject: subject,
          message: message,
          toEmail: toEmail,
        );
      }

      return {
        'success': success,
        'message':
            success
                ? 'Email sent successfully'
                : (responseBody['message'] ?? 'Failed to send email'),
        'rateLimited': false,
        'messageId': responseBody['messageId'],
      };
    } on SocketException catch (e) {
      print('EmailService: Network error - ${e.message}');
      // Try EmailJS fallback on network error
      return await _sendWithEmailJSFallback(
        name: name,
        email: email,
        subject: subject,
        message: message,
        toEmail: toEmail,
      );
    } on http.ClientException catch (e) {
      print('EmailService: HTTP client error - ${e.message}');
      // Try EmailJS fallback on HTTP client error
      return await _sendWithEmailJSFallback(
        name: name,
        email: email,
        subject: subject,
        message: message,
        toEmail: toEmail,
      );
    } on TimeoutException catch (_) {
      print('EmailService: Request timed out');
      // Try EmailJS fallback on timeout
      return await _sendWithEmailJSFallback(
        name: name,
        email: email,
        subject: subject,
        message: message,
        toEmail: toEmail,
      );
    } catch (e) {
      print('EmailService: Error sending email - $e');
      // Try EmailJS fallback as last resort
      try {
        return await _sendWithEmailJSFallback(
          name: name,
          email: email,
          subject: subject,
          message: message,
          toEmail: toEmail,
        );
      } catch (fallbackError) {
        print('EmailService: EmailJS fallback also failed - $fallbackError');
        return {'success': false, 'message': 'Error: $e', 'rateLimited': false};
      }
    }
  }

  /// Send with EmailJS as a fallback method
  static Future<Map<String, dynamic>> _sendWithEmailJSFallback({
    required String name,
    required String email,
    required String subject,
    required String message,
    String? toEmail,
  }) async {
    try {
      print('EmailService: Attempting to send with EmailJS fallback');

      // Create a contact message object
      final contactMessage = ContactMessage(
        name: name,
        email: email,
        subject: subject,
        message: message,
      );

      // Use EmailJSService to send the message
      final result = await EmailJSService.sendEmail(
        message: contactMessage,
        toEmail: toEmail,
      );

      return result;
    } catch (e) {
      print('EmailService: Error in EmailJS fallback - $e');
      return {
        'success': false,
        'message': 'All email methods failed: $e',
        'rateLimited': false,
      };
    }
  }

  /// Checks if the Nodemailer server is online
  static Future<bool> isServerOnline() async {
    try {
      // Check if we're using EmailJS API or a custom Node.js server
      final isEmailJSApi = NodemailerConfig.apiUrl.contains('emailjs.com');

      if (isEmailJSApi) {
        print('EmailService: Checking EmailJS API connectivity');

        // For EmailJS, first try their API endpoint
        try {
          final response = await http
              .get(Uri.parse('https://api.emailjs.com/ping'))
              .timeout(const Duration(seconds: 5));

          // Any response means the service is reachable, even if it's a 404
          final isReachable =
              response.statusCode >= 200 && response.statusCode < 600;
          print(
            'EmailService: EmailJS API ${isReachable ? "is" : "is not"} reachable (status: ${response.statusCode})',
          );
          return isReachable;
        } catch (apiError) {
          // Try their main website as a backup
          print('EmailService: API check failed, trying main website');
          try {
            final fallbackResponse = await http
                .get(Uri.parse('https://www.emailjs.com'))
                .timeout(const Duration(seconds: 5));

            final isReachable = fallbackResponse.statusCode >= 200;
            print(
              'EmailService: EmailJS website ${isReachable ? "is" : "is not"} reachable',
            );
            return isReachable;
          } catch (fallbackError) {
            print('EmailService: All connectivity checks failed');
            return false;
          }
        }
      } else {
        // For custom Node.js server, use the health endpoint
        final healthUrl = '${NodemailerConfig.apiUrl}/health';
        print('EmailService: Testing connection to $healthUrl');

        final response = await http
            .get(Uri.parse(healthUrl))
            .timeout(const Duration(seconds: 5));

        return response.statusCode == 200;
      }
    } catch (e) {
      print('EmailService: Server connectivity check error - $e');
      return false;
    }
  }
}
