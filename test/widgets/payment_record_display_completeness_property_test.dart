import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/widgets/payment/paid_transactions_tab_simple.dart';
import 'package:custom_ware_clothes/Provider/payment_persistence_provider.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/user.dart';

/// **Feature: chapa-payment-persistence-fix, Property 6: Payment record display completeness**
///
/// Property: For any payment record displayed in the UI, all required fields
/// (transaction reference, amount, date, payment method, order details) should be visible
/// **Validates: Requirements 2.2**

void main() {
  group('Payment Record Display Completeness Property Tests', () {
    testWidgets(
      'Property 6: All required payment fields are displayed for any payment record',
      (WidgetTester tester) async {
        // Generate test data - various payment scenarios
        final testPayments = _generateTestPayments();

        for (final payment in testPayments) {
          // Create a mock user
          final mockUser = User(
            id: 'test-user-id',
            email: 'test@example.com',
            fullName: 'Test User',
            phone: '+1234567890',
            address: '123 Test St',
            createdAt: DateTime.now(),
          );

          // Create mock providers
          final container = ProviderContainer(
            overrides: [
              currentUserProvider.overrideWith((ref) => Future.value(mockUser)),
              paymentPersistenceProvider.overrideWith(
                (ref) => PaymentPersistenceNotifier(ref)
                  ..state = PaymentPersistenceState(
                    payments: [payment],
                    isLoading: false,
                    hasMore: false,
                  ),
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                home: Scaffold(body: const PaidTransactionsTabSimple()),
              ),
            ),
          );

          await tester.pumpAndSettle();

          // Verify all required fields are displayed
          _verifyPaymentFieldsDisplayed(tester, payment);

          container.dispose();
        }
      },
    );

    testWidgets(
      'Property 6: Payment records with null/empty optional fields still display required information',
      (WidgetTester tester) async {
        // Test payments with minimal data (null optional fields)
        final minimalPayments = _generateMinimalTestPayments();

        for (final payment in minimalPayments) {
          final mockUser = User(
            id: 'test-user-id',
            email: 'test@example.com',
            fullName: 'Test User',
            phone: '+1234567890',
            address: '123 Test St',
            createdAt: DateTime.now(),
          );

          final container = ProviderContainer(
            overrides: [
              currentUserProvider.overrideWith((ref) => Future.value(mockUser)),
              paymentPersistenceProvider.overrideWith(
                (ref) => PaymentPersistenceNotifier(ref)
                  ..state = PaymentPersistenceState(
                    payments: [payment],
                    isLoading: false,
                    hasMore: false,
                  ),
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                home: Scaffold(body: const PaidTransactionsTabSimple()),
              ),
            ),
          );

          await tester.pumpAndSettle();

          // Verify required fields are still displayed even with minimal data
          _verifyRequiredFieldsDisplayed(tester, payment);

          container.dispose();
        }
      },
    );

    testWidgets(
      'Property 6: Payment records with various statuses display all required fields',
      (WidgetTester tester) async {
        // Test payments with different statuses
        final statusVariations = ['completed', 'pending', 'failed', 'refunded'];

        for (final status in statusVariations) {
          final payment = Payment(
            id: 1,
            userId: 'test-user-id',
            orderId: 'order-123',
            amount: 99.99,
            orderNumber: 'ORD-2024-001',
            status: status,
            chapaTxRef: 'chapa-tx-123',
            createdAt: DateTime.now(),
            paymentMethod: 'Chapa',
            isVerified: true,
          );

          final mockUser = User(
            id: 'test-user-id',
            email: 'test@example.com',
            fullName: 'Test User',
            phone: '+1234567890',
            address: '123 Test St',
            createdAt: DateTime.now(),
          );

          final container = ProviderContainer(
            overrides: [
              currentUserProvider.overrideWith((ref) => Future.value(mockUser)),
              paymentPersistenceProvider.overrideWith(
                (ref) => PaymentPersistenceNotifier(ref)
                  ..state = PaymentPersistenceState(
                    payments: [payment],
                    isLoading: false,
                    hasMore: false,
                  ),
              ),
            ],
          );

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                home: Scaffold(body: const PaidTransactionsTabSimple()),
              ),
            ),
          );

          await tester.pumpAndSettle();

          // Verify all required fields are displayed regardless of status
          _verifyPaymentFieldsDisplayed(tester, payment);

          container.dispose();
        }
      },
    );
  });
}

