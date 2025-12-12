import 'payment.dart';

class PaymentVerificationResult {
  final bool success;
  final Payment? payment;
  final String? errorMessage;
  final int attemptCount;
  final DateTime timestamp;
  final Map<String, dynamic>? chapaResponse;

  PaymentVerificationResult({
    required this.success,
    this.payment,
    this.errorMessage,
    required this.attemptCount,
    required this.timestamp,
    this.chapaResponse,
  });

  factory PaymentVerificationResult.success({
    required Payment payment,
    required int attemptCount,
    Map<String, dynamic>? chapaResponse,
  }) {
    return PaymentVerificationResult(
      success: true,
      payment: payment,
      attemptCount: attemptCount,
      timestamp: DateTime.now(),
      chapaResponse: chapaResponse,
    );
  }

  factory PaymentVerificationResult.failure({
    required String errorMessage,
    required int attemptCount,
    Map<String, dynamic>? chapaResponse,
  }) {
    return PaymentVerificationResult(
      success: false,
      errorMessage: errorMessage,
      attemptCount: attemptCount,
      timestamp: DateTime.now(),
      chapaResponse: chapaResponse,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'payment': payment?.toJson(),
      'error_message': errorMessage,
      'attempt_count': attemptCount,
      'timestamp': timestamp.toIso8601String(),
      'chapa_response': chapaResponse,
    };
  }
}
