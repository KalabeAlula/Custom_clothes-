import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:custom_ware_clothes/model/contact_message.dart';
import 'package:custom_ware_clothes/config.dart';

class NodemailerService {
  // Send email using the Nodemailer API server
  static Future<Map<String, dynamic>> sendEmail({
    required ContactMessage message,
    String? toEmail,
  }) async {
    try {
      print('NodemailerService: Preparing to send email for ${message.id}');

      // First check if the server is reachable
      final isServerUp = await _checkServerHealth();
      if (!isServerUp) {
        print('NodemailerService: Server is not reachable');
        return {
          'success': false,
          'message': 'Email server is not reachable',
          'rateLimited': false,
        };
      }

      final payload = {
        'name': message.name,
        'email': message.email,
        'subject': message.subject,
        'message': message.message,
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

      print(
        'NodemailerService: Sending to URL: ${NodemailerConfig.sendEmailUrl}',
      );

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
        print('NodemailerService: Error parsing response body: $e');
      }

      // Check for rate limiting responses (HTTP 429 Too Many Requests)
      if (response.statusCode == 429) {
        print('NodemailerService: Rate limited: ${responseBody['message']}');
        return {
          'success': false,
          'message':
              responseBody['message'] ??
              'Rate limit exceeded. Please try again later.',
          'rateLimited': true,
        };
      }

      // Check for validation errors (HTTP 400 Bad Request)
      if (response.statusCode == 400) {
        print(
          'NodemailerService: Validation error: ${responseBody['message']}',
        );
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Invalid input data.',
          'rateLimited': false,
        };
      }

      if (response.statusCode == 200) {
        print(
          'NodemailerService: Email sent successfully, response: ${response.body}',
        );
        return {
          'success': true,
          'message': 'Email sent successfully',
          'rateLimited': false,
          'messageId': responseBody['messageId'],
        };
      } else {
        print(
          'NodemailerService: Failed to send email. Status: ${response.statusCode}, Body: ${response.body}',
        );
        return {
          'success': false,
          'message': responseBody['message'] ?? 'Failed to send email',
          'rateLimited': false,
        };
      }
    } catch (e) {
      print('NodemailerService: Exception while sending email: $e');
      return {'success': false, 'message': 'Error: $e', 'rateLimited': false};
    }
  }

  // Check if the nodemailer server is healthy
  static Future<bool> _checkServerHealth() async {
    try {
      print(
        'NodemailerService: Checking server health at ${NodemailerConfig.apiUrl}/health',
      );

      final response = await http
          .get(Uri.parse('${NodemailerConfig.apiUrl}/health'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        print('NodemailerService: Server is healthy');
        return true;
      } else {
        print(
          'NodemailerService: Server health check failed with status ${response.statusCode}',
        );
        return false;
      }
    } catch (e) {
      print('NodemailerService: Health check error: $e');

      // Provide helpful debugging tips
      if (NodemailerConfig.apiUrl.contains('localhost') ||
          NodemailerConfig.apiUrl.contains('127.0.0.1')) {
        print(
          'NodemailerService: If testing on a device, localhost/127.0.0.1 won\'t work. Use your actual machine IP address.',
        );
      } else if (NodemailerConfig.apiUrl.contains('10.0.2.2')) {
        print(
          'NodemailerService: If you\'re on an emulator, make sure your Node.js server is running on your host machine.',
        );
      }

      return false;
    }
  }
}
