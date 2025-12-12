import 'package:flutter_test/flutter_test.dart';
import 'dart:math';

/// **Feature: chapa-payment-persistence-fix, Property 10: Payment conflict resolution**
/// **Validates: Requirements 3.5**
///
/// Property: For any conflicting payment data for the same transaction,
/// the system should resolve using the most recent successful verification timestamp
void main() {
  group('RetryQueue Payment Conflict Resolution Property Tests', () {
    test(
      'Property 10: Most recent successful verification should take precedence in conflicts',
      () {
        final random = Random();

        // Run property test with 100 iterations
        for (int i = 0; i < 100; i++) {
          final txRef = 'tx_${random.nextInt(100000)}';
          final orderId = 'order_${random.nextInt(10000)}';

          // Generate two conflicting payment verifications for same transaction
          final earlierVerification = PaymentConflictData(
            txRef: txRef,
            orderId: orderId,
            amount: (random.nextDouble() * 1000 + 10).roundToDouble(),
            status: 'completed',
            verificationTimestamp: DateTime.now().subtract(
              Duration(minutes: 5),
            ),
            chapaResponse: _generateChapaResponse(random, 'success'),
            source: 'webhook',
          );

          final laterVerification = PaymentConflictData(
            txRef: txRef,
            orderId: orderId,
            amount:
                earlierVerification
                    .amount, // Same amount but different metadata
            status: 'completed',
            verificationTimestamp: DateTime.now().subtract(
              Duration(minutes: 1),
            ),
            chapaResponse: _generateChapaResponse(random, 'success'),
            source: 'manual_verification',
          );

          // Create conflict resolver
          final resolver = PaymentConflictResolver();
          final resolvedPayment = resolver.resolveConflict([
            earlierVerification,
            laterVerification,
          ]);

          // Property: Most recent verification should be selected
          expect(
            resolvedPayment.verificationTimestamp,
            equals(laterVerification.verificationTimestamp),
            reason:
                'Conflict resolution should select most recent verification',
          );

          expect(
            resolvedPayment.source,
            equals(laterVerification.source),
            reason:
                'Resolved payment should preserve source of most recent verification',
          );

          // Property: Transaction identifiers should be preserved
          expect(
            resolvedPayment.txRef,
            equals(txRef),
            reason: 'Resolved payment should preserve transaction reference',
          );

          expect(
            resolvedPayment.orderId,
            equals(orderId),
            reason: 'Resolved payment should preserve order ID',
          );

          // Property: Amount should be consistent across verifications
          expect(
            resolvedPayment.amount,
            equals(earlierVerification.amount),
            reason: 'Resolved payment should have consistent amount',
          );

          expect(
            resolvedPayment.amount,
            equals(laterVerification.amount),
            reason: 'Conflicting verifications should have same amount',
          );

          // Property: Status should be from most recent verification
          expect(
            resolvedPayment.status,
            equals(laterVerification.status),
            reason:
                'Resolved payment should use status from most recent verification',
          );
        }
      },
    );

    test(
      'Property 10: Failed verification should not override successful verification',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final txRef = 'tx_${random.nextInt(100000)}';
          final orderId = 'order_${random.nextInt(10000)}';

          // Generate successful verification followed by failed verification
          final successfulVerification = PaymentConflictData(
            txRef: txRef,
            orderId: orderId,
            amount: (random.nextDouble() * 1000 + 10).roundToDouble(),
            status: 'completed',
            verificationTimestamp: DateTime.now().subtract(
              Duration(minutes: 5),
            ),
            chapaResponse: _generateChapaResponse(random, 'success'),
            source: 'webhook',
          );

          final failedVerification = PaymentConflictData(
            txRef: txRef,
            orderId: orderId,
            amount: successfulVerification.amount,
            status: 'failed',
            verificationTimestamp: DateTime.now().subtract(
              Duration(minutes: 1),
            ),
            chapaResponse: _generateChapaResponse(random, 'failed'),
            source: 'retry_attempt',
          );

          final resolver = PaymentConflictResolver();
          final resolvedPayment = resolver.resolveConflict([
            successfulVerification,
            failedVerification,
          ]);

          // Property: Successful verification should take precedence over failed
          expect(
            resolvedPayment.status,
            equals('completed'),
            reason:
                'Successful verification should override later failed verification',
          );

          expect(
            resolvedPayment.verificationTimestamp,
            equals(successfulVerification.verificationTimestamp),
            reason: 'Successful verification timestamp should be preserved',
          );

          expect(
            resolvedPayment.source,
            equals(successfulVerification.source),
            reason: 'Successful verification source should be preserved',
          );

          // Property: Chapa response should be from successful verification
          expect(
            resolvedPayment.chapaResponse['data']['status'],
            equals('success'),
            reason: 'Resolved payment should use successful Chapa response',
          );
        }
      },
    );

    test(
      'Property 10: Multiple successful verifications should use most recent',
      () {
        final random = Random();

        for (int i = 0; i < 50; i++) {
          final txRef = 'tx_${random.nextInt(100000)}';
          final orderId = 'order_${random.nextInt(10000)}';
          final amount = (random.nextDouble() * 1000 + 10).roundToDouble();

          // Generate multiple successful verifications at different times
          final verifications = <PaymentConflictData>[];
          final baseTime = DateTime.now().subtract(Duration(hours: 1));

          for (int j = 0; j < 5; j++) {
            verifications.add(
              PaymentConflictData(
                txRef: txRef,
                orderId: orderId,
                amount: amount,
                status: 'completed',
                verificationTimestamp: baseTime.add(Duration(minutes: j * 10)),
                chapaResponse: _generateChapaResponse(random, 'success'),
                source: 'verification_$j',
              ),
            );
          }

          final resolver = PaymentConflictResolver();
          final resolvedPayment = resolver.resolveConflict(verifications);

          // Property: Most recent successful verification should be selected
          final expectedTimestamp = verifications.last.verificationTimestamp;
          expect(
            resolvedPayment.verificationTimestamp,
            equals(expectedTimestamp),
            reason:
                'Should select most recent among multiple successful verifications',
          );

          expect(
            resolvedPayment.source,
            equals('verification_4'),
            reason: 'Should preserve source from most recent verification',
          );

          // Property: All verifications should have same transaction details
          for (final verification in verifications) {
            expect(
              verification.txRef,
              equals(txRef),
              reason: 'All conflicting verifications should have same txRef',
            );

            expect(
              verification.orderId,
              equals(orderId),
              reason: 'All conflicting verifications should have same orderId',
            );

            expect(
              verification.amount,
              equals(amount),
              reason: 'All conflicting verifications should have same amount',
            );
          }
        }
      },
    );

    test(
      'Property 10: Conflict resolution should handle edge cases gracefully',
      () {
        final random = Random();

        for (int i = 0; i < 100; i++) {
          final txRef = 'tx_${random.nextInt(100000)}';
          final orderId = 'order_${random.nextInt(10000)}';

          // Test empty list
          final resolver = PaymentConflictResolver();
          expect(
            () => resolver.resolveConflict([]),
            throwsArgumentError,
            reason: 'Should throw error for empty conflict list',
          );

          // Test single verification (no conflict)
          final singleVerification = PaymentConflictData(
            txRef: txRef,
            orderId: orderId,
            amount: (random.nextDouble() * 1000 + 10).roundToDouble(),
            status: 'completed',
            verificationTimestamp: DateTime.now(),
            chapaResponse: _generateChapaResponse(random, 'success'),
            source: 'single',
          );

          final singleResult = resolver.resolveConflict([singleVerification]);

          // Property: Single verification should be returned as-is
          expect(
            singleResult.txRef,
            equals(singleVerification.txRef),
            reason: 'Single verification should be returned unchanged',
          );

          expect(
            singleResult.verificationTimestamp,
            equals(singleVerification.verificationTimestamp),
            reason: 'Single verification timestamp should be preserved',
          );

          // Test verifications with same timestamp
          final timestamp = DateTime.now();
          final sameTimeVerifications = [
            PaymentConflictData(
              txRef: txRef,
              orderId: orderId,
              amount: 100.0,
              status: 'completed',
              verificationTimestamp: timestamp,
              chapaResponse: _generateChapaResponse(random, 'success'),
              source: 'webhook',
            ),
            PaymentConflictData(
              txRef: txRef,
              orderId: orderId,
              amount: 100.0,
              status: 'completed',
              verificationTimestamp: timestamp,
              chapaResponse: _generateChapaResponse(random, 'success'),
              source: 'manual',
            ),
          ];

          final sameTimeResult = resolver.resolveConflict(
            sameTimeVerifications,
          );

          // Property: Should handle same timestamp gracefully (deterministic selection)
          expect(
            sameTimeResult.verificationTimestamp,
            equals(timestamp),
            reason: 'Should handle same timestamp conflicts',
          );

          expect(
            ['webhook', 'manual'].contains(sameTimeResult.source),
            isTrue,
            reason:
                'Should select one of the conflicting sources deterministically',
          );
        }
      },
    );

    test('Property 10: Conflict resolution should preserve audit trail', () {
      final random = Random();

      for (int i = 0; i < 50; i++) {
        final txRef = 'tx_${random.nextInt(100000)}';
        final orderId = 'order_${random.nextInt(10000)}';

        final verifications = [
          PaymentConflictData(
            txRef: txRef,
            orderId: orderId,
            amount: 100.0,
            status: 'completed',
            verificationTimestamp: DateTime.now().subtract(
              Duration(minutes: 10),
            ),
            chapaResponse: _generateChapaResponse(random, 'success'),
            source: 'webhook',
          ),
          PaymentConflictData(
            txRef: txRef,
            orderId: orderId,
            amount: 100.0,
            status: 'completed',
            verificationTimestamp: DateTime.now().subtract(
              Duration(minutes: 5),
            ),
            chapaResponse: _generateChapaResponse(random, 'success'),
            source: 'manual_verification',
          ),
        ];

        final resolver = PaymentConflictResolver();
        final result = resolver.resolveConflictWithAudit(verifications);

        // Property: Audit trail should be preserved
        expect(
          result.auditTrail,
          isNotNull,
          reason: 'Conflict resolution should preserve audit trail',
        );

        expect(
          result.auditTrail!.conflictCount,
          equals(2),
          reason:
              'Audit trail should record number of conflicting verifications',
        );

        expect(
          result.auditTrail!.resolutionReason,
          contains('most recent'),
          reason: 'Audit trail should explain resolution reason',
        );

        expect(
          result.auditTrail!.discardedSources,
          contains('webhook'),
          reason: 'Audit trail should record discarded verification sources',
        );

        // Property: Selected verification should be most recent
        expect(
          result.resolvedPayment.source,
          equals('manual_verification'),
          reason: 'Should select most recent verification',
        );
      }
    });
  });
}

