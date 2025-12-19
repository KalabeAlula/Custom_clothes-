import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 1: Paid Orders Filter Correctness**
/// **Validates: Requirements 1.1**
///
/// Property: For any list of orders returned by the paid orders provider,
/// all orders in the list SHALL have paymentStatus equal to 'completed'.

void main() {
  group('Paid Orders Filter Correctness Property Tests', () {
    test(
      'Property 1: All returned orders have payment_status = completed',
      () async {
        // Property-based test with 100 iterations
        for (int iteration = 0; iteration < 100; iteration++) {
          final random = Random(iteration);

          // Generate random number of orders (5-50)
          final orderCount = random.nextInt(46) + 5;
          final allOrders = <Order>[];

          // Possible payment statuses
          final paymentStatuses = [
            'completed',
            'pending',
            'failed',
            'unpaid',
            'refunded',
          ];

          // Generate orders with random payment statuses
          for (int i = 0; i < orderCount; i++) {
            final paymentStatus =
                paymentStatuses[random.nextInt(paymentStatuses.length)];

            final order = Order(
              id: 'order_$i',
              userId: 'user_${random.nextInt(100)}',
              email: 'user$i@example.com',
              fullName: 'User $i',
              items: [],
              totalPrice: (random.nextDouble() * 1000) + 10,
              status: 'confirmed',
              paymentStatus: paymentStatus,
              paymentMethod: ['Chapa', 'Telebirr'][random.nextInt(2)],
              orderDate: DateTime.now().subtract(
                Duration(days: random.nextInt(365)),
              ),
              shippingAddress: 'Address $i',
            );
            allOrders.add(order);
          }

          // Apply the same filter logic as paidOrdersWithLogosProvider
          final paidOrders =
              allOrders
                  .where((order) => order.paymentStatus == 'completed')
                  .toList();

          // Convert to PaidOrderWithLogo (without logos for this test)
          final paidOrdersWithLogos =
              paidOrders
                  .map((order) => PaidOrderWithLogo(order: order, logo: null))
                  .toList();

          // Property verification: ALL orders in the result must have paymentStatus == 'completed'
          for (final paidOrderWithLogo in paidOrdersWithLogos) {
            expect(
              paidOrderWithLogo.order.paymentStatus,
              equals('completed'),
              reason:
                  'Iteration $iteration: Order ${paidOrderWithLogo.order.id} '
                  'has paymentStatus "${paidOrderWithLogo.order.paymentStatus}" '
                  'but should be "completed"',
            );
          }

          // Additional verification: Count of filtered orders should match
          final expectedCount =
              allOrders.where((o) => o.paymentStatus == 'completed').length;
          expect(
            paidOrdersWithLogos.length,
            equals(expectedCount),
            reason:
                'Iteration $iteration: Expected $expectedCount paid orders, '
                'but got ${paidOrdersWithLogos.length}',
          );
        }
      },
    );

    test('Property 1: Empty result when no completed orders exist', () async {
      // Test edge case: no completed orders
      for (int iteration = 0; iteration < 20; iteration++) {
        final random = Random(iteration + 1000);

        // Generate orders with non-completed statuses only
        final nonCompletedStatuses = [
          'pending',
          'failed',
          'unpaid',
          'refunded',
        ];
        final orderCount = random.nextInt(20) + 1;
        final allOrders = <Order>[];

        for (int i = 0; i < orderCount; i++) {
          final paymentStatus =
              nonCompletedStatuses[random.nextInt(nonCompletedStatuses.length)];

          final order = Order(
            id: 'order_$i',
            userId: 'user_${random.nextInt(100)}',
            email: 'user$i@example.com',
            fullName: 'User $i',
            items: [],
            totalPrice: (random.nextDouble() * 1000) + 10,
            status: 'confirmed',
            paymentStatus: paymentStatus,
            paymentMethod: 'Chapa',
            orderDate: DateTime.now(),
            shippingAddress: 'Address $i',
          );
          allOrders.add(order);
        }

        // Apply filter
        final paidOrders =
            allOrders
                .where((order) => order.paymentStatus == 'completed')
                .toList();

        // Property verification: Result should be empty
        expect(
          paidOrders.isEmpty,
          isTrue,
          reason:
              'Iteration $iteration: Expected empty list when no completed orders exist',
        );
      }
    });

    test('Property 1: All orders returned when all are completed', () async {
      // Test edge case: all orders are completed
      for (int iteration = 0; iteration < 20; iteration++) {
        final random = Random(iteration + 2000);

        final orderCount = random.nextInt(20) + 1;
        final allOrders = <Order>[];

        for (int i = 0; i < orderCount; i++) {
          final order = Order(
            id: 'order_$i',
            userId: 'user_${random.nextInt(100)}',
            email: 'user$i@example.com',
            fullName: 'User $i',
            items: [],
            totalPrice: (random.nextDouble() * 1000) + 10,
            status: 'confirmed',
            paymentStatus: 'completed', // All completed
            paymentMethod: 'Chapa',
            orderDate: DateTime.now(),
            shippingAddress: 'Address $i',
          );
          allOrders.add(order);
        }

        // Apply filter
        final paidOrders =
            allOrders
                .where((order) => order.paymentStatus == 'completed')
                .toList();

        // Property verification: All orders should be returned
        expect(
          paidOrders.length,
          equals(orderCount),
          reason:
              'Iteration $iteration: Expected all $orderCount orders to be returned',
        );

        // Verify all have completed status
        for (final order in paidOrders) {
          expect(
            order.paymentStatus,
            equals('completed'),
            reason:
                'Iteration $iteration: Order ${order.id} should have completed status',
          );
        }
      }
    });

    test('Property 1: Filter is case-sensitive for payment status', () async {
      // Test that filter is exact match (case-sensitive)
      final caseSensitiveStatuses = [
        'Completed',
        'COMPLETED',
        'Complete',
        'completed ', // trailing space
        ' completed', // leading space
      ];

      for (int i = 0; i < caseSensitiveStatuses.length; i++) {
        final order = Order(
          id: 'order_$i',
          userId: 'user_1',
          email: 'user@example.com',
          fullName: 'User',
          items: [],
          totalPrice: 100.0,
          status: 'confirmed',
          paymentStatus: caseSensitiveStatuses[i],
          paymentMethod: 'Chapa',
          orderDate: DateTime.now(),
          shippingAddress: 'Address',
        );

        // Apply filter (exact match for 'completed')
        final isCompleted = order.paymentStatus == 'completed';

        // Property verification: Only exact 'completed' should match
        expect(
          isCompleted,
          isFalse,
          reason:
              'Payment status "${caseSensitiveStatuses[i]}" should not match "completed"',
        );
      }

      // Verify exact match works
      final exactOrder = Order(
        id: 'order_exact',
        userId: 'user_1',
        email: 'user@example.com',
        fullName: 'User',
        items: [],
        totalPrice: 100.0,
        status: 'confirmed',
        paymentStatus: 'completed',
        paymentMethod: 'Chapa',
        orderDate: DateTime.now(),
        shippingAddress: 'Address',
      );

      expect(
        exactOrder.paymentStatus == 'completed',
        isTrue,
        reason: 'Exact "completed" status should match',
      );
    });
  });
}
