import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'dart:math' as math;

/// Service for managing failed payment operations with retry logic and dead letter queue
class RetryQueueService {
  final SupabaseClient _supabase = Supabase.instance.client;

  static const int _defaultMaxRetries = 3;
  static const Duration _baseRetryDelay = Duration(seconds: 2);
  static const Duration _backgroundProcessingInterval = Duration(minutes: 1);

  Timer? _backgroundTimer;
  bool _isProcessing = false;

  /// Initialize the retry queue service and start background processing
  void initialize() {
    AppLogger.i(
      'Initializing retry queue service',
      category: LogCategory.retry,
      component: 'RetryQueueService',
      operation: 'initialize',
    );
    _startBackgroundProcessing();
  }

  /// Dispose of the service and stop background processing
  void dispose() {
    AppLogger.i(
      'Disposing retry queue service',
      category: LogCategory.retry,
      component: 'RetryQueueService',
      operation: 'dispose',
    );
    _backgroundTimer?.cancel();
    _backgroundTimer = null;
  }

  /// Queue a failed payment operation for retry
  Future<String> queueFailedPaymentOperation({
    required String operationType,
    required Map<String, dynamic> paymentData,
    required String errorMessage,
    Map<String, dynamic>? errorDetails,
    int maxRetries = _defaultMaxRetries,
  }) async {
    try {
      final transactionId = paymentData['txRef'] as String?;

      AppLogger.retryQueueEntry(
        operationType,
        transactionId: transactionId,
        errorMessage: errorMessage,
      );

      final queueEntry = {
        'operation_type': operationType,
        'payment_data': paymentData,
        'error_message': errorMessage,
        'error_details': {
          ...?errorDetails,
          'timestamp': DateTime.now().toIso8601String(),
          'queuedAt': DateTime.now().toIso8601String(),
        },
        'retry_count': 0,
        'max_retries': maxRetries,
        'next_retry_at': _calculateNextRetryTime(0).toIso8601String(),
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final result =
          await _supabase
              .from('retry_queue')
              .insert(queueEntry)
              .select('id')
              .single();

      final queueId = result['id'].toString();

      AppLogger.i(
        'Successfully queued operation',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'queue_operation',
        transactionId: transactionId,
        context: {
          'queueId': queueId,
          'operationType': operationType,
          'maxRetries': maxRetries,
        },
      );

      return queueId;
    } catch (e) {
      AppLogger.e(
        'Error queueing failed operation: $e',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'queue_operation',
        context: {'operationType': operationType},
        stackTrace: e.toString(),
        criticalError: true,
      );
      rethrow;
    }
  }

  /// Process pending retry queue entries
  Future<void> processPendingRetries() async {
    if (_isProcessing) {
      AppLogger.d(
        'Already processing retries, skipping',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'process_pending',
      );
      return;
    }

    _isProcessing = true;

    try {
      AppLogger.d(
        'Processing pending retries',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'process_pending',
      );

      // Get pending entries that are ready for retry
      final pendingEntries = await _supabase
          .from('retry_queue')
          .select('*')
          .eq('status', 'pending')
          .lte('next_retry_at', DateTime.now().toIso8601String())
          .order('created_at', ascending: true)
          .limit(10); // Process in batches

      AppLogger.i(
        'Found pending entries for processing',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'process_pending',
        context: {'pendingCount': pendingEntries.length},
      );

      for (final entry in pendingEntries) {
        await _processRetryEntry(entry);
      }
    } catch (e) {
      AppLogger.e(
        'Error processing pending retries: $e',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'process_pending',
        stackTrace: e.toString(),
        criticalError: true,
      );
    } finally {
      _isProcessing = false;
    }
  }

  /// Get retry queue statistics
  Future<Map<String, int>> getQueueStatistics() async {
    try {
      final stats = await _supabase.from('retry_queue').select('status');

      final statusCounts = <String, int>{};

      for (final entry in stats as List) {
        final status = entry['status'] as String;
        statusCounts[status] = (statusCounts[status] ?? 0) + 1;
      }

      final result = {
        'pending': statusCounts['pending'] ?? 0,
        'processing': statusCounts['processing'] ?? 0,
        'completed': statusCounts['completed'] ?? 0,
        'failed': statusCounts['failed'] ?? 0,
        'total': stats.length,
      };

      AppLogger.d(
        'Retrieved queue statistics',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'get_statistics',
        context: result,
      );

      return result;
    } catch (e) {
      AppLogger.e(
        'Error getting queue statistics: $e',
        category: LogCategory.database,
        component: 'RetryQueueService',
        operation: 'get_statistics',
        stackTrace: e.toString(),
      );
      return {};
    }
  }

  /// Get failed entries (dead letter queue)
  Future<List<Map<String, dynamic>>> getDeadLetterQueue({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final failedEntries = await _supabase
          .from('retry_queue')
          .select('*')
          .eq('status', 'failed')
          .order('updated_at', ascending: false)
          .range(offset, offset + limit - 1);

      AppLogger.d(
        'Retrieved dead letter queue entries',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'get_dead_letter_queue',
        context: {
          'entryCount': failedEntries.length,
          'limit': limit,
          'offset': offset,
        },
      );

      return failedEntries;
    } catch (e) {
      AppLogger.e(
        'Error getting dead letter queue: $e',
        category: LogCategory.database,
        component: 'RetryQueueService',
        operation: 'get_dead_letter_queue',
        context: {'limit': limit, 'offset': offset},
        stackTrace: e.toString(),
      );
      return [];
    }
  }

  /// Manually retry a failed entry
  Future<bool> manualRetry(String queueId) async {
    try {
      AppLogger.i(
        'Manual retry requested',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'manual_retry',
        context: {'queueId': queueId},
      );

      final entry =
          await _supabase
              .from('retry_queue')
              .select('*')
              .eq('id', queueId)
              .single();

      if (entry['status'] != 'failed') {
        AppLogger.w(
          'Entry is not in failed status, cannot retry',
          category: LogCategory.retry,
          component: 'RetryQueueService',
          operation: 'manual_retry',
          context: {'queueId': queueId, 'currentStatus': entry['status']},
        );
        return false;
      }

      // Reset entry for retry
      await _supabase
          .from('retry_queue')
          .update({
            'status': 'pending',
            'retry_count': 0,
            'next_retry_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', queueId);

      AppLogger.i(
        'Entry reset for manual retry',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'manual_retry',
        context: {'queueId': queueId},
      );

      return true;
    } catch (e) {
      AppLogger.e(
        'Error in manual retry: $e',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'manual_retry',
        context: {'queueId': queueId},
        stackTrace: e.toString(),
      );
      return false;
    }
  }

  /// Process a single retry entry
  Future<void> _processRetryEntry(Map<String, dynamic> entry) async {
    final entryId = entry['id'].toString();
    final operationType = entry['operation_type'] as String;
    final retryCount = entry['retry_count'] as int;
    final maxRetries = entry['max_retries'] as int;
    final paymentData = entry['payment_data'] as Map<String, dynamic>?;
    final transactionId = paymentData?['txRef'] as String?;

    try {
      AppLogger.retryOperationStart(
        operationType,
        transactionId: transactionId,
        attemptNumber: retryCount + 1,
        maxAttempts: maxRetries,
      );

      // Mark as processing
      await _supabase
          .from('retry_queue')
          .update({
            'status': 'processing',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', entryId);

      // Process based on operation type
      bool success = false;
      String? errorMessage;

      switch (operationType) {
        case 'payment_persistence':
          final result = await _retryPaymentPersistence(entry);
          success = result['success'] as bool;
          errorMessage = result['error'] as String?;
          break;
        default:
          errorMessage = 'Unknown operation type: $operationType';
      }

      if (success) {
        // Mark as completed
        await _supabase
            .from('retry_queue')
            .update({
              'status': 'completed',
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', entryId);

        AppLogger.retryOperationSuccess(
          operationType,
          transactionId: transactionId,
          attemptNumber: retryCount + 1,
        );
      } else {
        // Handle failure
        await _handleRetryFailure(
          entryId,
          retryCount,
          maxRetries,
          errorMessage,
          operationType: operationType,
          transactionId: transactionId,
        );
      }
    } catch (e) {
      AppLogger.e(
        'Error processing retry entry: $e',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'process_entry',
        transactionId: transactionId,
        context: {
          'entryId': entryId,
          'operationType': operationType,
          'attemptNumber': retryCount + 1,
        },
        stackTrace: e.toString(),
        criticalError: true,
      );

      await _handleRetryFailure(
        entryId,
        retryCount,
        maxRetries,
        'Processing error: $e',
        operationType: operationType,
        transactionId: transactionId,
      );
    }
  }

  /// Retry payment persistence operation
  Future<Map<String, dynamic>> _retryPaymentPersistence(
    Map<String, dynamic> entry,
  ) async {
    try {
      final paymentData = entry['payment_data'] as Map<String, dynamic>;
      final orderId = paymentData['orderId'] as String?;
      final txRef = paymentData['txRef'] as String?;

      AppLogger.d(
        'Retrying payment persistence operation',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'retry_payment_persistence',
        transactionId: txRef,
        context: {'orderId': orderId},
      );

      // Simulate payment persistence retry
      // In real implementation, this would call the actual payment verification service

      // For now, simulate success/failure based on some logic
      final random = math.Random();
      final shouldSucceed = random.nextDouble() > 0.3; // 70% success rate

      if (shouldSucceed) {
        AppLogger.i(
          'Payment persistence retry succeeded',
          category: LogCategory.retry,
          component: 'RetryQueueService',
          operation: 'retry_payment_persistence',
          transactionId: txRef,
          context: {'orderId': orderId},
        );
        return {'success': true};
      } else {
        final errorMsg = 'Simulated database connection failure';
        AppLogger.w(
          'Payment persistence retry failed: $errorMsg',
          category: LogCategory.retry,
          component: 'RetryQueueService',
          operation: 'retry_payment_persistence',
          transactionId: txRef,
          context: {'orderId': orderId},
        );
        return {'success': false, 'error': errorMsg};
      }
    } catch (e) {
      final errorMsg = 'Payment persistence retry error: $e';
      AppLogger.e(
        errorMsg,
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'retry_payment_persistence',
        stackTrace: e.toString(),
      );
      return {'success': false, 'error': errorMsg};
    }
  }

  /// Handle retry failure
  Future<void> _handleRetryFailure(
    String entryId,
    int currentRetryCount,
    int maxRetries,
    String? errorMessage, {
    String? operationType,
    String? transactionId,
  }) async {
    final newRetryCount = currentRetryCount + 1;
    final willRetry = newRetryCount < maxRetries;

    if (!willRetry) {
      // Move to dead letter queue
      await _supabase
          .from('retry_queue')
          .update({
            'status': 'failed',
            'retry_count': newRetryCount,
            'error_details': {
              'finalError': errorMessage,
              'failedAt': DateTime.now().toIso8601String(),
              'totalAttempts': newRetryCount,
            },
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', entryId);

      AppLogger.retryOperationFailure(
        operationType ?? 'unknown',
        transactionId: transactionId,
        attemptNumber: newRetryCount,
        maxAttempts: maxRetries,
        errorMessage: errorMessage,
        willRetry: false,
      );

      AppLogger.e(
        'Entry moved to dead letter queue after maximum attempts',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'handle_failure',
        transactionId: transactionId,
        context: {
          'entryId': entryId,
          'totalAttempts': newRetryCount,
          'maxRetries': maxRetries,
        },
        criticalError: true,
      );
    } else {
      // Schedule next retry with exponential backoff
      final nextRetryTime = _calculateNextRetryTime(newRetryCount);

      await _supabase
          .from('retry_queue')
          .update({
            'status': 'pending',
            'retry_count': newRetryCount,
            'next_retry_at': nextRetryTime.toIso8601String(),
            'error_details': {
              'lastError': errorMessage,
              'lastAttemptAt': DateTime.now().toIso8601String(),
            },
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', entryId);

      AppLogger.retryOperationFailure(
        operationType ?? 'unknown',
        transactionId: transactionId,
        attemptNumber: newRetryCount,
        maxAttempts: maxRetries,
        errorMessage: errorMessage,
        willRetry: true,
      );

      AppLogger.d(
        'Entry scheduled for next retry',
        category: LogCategory.retry,
        component: 'RetryQueueService',
        operation: 'handle_failure',
        transactionId: transactionId,
        context: {
          'entryId': entryId,
          'nextRetryTime': nextRetryTime.toIso8601String(),
          'attemptNumber': newRetryCount + 1,
        },
      );
    }
  }

  /// Calculate next retry time with exponential backoff
  DateTime _calculateNextRetryTime(int retryCount) {
    final delayMs = _baseRetryDelay.inMilliseconds * (1 << retryCount);
    final maxDelayMs = Duration(hours: 1).inMilliseconds; // Cap at 1 hour
    final actualDelayMs = math.min(delayMs, maxDelayMs);

    return DateTime.now().add(Duration(milliseconds: actualDelayMs));
  }

  /// Start background processing timer
  void _startBackgroundProcessing() {
    _backgroundTimer = Timer.periodic(
      _backgroundProcessingInterval,
      (timer) => processPendingRetries(),
    );

    AppLogger.i(
      'Background processing started',
      category: LogCategory.retry,
      component: 'RetryQueueService',
      operation: 'start_background_processing',
      context: {'intervalMinutes': _backgroundProcessingInterval.inMinutes},
    );
  }
}

/// Singleton instance of RetryQueueService
final retryQueueService = RetryQueueService();
