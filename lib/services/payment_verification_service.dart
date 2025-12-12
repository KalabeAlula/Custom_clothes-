import 'package:custom_ware_clothes/Core/chapa_service.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/payment_verification_result.dart';
import 'package:custom_ware_clothes/services/checkout_service.dart';
import 'package:custom_ware_clothes/services/retry_queue_service.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for verifying payments and updating order status with robust persistence
class PaymentVerificationService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final CheckoutService _checkoutService = CheckoutService();

  static const int _maxRetryAttempts = 3;
  static const Duration _baseRetryDelay = Duration(seconds: 2);

  /// Verify payment and update order status with retry logic
  Future<PaymentVerificationResult> verifyAndProcessPaymentWithRetry({
    required String txRef,
    required String orderId,
    required String paymentMethod,
  }) async {
    // Log payment verification start
    AppLogger.paymentVerificationStart(
      txRef,
      paymentMethod: paymentMethod,
      orderId: orderId,
      attemptNumber: 1,
    );

    for (int attempt = 1; attempt <= _maxRetryAttempts; attempt++) {
      try {
        AppLogger.d(
          'Verification attempt $attempt for transaction $txRef',
          category: LogCategory.payment,
          component: 'PaymentVerificationService',
          operation: 'verify_payment',
          transactionId: txRef,
          context: {
            'attemptNumber': attempt,
            'maxAttempts': _maxRetryAttempts,
            'orderId': orderId,
            'paymentMethod': paymentMethod,
          },
        );

        // Check for duplicate payment first
        final existingPayment = await _checkForDuplicatePayment(txRef, orderId);
        if (existingPayment != null) {
          AppLogger.duplicatePaymentDetected(
            txRef,
            existingPaymentId: existingPayment.id.toString(),
            orderId: orderId,
          );
          return PaymentVerificationResult.success(
            payment: existingPayment,
            attemptCount: attempt,
          );
        }

        // Verify payment with the payment provider
        Map<String, dynamic> verificationResult;

        if (paymentMethod == 'Chapa') {
          verificationResult = await ChapaService.verifyPayment(txRef);
        } else {
          final errorMsg = 'Unknown payment method: $paymentMethod';
          AppLogger.paymentVerificationFailure(
            txRef,
            errorMessage: errorMsg,
            orderId: orderId,
            attemptNumber: attempt,
          );
          return PaymentVerificationResult.failure(
            errorMessage: errorMsg,
            attemptCount: attempt,
          );
        }

        if (!verificationResult['success']) {
          final errorMsg =
              'Payment verification failed: ${verificationResult['message']}';

          AppLogger.paymentVerificationFailure(
            txRef,
            errorMessage: errorMsg,
            orderId: orderId,
            attemptNumber: attempt,
          );

          if (attempt < _maxRetryAttempts) {
            await _waitForRetry(attempt);
            continue;
          }

          return PaymentVerificationResult.failure(
            errorMessage: errorMsg,
            attemptCount: attempt,
            chapaResponse: verificationResult,
          );
        }

        final paymentData = verificationResult['data'];
        final paymentStatus = paymentData['status']?.toString().toLowerCase();

        if (paymentStatus == 'success' || paymentStatus == 'completed') {
          // Payment is successful, update the order atomically
          final payment = await _persistPaymentWithTransaction(
            orderId: orderId,
            txRef: txRef,
            paymentMethod: paymentMethod,
            paymentData: paymentData,
            chapaResponse: verificationResult,
          );

          // Send notification email
          try {
            await _checkoutService.sendOrderNotificationForExistingOrder(
              orderId,
            );
          } catch (e) {
            AppLogger.w(
              'Failed to send notification email: $e',
              category: LogCategory.payment,
              component: 'PaymentVerificationService',
              operation: 'send_notification',
              transactionId: txRef,
              context: {'orderId': orderId},
            );
            // Don't fail the payment verification for email issues
          }

          AppLogger.paymentVerificationSuccess(
            txRef,
            paymentId: payment.id.toString(),
            orderId: orderId,
            amount: payment.amount,
            attemptNumber: attempt,
          );

          return PaymentVerificationResult.success(
            payment: payment,
            attemptCount: attempt,
            chapaResponse: verificationResult,
          );
        } else {
          // Payment failed, update order status
          await _handlePaymentVerificationFailure(
            orderId,
            paymentStatus,
            attempt,
          );

          final errorMsg = 'Payment failed with status: $paymentStatus';
          AppLogger.paymentVerificationFailure(
            txRef,
            errorMessage: errorMsg,
            orderId: orderId,
            attemptNumber: attempt,
          );

          return PaymentVerificationResult.failure(
            errorMessage: errorMsg,
            attemptCount: attempt,
            chapaResponse: verificationResult,
          );
        }
      } catch (e) {
        final errorMsg = 'Error verifying payment: $e';
        AppLogger.paymentVerificationFailure(
          txRef,
          errorMessage: errorMsg,
          orderId: orderId,
          attemptNumber: attempt,
          stackTrace: e.toString(),
        );

        if (attempt < _maxRetryAttempts) {
          await _waitForRetry(attempt);
          continue;
        }

        return PaymentVerificationResult.failure(
          errorMessage: errorMsg,
          attemptCount: attempt,
        );
      }
    }

    // This should never be reached, but just in case
    final errorMsg = 'Maximum retry attempts exceeded';
    AppLogger.paymentVerificationFailure(
      txRef,
      errorMessage: errorMsg,
      orderId: orderId,
      attemptNumber: _maxRetryAttempts,
    );

    return PaymentVerificationResult.failure(
      errorMessage: errorMsg,
      attemptCount: _maxRetryAttempts,
    );
  }

  /// Legacy method for backward compatibility
  Future<bool> verifyAndProcessPayment({
    required String txRef,
    required String orderId,
    required String paymentMethod,
  }) async {
    final result = await verifyAndProcessPaymentWithRetry(
      txRef: txRef,
      orderId: orderId,
      paymentMethod: paymentMethod,
    );
    return result.success;
  }

  /// Check for duplicate payment records
  Future<Payment?> _checkForDuplicatePayment(
    String txRef,
    String orderId,
  ) async {
    try {
      AppLogger.d(
        'Checking for duplicate payment',
        category: LogCategory.payment,
        component: 'PaymentVerificationService',
        operation: 'duplicate_check',
        transactionId: txRef,
        context: {'orderId': orderId},
      );

      final existingPayment =
          await _supabase
              .from('payments')
              .select('*')
              .or('chapa_tx_ref.eq.$txRef,order_id.eq.$orderId')
              .maybeSingle();

      if (existingPayment != null) {
        AppLogger.d(
          'Duplicate payment found',
          category: LogCategory.payment,
          component: 'PaymentVerificationService',
          operation: 'duplicate_check',
          transactionId: txRef,
          context: {
            'orderId': orderId,
            'existingPaymentId': existingPayment['id'],
          },
        );
        return Payment.fromJson(existingPayment);
      }

      AppLogger.d(
        'No duplicate payment found',
        category: LogCategory.payment,
        component: 'PaymentVerificationService',
        operation: 'duplicate_check',
        transactionId: txRef,
        context: {'orderId': orderId},
      );
      return null;
    } catch (e) {
      AppLogger.e(
        'Error checking for duplicate payment: $e',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'duplicate_check',
        transactionId: txRef,
        context: {'orderId': orderId},
        stackTrace: e.toString(),
      );
      return null;
    }
  }

  /// Persist payment with atomic database transaction
  Future<Payment> _persistPaymentWithTransaction({
    required String orderId,
    required String txRef,
    required String paymentMethod,
    required Map<String, dynamic> paymentData,
    required Map<String, dynamic> chapaResponse,
  }) async {
    try {
      AppLogger.paymentPersistenceStart(
        txRef,
        orderId: orderId,
        amount: double.tryParse(paymentData['amount']?.toString() ?? '0'),
      );

      // Get the order details first
      final orderResponse =
          await _supabase.from('orders').select('*').eq('id', orderId).single();

      AppLogger.d(
        'Retrieved order details for persistence',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'persist_payment',
        transactionId: txRef,
        context: {'orderId': orderId, 'userId': orderResponse['user_id']},
      );

      // Use a transaction-like approach by updating order and creating payment
      // Note: Supabase doesn't support explicit transactions in client libraries,
      // but we can simulate atomicity by careful error handling

      // Update order status first
      await _supabase
          .from('orders')
          .update({
            'status': 'completed',
            'payment_status': 'completed',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId);

      AppLogger.d(
        'Updated order status to completed',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'persist_payment',
        transactionId: txRef,
        context: {'orderId': orderId},
      );

      // Create payment record
      final paymentInsertData = {
        'user_id': orderResponse['user_id'],
        'order_id': orderId,
        'amount': double.parse(paymentData['amount']?.toString() ?? '0'),
        'order_number': orderId,
        'status': 'completed',
        'chapa_tx_ref': txRef,
        'payment_method': paymentMethod,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
        'metadata': chapaResponse,
        'retry_count': 0,
        'is_verified': true,
      };

      final paymentResponse =
          await _supabase
              .from('payments')
              .insert(paymentInsertData)
              .select()
              .single();

      final payment = Payment.fromJson(paymentResponse);

      AppLogger.paymentPersistenceSuccess(
        txRef,
        paymentId: payment.id.toString(),
        orderId: orderId,
      );

      return payment;
    } catch (e) {
      AppLogger.paymentPersistenceFailure(
        txRef,
        errorMessage: e.toString(),
        orderId: orderId,
        stackTrace: e.toString(),
      );

      // Try to rollback order status if payment creation failed
      try {
        await _supabase
            .from('orders')
            .update({'status': 'pending', 'payment_status': 'pending'})
            .eq('id', orderId);

        AppLogger.d(
          'Rolled back order status after payment persistence failure',
          category: LogCategory.database,
          component: 'PaymentVerificationService',
          operation: 'rollback',
          transactionId: txRef,
          context: {'orderId': orderId},
        );
      } catch (rollbackError) {
        AppLogger.e(
          'Failed to rollback order status: $rollbackError',
          category: LogCategory.database,
          component: 'PaymentVerificationService',
          operation: 'rollback',
          transactionId: txRef,
          context: {'orderId': orderId},
          stackTrace: rollbackError.toString(),
          criticalError: true,
        );
      }

      // Queue the failed payment operation for retry
      try {
        final queueId = await retryQueueService.queueFailedPaymentOperation(
          operationType: 'payment_persistence',
          paymentData: {
            'orderId': orderId,
            'txRef': txRef,
            'paymentMethod': paymentMethod,
            'paymentData': paymentData,
            'chapaResponse': chapaResponse,
          },
          errorMessage: 'Database persistence failed: $e',
          errorDetails: {
            'errorType': 'database_persistence_failure',
            'stackTrace': e.toString(),
            'timestamp': DateTime.now().toIso8601String(),
          },
        );

        AppLogger.retryQueueEntry(
          'payment_persistence',
          queueId: queueId,
          transactionId: txRef,
          errorMessage: 'Database persistence failed: $e',
        );
      } catch (queueError) {
        AppLogger.e(
          'Failed to queue payment operation for retry: $queueError',
          category: LogCategory.retry,
          component: 'PaymentVerificationService',
          operation: 'queue_retry',
          transactionId: txRef,
          context: {'orderId': orderId},
          stackTrace: queueError.toString(),
          criticalError: true,
        );
      }

      rethrow;
    }
  }

  /// Handle payment verification failure
  Future<void> _handlePaymentVerificationFailure(
    String orderId,
    String? paymentStatus,
    int attemptCount,
  ) async {
    try {
      await _supabase
          .from('orders')
          .update({
            'status': 'failed',
            'payment_status': 'failed',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId);

      AppLogger.e(
        'Payment failed for order with status: $paymentStatus',
        category: LogCategory.payment,
        component: 'PaymentVerificationService',
        operation: 'handle_failure',
        context: {
          'orderId': orderId,
          'paymentStatus': paymentStatus,
          'attemptCount': attemptCount,
        },
        criticalError: true,
      );
    } catch (e) {
      AppLogger.e(
        'Error updating failed order status: $e',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'handle_failure',
        context: {'orderId': orderId, 'paymentStatus': paymentStatus},
        stackTrace: e.toString(),
        criticalError: true,
      );
    }
  }

  /// Wait for retry with exponential backoff
  Future<void> _waitForRetry(int attemptNumber) async {
    final delay = Duration(
      milliseconds: _baseRetryDelay.inMilliseconds * (1 << (attemptNumber - 1)),
    );

    AppLogger.d(
      'Waiting ${delay.inMilliseconds}ms before retry attempt ${attemptNumber + 1}',
      category: LogCategory.retry,
      component: 'PaymentVerificationService',
      operation: 'wait_retry',
      context: {
        'currentAttempt': attemptNumber,
        'nextAttempt': attemptNumber + 1,
        'delayMs': delay.inMilliseconds,
      },
    );

    await Future.delayed(delay);
  }

  /// Check if an order has been paid
  Future<bool> isOrderPaid(String orderId) async {
    try {
      final orderData =
          await _supabase
              .from('orders')
              .select('payment_status')
              .eq('id', orderId)
              .single();

      final isPaid = orderData['payment_status'] == 'completed';

      AppLogger.d(
        'Order payment status checked',
        category: LogCategory.payment,
        component: 'PaymentVerificationService',
        operation: 'check_payment_status',
        context: {
          'orderId': orderId,
          'paymentStatus': orderData['payment_status'],
          'isPaid': isPaid,
        },
      );

      return isPaid;
    } catch (e) {
      AppLogger.e(
        'Error checking order payment status: $e',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'check_payment_status',
        context: {'orderId': orderId},
        stackTrace: e.toString(),
      );
      return false;
    }
  }

  /// Get payment details for an order
  Future<Payment?> getOrderPayment(String orderId) async {
    try {
      final paymentData =
          await _supabase
              .from('payments')
              .select('*')
              .eq('order_id', orderId)
              .single();

      final payment = Payment.fromJson(paymentData);

      AppLogger.d(
        'Retrieved payment for order',
        category: LogCategory.payment,
        component: 'PaymentVerificationService',
        operation: 'get_order_payment',
        context: {
          'orderId': orderId,
          'paymentId': payment.id,
          'amount': payment.amount,
          'status': payment.status,
        },
      );

      return payment;
    } catch (e) {
      AppLogger.e(
        'Error getting payment for order: $e',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'get_order_payment',
        context: {'orderId': orderId},
        stackTrace: e.toString(),
      );
      return null;
    }
  }

  /// Get all payments for a user
  Future<List<Payment>> getUserPayments(String userId) async {
    try {
      final paymentsData = await _supabase
          .from('payments')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final payments =
          paymentsData.map((data) => Payment.fromJson(data)).toList();

      AppLogger.d(
        'Retrieved payments for user',
        category: LogCategory.payment,
        component: 'PaymentVerificationService',
        operation: 'get_user_payments',
        context: {'userId': userId, 'paymentCount': payments.length},
      );

      return payments;
    } catch (e) {
      AppLogger.e(
        'Error getting payments for user: $e',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'get_user_payments',
        context: {'userId': userId},
        stackTrace: e.toString(),
      );
      return [];
    }
  }

  /// Get payment by transaction reference
  Future<Payment?> getPaymentByTxRef(String txRef) async {
    try {
      final paymentData =
          await _supabase
              .from('payments')
              .select('*')
              .eq('chapa_tx_ref', txRef)
              .maybeSingle();

      if (paymentData != null) {
        final payment = Payment.fromJson(paymentData);

        AppLogger.d(
          'Retrieved payment by transaction reference',
          category: LogCategory.payment,
          component: 'PaymentVerificationService',
          operation: 'get_payment_by_txref',
          transactionId: txRef,
          context: {
            'paymentId': payment.id,
            'orderId': payment.orderId,
            'amount': payment.amount,
          },
        );

        return payment;
      }

      AppLogger.d(
        'No payment found for transaction reference',
        category: LogCategory.payment,
        component: 'PaymentVerificationService',
        operation: 'get_payment_by_txref',
        transactionId: txRef,
      );

      return null;
    } catch (e) {
      AppLogger.e(
        'Error getting payment by transaction reference: $e',
        category: LogCategory.database,
        component: 'PaymentVerificationService',
        operation: 'get_payment_by_txref',
        transactionId: txRef,
        stackTrace: e.toString(),
      );
      return null;
    }
  }
}