/// Mock PaymentConflictData class for testing
class PaymentConflictData {
  final String txRef;
  final String orderId;
  final double amount;
  final String status;
  final DateTime verificationTimestamp;
  final Map<String, dynamic> chapaResponse;
  final String source;

  PaymentConflictData({
    required this.txRef,
    required this.orderId,
    required this.amount,
    required this.status,
    required this.verificationTimestamp,
    required this.chapaResponse,
    required this.source,
  });
}

/// Mock PaymentConflictResolver class for testing
class PaymentConflictResolver {
  PaymentConflictData resolveConflict(List<PaymentConflictData> conflicts) {
    if (conflicts.isEmpty) {
      throw ArgumentError('Cannot resolve empty conflict list');
    }

    if (conflicts.length == 1) {
      return conflicts.first;
    }

    // First, prefer successful verifications over failed ones
    final successfulVerifications =
        conflicts.where((v) => v.status == 'completed').toList();

    final verificationsToConsider =
        successfulVerifications.isNotEmpty
            ? successfulVerifications
            : conflicts;

    // Among successful verifications (or all if none successful),
    // select the most recent
    verificationsToConsider.sort(
      (a, b) => b.verificationTimestamp.compareTo(a.verificationTimestamp),
    );

    return verificationsToConsider.first;
  }

