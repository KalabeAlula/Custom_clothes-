import 'dart:convert';
import 'dart:developer' as developer;
import 'package:custom_ware_clothes/config.dart';
import 'package:custom_ware_clothes/Core/config_validator.dart';
import 'package:custom_ware_clothes/Core/chapa_error_handler.dart';
import 'package:custom_ware_clothes/Core/chapa_retry_handler.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ChapaService {
  // Use config values
  static const String _secretKey = ChapaConfig.secretKey;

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
    // Check if payments are allowed based on configuration
    if (!ConfigValidator.shouldAllowPayments()) {
      final configError = ChapaErrorHandler.handleConfigurationError(
        'Payment blocked due to invalid configuration',
        context: {'operation': 'initializePayment'},
      );
      ChapaErrorHandler.logError(configError);
      return {
        'success': false,
        'message': configError.userFriendlyMessage,
        'error_category': configError.category.name,
      };
    }

    // Validate required fields
    final validationError = _validatePaymentRequest(
      amount: amount,
      email: email,
      firstName: firstName,
      lastName: lastName,
      txRef: txRef,
    );
    if (validationError != null) {
      ChapaErrorHandler.logError(validationError);
      return {
        'success': false,
        'message': validationError.userFriendlyMessage,
        'error_category': validationError.category.name,
      };
    }

    developer.log(
      'Initializing Chapa payment for $amount $currency',
      name: 'ChapaService',
    );
    developer.log('Transaction reference: $txRef', name: 'ChapaService');

    // Simulate success in development mode if needed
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

    // Execute payment initialization with retry logic
    final retryResult =
        await ChapaRetryHandler.executeWithRetry<Map<String, dynamic>>(
          () => _performPaymentInitialization(
            amount: amount,
            currency: currency,
            email: email,
            firstName: firstName,
            lastName: lastName,
            txRef: txRef,
            callbackUrl: callbackUrl,
            title: title,
            description: description,
          ),
          ChapaRetryHandler.paymentInitializationConfig,
          operationName: 'Payment Initialization',
        );

    if (retryResult.isSuccess) {
      developer.log(
        'Payment initialization succeeded after ${retryResult.attemptCount} attempts',
        name: 'ChapaService',
      );
      return retryResult.result!;
    } else {
      developer.log(
        'Payment initialization failed after ${retryResult.attemptCount} attempts',
        name: 'ChapaService',
      );
      return {
        'success': false,
        'message': retryResult.error!.userFriendlyMessage,
        'error_category': retryResult.error!.category.name,
        'attempt_count': retryResult.attemptCount,
      };
    }
  }

  /// Perform the actual payment initialization HTTP request
  static Future<Map<String, dynamic>> _performPaymentInitialization({
    required String amount,
    required String currency,
    required String email,
    required String firstName,
    required String lastName,
    required String txRef,
    required String callbackUrl,
    String? title,
    String? description,
  }) async {
    // Create the request body for our server proxy
    final Map<String, dynamic> requestBody = {
      'amount': amount,
      'currency': currency,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'tx_ref': txRef,
      'callback_url': callbackUrl,
      'secret_key': _secretKey, // Include secret key for server to use
    };

    // Add optional fields if they exist
    if (title != null) requestBody['title'] = title;
    if (description != null) requestBody['description'] = description;

    developer.log(
      'Sending request to server proxy: ${NodemailerConfig.chapaInitializeUrl}',
      name: 'ChapaService',
    );
    developer.log(
      'Request body: ${json.encode(requestBody)}',
      name: 'ChapaService',
    );

    try {
      // Use server proxy instead of direct Chapa API call
      final response = await http.post(
        Uri.parse(NodemailerConfig.chapaInitializeUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      developer.log(
        'Server proxy response status: ${response.statusCode}',
        name: 'ChapaService',
      );
      developer.log(
        'Server proxy response body: ${response.body}',
        name: 'ChapaService',
      );

      // Handle successful response
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          return {
            'success': true,
            'data': responseData['data'],
            'message':
                responseData['message'] ?? 'Payment initialized successfully',
          };
        } else {
          // Server returned success=false
          throw ChapaError(
            category: ChapaErrorCategory.api,
            severity: ErrorSeverity.error,
            message: 'Server returned failure response',
            technicalDetails: 'Response: ${response.body}',
            userFriendlyMessage:
                responseData['message'] ?? 'Failed to initialize payment',
            context: {
              'statusCode': response.statusCode,
              'responseBody': response.body,
            },
          );
        }
      } else {
        // Handle error response
        final chapaError = ChapaErrorHandler.parseApiError(
          response.statusCode,
          response.body,
        );
        throw chapaError;
      }
    } catch (e) {
      if (e is ChapaError) {
        throw e;
      } else {
        // Handle network and other exceptions
        final networkError = ChapaErrorHandler.handleNetworkError(e);
        throw networkError;
      }
    }
  }

  /// Validate payment request parameters
  static ChapaError? _validatePaymentRequest({
    required String amount,
    required String email,
    required String firstName,
    required String lastName,
    required String txRef,
  }) {
    // Validate amount
    final amountValue = double.tryParse(amount);
    if (amountValue == null || amountValue <= 0) {
      return ChapaErrorHandler.handleValidationError(
        'amount',
        'Must be a positive number',
      );
    }

    // Validate email format (more strict validation for Chapa compatibility)
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email)) {
      return ChapaErrorHandler.handleValidationError(
        'email',
        'Invalid email format. Please use a valid email address like user@gmail.com',
      );
    }

    // Additional Chapa-specific email validation
    if (email.contains('example.com') || email.contains('test.com')) {
      return ChapaErrorHandler.handleValidationError(
        'email',
        'Please use a real email address. Test domains are not accepted.',
      );
    }

    // Validate required string fields
    if (firstName.trim().isEmpty) {
      return ChapaErrorHandler.handleValidationError(
        'firstName',
        'Cannot be empty',
      );
    }
    if (lastName.trim().isEmpty) {
      return ChapaErrorHandler.handleValidationError(
        'lastName',
        'Cannot be empty',
      );
    }
    if (txRef.trim().isEmpty) {
      return ChapaErrorHandler.handleValidationError(
        'txRef',
        'Cannot be empty',
      );
    }

    return null; // No validation errors
  }

  // Verify a payment transaction
  static Future<Map<String, dynamic>> verifyPayment(String txRef) async {
    // Check if payments are allowed based on configuration
    if (!ConfigValidator.shouldAllowPayments()) {
      final configError = ChapaErrorHandler.handleConfigurationError(
        'Payment verification blocked due to invalid configuration',
        context: {'operation': 'verifyPayment', 'txRef': txRef},
      );
      ChapaErrorHandler.logError(configError);
      return {
        'success': false,
        'message': configError.userFriendlyMessage,
        'error_category': configError.category.name,
      };
    }

    // Validate transaction reference
    if (txRef.trim().isEmpty) {
      final validationError = ChapaErrorHandler.handleValidationError(
        'txRef',
        'Transaction reference cannot be empty',
      );
      ChapaErrorHandler.logError(validationError);
      return {
        'success': false,
        'message': validationError.userFriendlyMessage,
        'error_category': validationError.category.name,
      };
    }

    developer.log(
      'Verifying Chapa payment for txRef: $txRef',
      name: 'ChapaService',
    );

    // Simulate success in development mode if needed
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

    // Execute payment verification with retry logic
    final retryResult =
        await ChapaRetryHandler.executeWithRetry<Map<String, dynamic>>(
          () => _performPaymentVerification(txRef),
          ChapaRetryHandler.paymentVerificationConfig,
          operationName: 'Payment Verification',
        );

    if (retryResult.isSuccess) {
      developer.log(
        'Payment verification succeeded after ${retryResult.attemptCount} attempts',
        name: 'ChapaService',
      );
      return retryResult.result!;
    } else {
      developer.log(
        'Payment verification failed after ${retryResult.attemptCount} attempts',
        name: 'ChapaService',
      );
      return {
        'success': false,
        'message': retryResult.error!.userFriendlyMessage,
        'error_category': retryResult.error!.category.name,
        'attempt_count': retryResult.attemptCount,
      };
    }
  }

  /// Perform the actual payment verification HTTP request
  static Future<Map<String, dynamic>> _performPaymentVerification(
    String txRef,
  ) async {
    developer.log(
      'Sending verification request to: ${NodemailerConfig.chapaVerifyUrl}/$txRef',
      name: 'ChapaService',
    );

    try {
      // Use server proxy instead of direct Chapa API call
      final response = await http.get(
        Uri.parse(
          '${NodemailerConfig.chapaVerifyUrl}/$txRef?secret_key=$_secretKey',
        ),
        headers: {'Content-Type': 'application/json'},
      );

      developer.log(
        'Server proxy verify response status: ${response.statusCode}',
        name: 'ChapaService',
      );
      developer.log(
        'Server proxy verify response body: ${response.body}',
        name: 'ChapaService',
      );

      // Handle successful response
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          return {
            'success': true,
            'data': responseData['data'],
            'message':
                responseData['message'] ?? 'Payment verified successfully',
          };
        } else {
          // Server returned success=false
          throw ChapaError(
            category: ChapaErrorCategory.api,
            severity: ErrorSeverity.error,
            message: 'Server returned failure response for verification',
            technicalDetails: 'Response: ${response.body}',
            userFriendlyMessage:
                responseData['message'] ?? 'Failed to verify payment',
            context: {
              'statusCode': response.statusCode,
              'responseBody': response.body,
              'txRef': txRef,
            },
          );
        }
      } else {
        // Handle error response
        final chapaError = ChapaErrorHandler.parseApiError(
          response.statusCode,
          response.body,
        );
        throw chapaError;
      }
    } catch (e) {
      if (e is ChapaError) {
        throw e;
      } else {
        // Handle network and other exceptions
        final networkError = ChapaErrorHandler.handleNetworkError(e);
        throw networkError;
      }
    }
  }

  // Open payment checkout URL
  static Future<bool> openCheckoutUrl(String url) async {
    try {
      // Validate URL format
      if (url.trim().isEmpty) {
        final validationError = ChapaErrorHandler.handleValidationError(
          'checkout_url',
          'URL cannot be empty',
        );
        ChapaErrorHandler.logError(validationError);
        throw validationError;
      }

      final Uri uri = Uri.parse(url);
      developer.log('Launching payment URL: $url', name: 'ChapaService');

      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) {
          developer.log(
            'Successfully launched payment URL',
            name: 'ChapaService',
          );
          return true;
        } else {
          final launchError = ChapaError(
            category: ChapaErrorCategory.businessLogic,
            severity: ErrorSeverity.error,
            message: 'Failed to launch payment URL',
            technicalDetails: 'launchUrl returned false for URL: $url',
            userFriendlyMessage:
                'Unable to open payment page. Please try again.',
            context: {'url': url},
          );
          ChapaErrorHandler.logError(launchError);
          throw launchError;
        }
      } else {
        final cannotLaunchError = ChapaError(
          category: ChapaErrorCategory.businessLogic,
          severity: ErrorSeverity.error,
          message: 'Cannot launch payment URL',
          technicalDetails: 'canLaunchUrl returned false for URL: $url',
          userFriendlyMessage:
              'Unable to open payment page. Please check if you have a web browser installed.',
          context: {'url': url},
        );
        ChapaErrorHandler.logError(cannotLaunchError);
        throw cannotLaunchError;
      }
    } catch (e) {
      if (e is ChapaError) {
        throw e;
      } else {
        final urlError = ChapaError(
          category: ChapaErrorCategory.validation,
          severity: ErrorSeverity.error,
          message: 'Invalid payment URL format',
          technicalDetails: 'URL parsing failed: $e, URL: $url',
          userFriendlyMessage:
              'Invalid payment URL received. Please try again.',
          context: {'url': url, 'parseError': e.toString()},
        );
        ChapaErrorHandler.logError(urlError);
        throw urlError;
      }
    }
  }
}
