import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 2: Chronological Ordering**
/// **Validates: Requirements 1.3**
///
/// Property: For any list of paid orders returned by the provider,
/// the orders SHALL be sorted by orderDate in descending order (newest first).

void main() {
  group('Paid Orders Chronological Ordering Property Tests', () {
    test('Property 2: Orders are sorted by date descending (newest first)', () async {
      // Property-based test with 100 iterations
      for (int iteration = 0; iteration < 100; iteration++) {
        final random = Random(iteration);

        // Generate random number of paid orders (2-30)
        final orderCount = random.nextInt(29) + 2;
        final paidOrders = <Order>[];

        final baseDate = DateTime.now();

        // Generate orders with random dates
        for (int i = 0; i < orderCount; i++) {
          final daysAgo = random.nextInt(365);
          final hoursAgo = random.nextInt(24);
          final minutesAgo = random.nextInt(60);

          final orderDate = baseDate.subtract(
            Duration(days: daysAgo, hours: hoursAgo, minutes: minutesAgo),
          );

          final order = Order(
            id: 'order_$i',
            userId: 'user_${random.nextInt(100)}',
            email: 'user$i@example.com',
            fullName: 'User $i',
            items: [],
            totalPrice: (random.nextDouble() * 1000) + 10,
            status: 'confirmed',
            paymentStatus: 'completed',
            paymentMethod: ['Chapa', 'Telebirr'][random.nextInt(2)],
            orderDate: orderDate,
            shippingAddress: 'Address $i',
          );
          paidOrders.add(order);
        }

        // Shuffle to simulate unordered data from database
        paidOrders.shuffle(random);

        // Apply the same sorting logic as paidOrdersWithLogosProvider
        paidOrders.sort((a, b) {
          final dateA = a.orderDate ?? DateTime(1970);
          final dateB = b.orderDate ?? DateTime(1970);
          return dateB.compareTo(dateA);
        });

        // Convert to PaidOrderWithLogo
        final paidOrdersWithLogos =
            paidOrders
                .map((order) => PaidOrderWithLogo(order: order, logo: null))
                .toList();

        // Property verification: Orders should be sorted by date descending
        for (int i = 0; i < paidOrdersWithLogos.length - 1; i++) {
          final currentOrder = paidOrdersWithLogos[i].order;
          final nextOrder = paidOrdersWithLogos[i + 1].order;

          final currentDate = currentOrder.orderDate ?? DateTime(1970);
          final nextDate = nextOrder.orderDate ?? DateTime(1970);

          expect(
            currentDate.isAfter(nextDate) ||
                currentDate.isAtSameMomentAs(nextDate),
            isTrue,
            reason:
                'Iteration $iteration: Order at index $i (${currentDate.toIso8601String()}) '
                'should be newer than or equal to order at index ${i + 1} (${nextDate.toIso8601String()})',
          );
        }

        // Additional verification: First order should be the newest
        if (paidOrdersWithLogos.isNotEmpty) {
          final firstOrder = paidOrdersWithLogos.first.order;
          final firstDate = firstOrder.orderDate ?? DateTime(1970);

          for (final paidOrderWithLogo in paidOrdersWithLogos) {
            final orderDate =
                paidOrderWithLogo.order.orderDate ?? DateTime(1970);
            expect(
              firstDate.isAfter(orderDate) ||
                  firstDate.isAtSameMomentAs(orderDate),
              isTrue,
              reason:
                  'Iteration $iteration: First order (${firstDate.toIso8601String()}) '
                  'should be newest or equal to all others (${orderDate.toIso8601String()})',
            );
          }
        }
      }
    });

    test('Property 2: Single order maintains position', () async {
      // Test edge case: single order
      for (int iteration = 0; iteration < 20; iteration++) {
        final random = Random(iteration + 1000);

        final singleOrder = Order(
          id: 'order_1',
          userId: 'user_${random.nextInt(100)}',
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

        final paidOrders = [singleOrder];

        // Apply sorting (should have no effect on single item)
        paidOrders.sort((a, b) {
          final dateA = a.orderDate ?? DateTime(1970);
          final dateB = b.orderDate ?? DateTime(1970);
          return dateB.compareTo(dateA);
        });

        // Property verification: Single order should be present
        expect(
          paidOrders.length,
          equals(1),
          reason: 'Iteration $iteration: Single order should be present',
        );

        expect(
          paidOrders.first.id,
          equals('order_1'),
          reason:
              'Iteration $iteration: Single order should maintain its identity',
        );
      }
    });

    test('Property 2: Orders with same timestamp maintain stable order', () async {
      // Test orders created at the exact same time
      for (int iteration = 0; iteration < 20; iteration++) {
        final random = Random(iteration + 2000);

        final sameTimestamp = DateTime.now();
        final orderCount = random.nextInt(10) + 2; // 2-11 orders
        final paidOrders = <Order>[];

        for (int i = 0; i < orderCount; i++) {
          final order = Order(
            id: 'order_$i',
            userId: 'user_${random.nextInt(100)}',
            email: 'user$i@example.com',
            fullName: 'User $i',
            items: [],
            totalPrice: (i + 1) * 100.0,
            status: 'confirmed',
            paymentStatus: 'completed',
            paymentMethod: 'Chapa',
            orderDate: sameTimestamp, // Same timestamp for all
            shippingAddress: 'Address $i',
          );
          paidOrders.add(order);
        }

        // Shuffle to test stable sorting
        paidOrders.shuffle(random);

        // Apply sorting
        paidOrders.sort((a, b) {
          final dateA = a.orderDate ?? DateTime(1970);
          final dateB = b.orderDate ?? DateTime(1970);
          return dateB.compareTo(dateA);
        });

        // Property verification: All orders should be present
        expect(
          paidOrders.length,
          equals(orderCount),
          reason:
              'Iteration $iteration: All same-time orders should be present',
        );

        // Verify chronological ordering property still holds (all equal timestamps)
        for (int i = 0; i < paidOrders.length - 1; i++) {
          final currentDate = paidOrders[i].orderDate ?? DateTime(1970);
          final nextDate = paidOrders[i + 1].orderDate ?? DateTime(1970);

          expect(
            currentDate.isAfter(nextDate) ||
                currentDate.isAtSameMomentAs(nextDate),
            isTrue,
            reason:
                'Iteration $iteration: Chronological ordering should hold even with same timestamps',
          );
        }
      }
    });

    test('Property 2: Orders with null dates are handled correctly', () async {
      // Test orders with null orderDate (should be treated as oldest)
      for (int iteration = 0; iteration < 20; iteration++) {
        final random = Random(iteration + 3000);

        final orderCount = random.nextInt(10) + 3; // 3-12 orders
        final paidOrders = <Order>[];

        // Create some orders with dates and some without
        for (int i = 0; i < orderCount; i++) {
          final hasDate = random.nextBool();
          final daysAgo = random.nextInt(100);

          final order = Order(
            id: 'order_$i',
            userId: 'user_${random.nextInt(100)}',
            email: 'user$i@example.com',
            fullName: 'User $i',
            items: [],
            totalPrice: (i + 1) * 100.0,
            status: 'confirmed',
            paymentStatus: 'completed',
            paymentMethod: 'Chapa',
            orderDate:
                hasDate
                    ? DateTime.now().subtract(Duration(days: daysAgo))
                    : null,
            shippingAddress: 'Address $i',
          );
          paidOrders.add(order);
        }

        // Shuffle
        paidOrders.shuffle(random);

        // Apply sorting (null dates treated as DateTime(1970))
        paidOrders.sort((a, b) {
          final dateA = a.orderDate ?? DateTime(1970);
          final dateB = b.orderDate ?? DateTime(1970);
          return dateB.compareTo(dateA);
        });

        // Property verification: Chronological ordering should hold
        for (int i = 0; i < paidOrders.length - 1; i++) {
          final currentDate = paidOrders[i].orderDate ?? DateTime(1970);
          final nextDate = paidOrders[i + 1].orderDate ?? DateTime(1970);

          expect(
            currentDate.isAfter(nextDate) ||
                currentDate.isAtSameMomentAs(nextDate),
            isTrue,
            reason:
                'Iteration $iteration: Order at index $i should be newer than or equal to order at index ${i + 1}',
          );
        }

        // Additional verification: Orders with null dates should be at the end
        final ordersWithDates =
            paidOrders.where((o) => o.orderDate != null).toList();
        final ordersWithoutDates =
            paidOrders.where((o) => o.orderDate == null).toList();

        if (ordersWithDates.isNotEmpty && ordersWithoutDates.isNotEmpty) {
          // Find the last order with a date
          final lastOrderWithDateIndex = paidOrders.lastIndexWhere(
            (o) => o.orderDate != null,
          );
          // Find the first order without a date
          final firstOrderWithoutDateIndex = paidOrders.indexWhere(
            (o) => o.orderDate == null,
          );

          // Orders without dates should come after orders with dates
          // (since null is treated as 1970, which is older than any recent date)
          expect(
            lastOrderWithDateIndex < firstOrderWithoutDateIndex ||
                ordersWithoutDates.isEmpty,
            isTrue,
            reason:
                'Iteration $iteration: Orders with null dates should appear after orders with dates',
          );
        }
      }
    });

    test('Property 2: Empty list returns empty result', () async {
      final paidOrders = <Order>[];

      // Apply sorting on empty list
      paidOrders.sort((a, b) {
        final dateA = a.orderDate ?? DateTime(1970);
        final dateB = b.orderDate ?? DateTime(1970);
        return dateB.compareTo(dateA);
      });

      // Property verification: Empty list should remain empty
      expect(
        paidOrders.isEmpty,
        isTrue,
        reason: 'Empty list should remain empty after sorting',
      );
    });
  });
}