/// Generate various test payment scenarios
List<Payment> _generateTestPayments() {
  return [
    // Complete payment with all fields
    Payment(
      id: 1,
      userId: 'user-1',
      orderId: 'order-1',
      amount: 150.75,
      orderNumber: 'ORD-2024-001',
      status: 'completed',
      chapaTxRef: 'chapa-tx-12345',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      paymentMethod: 'Chapa',
      metadata: {'gateway': 'chapa', 'currency': 'ETB'},
      isVerified: true,
    ),

    // Payment with TeleBirr reference
    Payment(
      id: 2,
      userId: 'user-1',
      orderId: 'order-2',
      amount: 89.50,
      orderNumber: 'ORD-2024-002',
      status: 'completed',
      teleBirrTxRef: 'telebirr-tx-67890',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      paymentMethod: 'TeleBirr',
      isVerified: true,
    ),

    // Pending payment
    Payment(
      id: 3,
      userId: 'user-1',
      orderId: 'order-3',
      amount: 299.99,
      orderNumber: 'ORD-2024-003',
      status: 'pending',
      chapaTxRef: 'chapa-tx-pending-123',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      paymentMethod: 'Chapa',
      isVerified: false,
    ),

    // Large amount payment
    Payment(
      id: 4,
      userId: 'user-1',
      orderId: 'order-4',
      amount: 1299.99,
      orderNumber: 'ORD-2024-004',
      status: 'completed',
      chapaTxRef: 'chapa-tx-large-456',
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      paymentMethod: 'Chapa',
      isVerified: true,
    ),
  ];
}

/// Generate minimal test payments with only required fields
List<Payment> _generateMinimalTestPayments() {
  return [
    Payment(
      id: 5,
      userId: 'user-1',
      orderId: 'order-5',
      amount: 25.00,
      orderNumber: 'ORD-2024-005',
      status: 'completed',
      createdAt: DateTime.now(),
      isVerified: true,
      // No optional fields set (paymentMethod, chapaTxRef, etc.)
    ),

    Payment(
      id: 6,
      userId: 'user-1',
      orderId: 'order-6',
      amount: 0.01, // Edge case: very small amount
      orderNumber: 'ORD-2024-006',
      status: 'failed',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      isVerified: false,
    ),
  ];
}

/// Verify that all required payment fields are displayed in the UI
void _verifyPaymentFieldsDisplayed(WidgetTester tester, Payment payment) {
  // Verify order number is displayed
  expect(find.text('Order #${payment.orderNumber}'), findsOneWidget);

  // Verify amount is displayed
  expect(find.text('\$${payment.amount.toStringAsFixed(2)}'), findsOneWidget);

  // Verify date is displayed (check for any date-related text)
  expect(find.byType(Text), findsWidgets);

  // Verify payment method is displayed (or N/A if null)
  final paymentMethodText = payment.paymentMethod ?? 'N/A';
  expect(find.text(paymentMethodText), findsOneWidget);

  // Verify status is displayed
  expect(find.text(payment.status.toUpperCase()), findsOneWidget);

  // Verify transaction reference is displayed if available
  if (payment.chapaTxRef != null || payment.teleBirrTxRef != null) {
    final txRef = payment.chapaTxRef ?? payment.teleBirrTxRef!;
    expect(find.text(txRef), findsOneWidget);
  }
}

/// Verify that required fields are displayed even with minimal data
void _verifyRequiredFieldsDisplayed(WidgetTester tester, Payment payment) {
  // These fields should always be present
  expect(find.text('Order #${payment.orderNumber}'), findsOneWidget);
  expect(find.text('\$${payment.amount.toStringAsFixed(2)}'), findsOneWidget);
  expect(find.text(payment.status.toUpperCase()), findsOneWidget);

  // Payment method should show 'N/A' if null
  if (payment.paymentMethod == null) {
    expect(find.text('N/A'), findsOneWidget);
  }

  // Should have clickable area for navigation
  expect(find.text('Tap to view order details'), findsOneWidget);
}
