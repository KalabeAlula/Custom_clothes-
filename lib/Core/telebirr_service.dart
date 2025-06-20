import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:custom_ware_clothes/config.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class TelebirrService {
  // Use config values
  static const String _appKey = TelebirrConfig.appKey;
  static const String _appId = TelebirrConfig.appId;
  static const String _baseUrl = TelebirrConfig.baseUrl;
  static const String _notifyUrl = TelebirrConfig.notifyUrl;
  static const String _returnUrl = TelebirrConfig.returnUrl;

  // Initialize a payment transaction
  static Future<Map<String, dynamic>> initializePayment({
    required String amount,
    String currency = 'ETB',
    required String phoneNumber,
    required String txRef,
    String? description,
  }) async {
    try {
      print('Initializing Telebirr payment for $amount $currency');
      print('Transaction reference: $txRef');

      // Generate a short ID for this transaction
      final String shortId = DateTime.now().millisecondsSinceEpoch.toString();

      // Generate a timestamp for the request
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();

      // Create the request payload
      final Map<String, dynamic> requestPayload = {
        'appId': _appId,
        'shortId': shortId,
        'subject': 'Custom Ware Clothes Payment',
        'totalAmount': amount,
        'outTradeNo': txRef,
        'currency': currency,
        'notifyUrl': _notifyUrl,
        'returnUrl': '$_returnUrl?tx_ref=$txRef',
        'receiveName': 'Custom Ware Clothes',
        'timeoutExpress': '30',
        'timestamp': timestamp,
        'nonce': _generateNonce(),
      };

      // Generate signature for authentication
      final String signature = _generateSignature(requestPayload);
      requestPayload['sign'] = signature;

      print('Sending request to Telebirr: ${json.encode(requestPayload)}');

      // Simulate success in development mode if needed
      if (TelebirrConfig.useMockResponse) {
        await Future.delayed(const Duration(seconds: 2));
        return {
          'success': true,
          'data': {
            'checkout_url': 'https://telebirr.et/mock-payment/$txRef',
            'tx_ref': txRef,
          },
          'message': 'Payment initialized successfully (MOCK)',
        };
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/toTradeWebPay'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(requestPayload),
      );

      print('Telebirr response status: ${response.statusCode}');
      print('Telebirr response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['code'] == '0' || responseData['code'] == 0) {
          // Telebirr uses code:0 for success
          return {
            'success': true,
            'data': {
              'checkout_url': responseData['data']['toPayUrl'],
              'tx_ref': txRef,
            },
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
      print('Exception during Telebirr payment initialization: $e');
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  // Verify a payment transaction
  static Future<Map<String, dynamic>> verifyPayment(String txRef) async {
    try {
      print('Verifying Telebirr payment for txRef: $txRef');

      if (TelebirrConfig.useMockResponse) {
        await Future.delayed(const Duration(seconds: 2));
        return {
          'success': true,
          'data': {'tx_ref': txRef, 'status': 'success', 'amount': '1000.00'},
          'message': 'Payment verified successfully (MOCK)',
        };
      }

      // Create request payload for verification
      final Map<String, dynamic> requestPayload = {
        'appId': _appId,
        'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
        'nonce': _generateNonce(),
        'outTradeNo': txRef,
      };

      // Generate signature for authentication
      final String signature = _generateSignature(requestPayload);
      requestPayload['sign'] = signature;

      final response = await http.post(
        Uri.parse('$_baseUrl/queryOrder'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(requestPayload),
      );

      print('Telebirr verify response status: ${response.statusCode}');
      print('Telebirr verify response body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['code'] == '0' || responseData['code'] == 0) {
          // Check payment status from the response
          final tradeStatus = responseData['data']['tradeStatus'];
          final success =
              tradeStatus == 'SUCCESS' || tradeStatus == 'TRADE_SUCCESS';

          return {
            'success': success,
            'data': {
              'tx_ref': txRef,
              'status': success ? 'success' : 'failed',
              'amount': responseData['data']['totalAmount'],
              'tradeStatus': tradeStatus,
              'tradeNo': responseData['data']['tradeNo'] ?? '',
            },
            'message':
                success
                    ? 'Payment verified successfully'
                    : 'Payment was not successful',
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
      print('Exception during Telebirr payment verification: $e');
      return {'success': false, 'message': 'An error occurred: $e'};
    }
  }

  // Open payment checkout URL
  static Future<bool> openCheckoutUrl(String url) async {
    final Uri uri = Uri.parse(url);
    print('Launching Telebirr payment URL: $url');

    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      print('Could not launch URL: $url');
      throw 'Could not launch $url';
    }
  }

  // Generate a random nonce for API requests
  static String _generateNonce() {
    final now = DateTime.now().millisecondsSinceEpoch.toString();
    final random = now.substring(now.length - 6);
    return 'nonce_$random';
  }

  // Generate signature for Telebirr API authentication
  static String _generateSignature(Map<String, dynamic> payload) {
    // Create a sorted string of key=value pairs, excluding the signature itself
    final sortedKeys = payload.keys.toList()..sort();
    final signatureBase = sortedKeys
        .map((key) => '$key=${payload[key]}')
        .join('&');

    // Add app key to the string and get SHA-256 hash
    final signatureData = '$signatureBase&key=$_appKey';
    final bytes = utf8.encode(signatureData);
    final digest = sha256.convert(bytes);

    // Return uppercase hex string of the hash
    return digest.toString().toUpperCase();
  }
}
