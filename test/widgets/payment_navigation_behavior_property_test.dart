import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/widgets/payment/paid_transactions_tab_simple.dart';
import 'package:custom_ware_clothes/Provider/payment_persistence_provider.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/user.dart';

/// **Feature: chapa-payment-persistence-fix, Property 8: Payment navigation behavior**
///
/// Property: For any payment record clicked in the UI, the system should navigate
/// to the corresponding order detail view
/// **Validates: Requirements 2.5**

void main() {
  group('Payment Navigation Behavior Property Tests', () {
    testWidgets(
      'Property 8: Payment cards are tappable and have navigation functionality',
      (WidgetTester tester) async {
        // Generate test payments with various characteristics
        final testPayments = _generateTestPayments();

        for (final payment in testPayments) {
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

          // Verify payment card exists and is tappable
          final paymentCard = find.byType(InkWell);
          expect(paymentCard, findsOneWidget);

          // Verify the InkWell has an onTap callback (navigation functionality)
          final inkWell = tester.widget<InkWell>(paymentCard);
          expect(inkWell.onTap, isNotNull);

          // Verify the payment card contains the expected payment information
          expect(find.text('Order #${payment.orderNumber}'), findsOneWidget);
          expect(
            find.text('\$${payment.amount.toStringAsFixed(2)}'),
            findsOneWidget,
          );
          expect(find.text('Tap to view order details'), findsOneWidget);

          container.dispose();
        }
      },
    );

    testWidgets(
      'Property 8: Navigation functionality exists for different order ID formats',
      (WidgetTester tester) async {
        // Test various order ID formats
        final orderIdFormats = [
          'order-123',
          'ORD-2024-001',
          '12345',
          'uuid-abc-def-123',
          'ORDER_WITH_UNDERSCORES_456',
        ];

        for (final orderId in orderIdFormats) {
          final payment = Payment(
            id: 1,
            userId: 'test-user-id',
            orderId: orderId,
            amount: 99.99,
            orderNumber: 'ORD-2024-001',
            status: 'completed',
            createdAt: DateTime.now(),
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

          // Verify payment card has navigation functionality regardless of order ID format
          final paymentCard = find.byType(InkWell);
          expect(paymentCard, findsOneWidget);

          final inkWell = tester.widget<InkWell>(paymentCard);
          expect(inkWell.onTap, isNotNull);

          // Verify the order information is displayed
          expect(find.text('Order #${payment.orderNumber}'), findsOneWidget);

          container.dispose();
        }
      },
    );

    testWidgets(
      'Property 8: Navigation functionality exists for different payment statuses',
      (WidgetTester tester) async {
        // Test navigation for payments with various statuses
        final statuses = ['completed', 'pending', 'failed', 'refunded'];

        for (final status in statuses) {
          final payment = Payment(
            id: 1,
            userId: 'test-user-id',
            orderId: 'order-$status-123',
            amount: 99.99,
            orderNumber: 'ORD-2024-001',
            status: status,
            createdAt: DateTime.now(),
            isVerified: status == 'completed',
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

          // Verify navigation functionality exists regardless of payment status
          final paymentCard = find.byType(InkWell);
          expect(paymentCard, findsOneWidget);

          final inkWell = tester.widget<InkWell>(paymentCard);
          expect(inkWell.onTap, isNotNull);

          // Verify status is displayed correctly
          expect(find.text(status.toUpperCase()), findsOneWidget);

          container.dispose();
        }
      },
    );

    testWidgets(
      'Property 8: Multiple payment records each have navigation functionality',
      (WidgetTester tester) async {
        // Test navigation with multiple payments
        final payments = [
          Payment(
            id: 1,
            userId: 'test-user-id',
            orderId: 'order-1',
            amount: 50.00,
            orderNumber: 'ORD-2024-001',
            status: 'completed',
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
            isVerified: true,
          ),
          Payment(
            id: 2,
            userId: 'test-user-id',
            orderId: 'order-2',
            amount: 75.50,
            orderNumber: 'ORD-2024-002',
            status: 'pending',
            createdAt: DateTime.now().subtract(const Duration(hours: 6)),
            isVerified: false,
          ),
          Payment(
            id: 3,
            userId: 'test-user-id',
            orderId: 'order-3',
            amount: 120.99,
            orderNumber: 'ORD-2024-003',
            status: 'completed',
            createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
            isVerified: true,
          ),
        ];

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
                  payments: payments,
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

        // Verify each payment card has navigation functionality
        final paymentCards = find.byType(InkWell);
        expect(paymentCards, findsNWidgets(3));

        for (int i = 0; i < payments.length; i++) {
          final inkWell = tester.widget<InkWell>(paymentCards.at(i));
          expect(inkWell.onTap, isNotNull);

          // Verify each payment's information is displayed
          expect(
            find.text('Order #${payments[i].orderNumber}'),
            findsOneWidget,
          );
          expect(
            find.text('\$${payments[i].amount.toStringAsFixed(2)}'),
            findsOneWidget,
          );
        }

        container.dispose();
      },
    );
  });
}

/// Generate test payments with various characteristics for navigation testing
List<Payment> _generateTestPayments() {
  return [
    // Standard completed payment
    Payment(
      id: 1,
      userId: 'user-1',
      orderId: 'order-standard-123',
      amount: 99.99,
      orderNumber: 'ORD-2024-001',
      status: 'completed',
      chapaTxRef: 'chapa-tx-123',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      paymentMethod: 'Chapa',
      isVerified: true,
    ),

    // Pending payment
    Payment(
      id: 2,
      userId: 'user-1',
      orderId: 'order-pending-456',
      amount: 150.75,
      orderNumber: 'ORD-2024-002',
      status: 'pending',
      teleBirrTxRef: 'telebirr-tx-456',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      paymentMethod: 'TeleBirr',
      isVerified: false,
    ),

    // Failed payment
    Payment(
      id: 3,
      userId: 'user-1',
      orderId: 'order-failed-789',
      amount: 25.00,
      orderNumber: 'ORD-2024-003',
      status: 'failed',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      isVerified: false,
    ),

    // Large amount payment
    Payment(
      id: 4,
      userId: 'user-1',
      orderId: 'order-large-999',
      amount: 1299.99,
      orderNumber: 'ORD-2024-004',
      status: 'completed',
      chapaTxRef: 'chapa-tx-large-999',
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      paymentMethod: 'Chapa',
      isVerified: true,
    ),
  ];
}
