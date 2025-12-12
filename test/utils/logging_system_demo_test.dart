import 'package:test/test.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

/// Demonstration of the comprehensive logging system
void main() {
  group('Logging System Demonstration', () {
    setUp(() {
      AppLogger.clearLogHistory();
    });

    test('Comprehensive logging system demonstration', () {
      // Demonstrate different log levels and categories
      AppLogger.d(
        'Debug message for development',
        category: LogCategory.general,
      );
      AppLogger.i(
        'Info message for normal operations',
        category: LogCategory.payment,
      );
      AppLogger.w(
        'Warning message for potential issues',
        category: LogCategory.retry,
      );
      AppLogger.e('Error message for failures', category: LogCategory.database);
      AppLogger.critical(
        'Critical error that must be addressed',
        category: LogCategory.network,
      );

      // Demonstrate contextual logging
      AppLogger.i(
        'Payment processing started',
        category: LogCategory.payment,
        component: 'PaymentService',
        operation: 'process_payment',
        transactionId: 'TX_12345',
        context: {'amount': 100.0, 'currency': 'USD', 'method': 'credit_card'},
      );

      // Demonstrate specialized payment logging methods
      AppLogger.paymentVerificationStart(
        'TX_12345',
        paymentMethod: 'Chapa',
        orderId: 'ORDER_123',
      );
      AppLogger.paymentVerificationSuccess(
        'TX_12345',
        paymentId: 'PAY_456',
        orderId: 'ORDER_123',
        amount: 100.0,
      );

      // Demonstrate retry logging methods
      AppLogger.retryOperationStart(
        'payment_persistence',
        transactionId: 'TX_12345',
        attemptNumber: 1,
      );
      AppLogger.retryOperationFailure(
        'payment_persistence',
        transactionId: 'TX_12345',
        attemptNumber: 1,
        willRetry: true,
      );
      AppLogger.retryQueueEntry(
        'payment_persistence',
        transactionId: 'TX_12345',
        queueId: 'QUEUE_789',
      );

      // Get and verify log history
      final allLogs = AppLogger.getLogHistory();
      expect(
        allLogs.length,
        greaterThan(5),
        reason: 'Should have multiple log entries',
      );

      // Verify payment logs
      final paymentLogs = AppLogger.getLogHistory(
        category: LogCategory.payment,
      );
      expect(
        paymentLogs.isNotEmpty,
        isTrue,
        reason: 'Should have payment logs',
      );

      // Verify retry logs
      final retryLogs = AppLogger.getLogHistory(category: LogCategory.retry);
      expect(retryLogs.isNotEmpty, isTrue, reason: 'Should have retry logs');

      // Verify log structure
      for (final log in allLogs) {
        expect(
          log.timestamp,
          isNotNull,
          reason: 'All logs should have timestamps',
        );
        expect(log.level, isNotNull, reason: 'All logs should have levels');
        expect(
          log.category,
          isNotNull,
          reason: 'All logs should have categories',
        );
        expect(
          log.message,
          isNotEmpty,
          reason: 'All logs should have messages',
        );
      }

      // Demonstrate log statistics
      final stats = AppLogger.getLogStatistics();
      expect(
        stats['total_count'],
        equals(allLogs.length),
        reason: 'Statistics should match log count',
      );
      expect(
        stats['payment_count'],
        equals(paymentLogs.length),
        reason: 'Payment stats should match',
      );
      expect(
        stats['retry_count'],
        equals(retryLogs.length),
        reason: 'Retry stats should match',
      );

      // Print summary for demonstration
      print('\n=== Logging System Demonstration ===');
      print('Total logs: ${stats['total_count']}');
      print('Payment logs: ${stats['payment_count']}');
      print('Retry logs: ${stats['retry_count']}');
      print('Info logs: ${stats['info_count']}');
      print('Error logs: ${stats['error_count']}');
      print('Critical logs: ${stats['critical_count']}');

      print('\nSample log entries:');
      for (final log in allLogs.take(3)) {
        print('${log.level.name.toUpperCase()}: ${log.message}');
        if (log.context != null) {
          print('  Context: ${log.context}');
        }
      }
      print('=====================================\n');
    });
  });
}
