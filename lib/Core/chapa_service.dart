import 'dart:convert';
import 'package:custom_ware_clothes/config.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ChapaService {
  // Use config values
  static const String _secretKey = ChapaConfig.secretKey;
  static const String _baseUrl =
      'https://api.chapa.co/v1/transaction/initialize';
  static const String _verifyUrl =
      'https://api.chapa.co/v1/transaction/verify/';

  // Initialize a payment transaction
  static Future<Map<String, dynamic>> initializePayment({
    required String amount,
    String currency = ChapaConfig.currency,
    required String email,
    required String firstName,
    required String lastName,
    required String txRef,
    String callbackUrl = ChapaConfig.callbackUrl,
    String? title,
    String? description,
  }) async {
    try {
      print('Initializing Chapa payment for $amount $currency');
      print('Transaction reference: $txRef');

      // Create the request body
      final Map<String, dynamic> requestBody = {
        'amount': amount,
        'currency': currency,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'tx_ref': txRef,
        'callback_url': callbackUrl,
      };

      // Add optional fields if they exist
      if (title != null) requestBody['title'] = title;
      if (description != null) requestBody['description'] = description;

      print('Sending request to Chapa: ${json.encode(requestBody)}');

      // Simulate success in development mode if needed
      // Comment out the real API call and use this instead for testing
      if (ChapaConfig.useMockResponse) {
        await Future.delayed(
          const Duration(seconds: 2),
        ); // Simulate network delay
        return {
          'success': true,
          'data': {
            'checkout_url':
                'https://checkout.chapa.co/checkout/payment/mock-payment-id',
          },
          'message': 'Payment initialized successfully (MOCK)',
        };
      }

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Authorization': 'Bearer $_secretKey',
          'Content-Type': 'application/json',
        },
        body: json.encode(requestBody),
      );

      print('Chapa response status: ${response.statusCode}');
      print('Chapa response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return {
            'success': true,
            'data': responseData['data'],
            'message': 'Payment initialized successfully',
          };
        } else {
          return {
            'success': false,
            'message':
                responseData['message'] ?? 'Failed to initialize payment',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'API Error (${response.statusCode}): ${response.body}',
        };
      }
    } catch (e) {
      print('Exception during Chapa payment initialization: $e');
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  // Verify a payment transaction
  static Future<Map<String, dynamic>> verifyPayment(String txRef) async {
    try {
      print('Verifying Chapa payment for txRef: $txRef');

      if (ChapaConfig.useMockResponse) {
        await Future.delayed(
          const Duration(seconds: 2),
        ); // Simulate network delay
        return {
          'success': true,
          'data': {'tx_ref': txRef, 'status': 'success', 'amount': '1000.00'},
          'message': 'Payment verified successfully (MOCK)',
        };
      }

      final response = await http.get(
        Uri.parse('$_verifyUrl$txRef'),
        headers: {
          'Authorization': 'Bearer $_secretKey',
          'Content-Type': 'application/json',
        },
      );

      print('Chapa verify response status: ${response.statusCode}');
      print('Chapa verify response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return {
            'success': true,
            'data': responseData['data'],
            'message': 'Payment verified successfully',
          };
        } else {
          return {
            'success': false,
            'message': responseData['message'] ?? 'Failed to verify payment',
          };
        }
      } else {
        return {
          'success': false,
          'message': 'API Error (${response.statusCode}): ${response.body}',
        };
      }
    } catch (e) {
      print('Exception during Chapa payment verification: $e');
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  // Open payment checkout URL
  static Future<bool> openCheckoutUrl(String url) async {
    final Uri uri = Uri.parse(url);
    print('Launching payment URL: $url');

    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      print('Could not launch URL: $url');
      throw 'Could not launch $url';
    }
  }
}