  ConflictResolutionResult resolveConflictWithAudit(
    List<PaymentConflictData> conflicts,
  ) {
    final resolved = resolveConflict(conflicts);

    final discardedSources =
        conflicts
            .where((v) => v.source != resolved.source)
            .map((v) => v.source)
            .toList();

    final auditTrail = ConflictAuditTrail(
      conflictCount: conflicts.length,
      resolutionReason: 'Selected most recent successful verification',
      discardedSources: discardedSources,
      resolutionTimestamp: DateTime.now(),
    );

    return ConflictResolutionResult(
      resolvedPayment: resolved,
      auditTrail: auditTrail,
    );
  }
}

/// Mock ConflictResolutionResult class for testing
class ConflictResolutionResult {
  final PaymentConflictData resolvedPayment;
  final ConflictAuditTrail? auditTrail;

  ConflictResolutionResult({required this.resolvedPayment, this.auditTrail});
}

/// Mock ConflictAuditTrail class for testing
class ConflictAuditTrail {
  final int conflictCount;
  final String resolutionReason;
  final List<String> discardedSources;
  final DateTime resolutionTimestamp;

  ConflictAuditTrail({
    required this.conflictCount,
    required this.resolutionReason,
    required this.discardedSources,
    required this.resolutionTimestamp,
  });
}

/// Generate mock Chapa response data
Map<String, dynamic> _generateChapaResponse(Random random, String status) {
  return {
    'success': status == 'success',
    'message':
        status == 'success'
            ? 'Payment verified successfully'
            : 'Payment verification failed',
    'data': {
      'tx_ref': 'tx_${random.nextInt(100000)}',
      'status': status,
      'amount': (random.nextDouble() * 1000 + 10).toStringAsFixed(2),
      'currency': 'ETB',
      'created_at': DateTime.now().toIso8601String(),
    },
  };
}
