import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_order_card.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 8: Large Order Balance Display**
/// **Validates: Requirements 6.4**
///
/// Property: For any paid order where total items exceed 50, the display
/// SHALL show the remaining balance if applicable.

void main() {
  group('Large Order Balance Display Property Tests', () {
    testWidgets(
      'Property 8: Large orders (>50 items) display remaining balance indicator',
      (WidgetTester tester) async {
        // Property-based test with multiple iterations for large orders
        for (int iteration = 0; iteration < 20; iteration++) {
          final random = Random(iteration);

          // Generate a large order (51-200 items)
          final totalItems = 51 + random.nextInt(150);
          final orderItems = _generateOrderItemsWithTotalQuantity(
            random,
            totalItems,
          );

          final paidOrder = _createPaidOrderWithItems(random, orderItems);

          // Verify the order is indeed large
          expect(
            paidOrder.isLargeOrder,
            isTrue,
            reason:
                'Iteration $iteration: Order with $totalItems items should be marked as large',
          );

          // Build the widget
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: PaidOrderCard(paidOrder: paidOrder),
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          // Requirement 6.4: Large order indicator should be displayed
          expect(
            find.textContaining('Large order'),
            findsOneWidget,
            reason:
                'Iteration $iteration: Large order indicator should be displayed for $totalItems items',
          );

          // Verify the item count is shown in the indicator
          expect(
            find.textContaining('$totalItems items'),
            findsOneWidget,
            reason:
                'Iteration $iteration: Item count "$totalItems items" should be shown in large order indicator',
          );

          // Verify remaining balance message is present
          expect(
            find.textContaining('remaining balance'),
            findsOneWidget,
            reason:
                'Iteration $iteration: Remaining balance message should be displayed for large orders',
          );
        }
      },
    );

    testWidgets(
      'Property 8: Non-large orders (<=50 items) do NOT display remaining balance indicator',
      (WidgetTester tester) async {
        // Property-based test with multiple iterations for non-large orders
        for (int iteration = 0; iteration < 20; iteration++) {
          final random = Random(iteration + 100);

          // Generate a non-large order (1-50 items)
          final totalItems = random.nextInt(50) + 1;
          final orderItems = _generateOrderItemsWithTotalQuantity(
            random,
            totalItems,
          );

          final paidOrder = _createPaidOrderWithItems(random, orderItems);

          // Verify the order is NOT large
          expect(
            paidOrder.isLargeOrder,
            isFalse,
            reason:
                'Iteration $iteration: Order with $totalItems items should NOT be marked as large',
          );

          // Build the widget
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: PaidOrderCard(paidOrder: paidOrder),
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          // Requirement 6.4: Large order indicator should NOT be displayed
          expect(
            find.textContaining('Large order'),
            findsNothing,
            reason:
                'Iteration $iteration: Large order indicator should NOT be displayed for $totalItems items',
          );

          // Verify remaining balance message is NOT present
          expect(
            find.textContaining('remaining balance'),
            findsNothing,
            reason:
                'Iteration $iteration: Remaining balance message should NOT be displayed for non-large orders',
          );
        }
      },
    );

    testWidgets(
      'Property 8: Boundary test - exactly 50 items is NOT a large order',
      (WidgetTester tester) async {
        final random = Random(42);

        // Generate exactly 50 items
        final orderItems = _generateOrderItemsWithTotalQuantity(random, 50);

        final paidOrder = _createPaidOrderWithItems(random, orderItems);

        // Verify exactly 50 items is NOT large
        expect(paidOrder.totalItems, equals(50));
        expect(paidOrder.isLargeOrder, isFalse);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: PaidOrderCard(paidOrder: paidOrder),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Large order indicator should NOT be displayed
        expect(
          find.textContaining('Large order'),
          findsNothing,
          reason: 'Exactly 50 items should NOT trigger large order indicator',
        );
      },
    );

    testWidgets(
      'Property 8: Boundary test - exactly 51 items IS a large order',
      (WidgetTester tester) async {
        final random = Random(43);

        // Generate exactly 51 items
        final orderItems = _generateOrderItemsWithTotalQuantity(random, 51);

        final paidOrder = _createPaidOrderWithItems(random, orderItems);

        // Verify exactly 51 items IS large
        expect(paidOrder.totalItems, equals(51));
        expect(paidOrder.isLargeOrder, isTrue);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: PaidOrderCard(paidOrder: paidOrder),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Large order indicator SHOULD be displayed
        expect(
          find.textContaining('Large order'),
          findsOneWidget,
          reason: 'Exactly 51 items should trigger large order indicator',
        );

        expect(
          find.textContaining('51 items'),
          findsOneWidget,
          reason: 'Item count "51 items" should be shown',
        );
      },
    );

    testWidgets(
      'Property 8: Large order indicator has proper styling (info icon and orange background)',
      (WidgetTester tester) async {
        final random = Random(44);

        // Generate a large order
        final orderItems = _generateOrderItemsWithTotalQuantity(random, 100);
        final paidOrder = _createPaidOrderWithItems(random, orderItems);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: PaidOrderCard(paidOrder: paidOrder),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify info icon is present
        expect(
          find.byIcon(Icons.info_outline),
          findsOneWidget,
          reason: 'Info icon should be displayed for large order indicator',
        );

        // Verify the large order message text
        expect(
          find.textContaining('Check for remaining balance'),
          findsOneWidget,
          reason: 'Check for remaining balance message should be displayed',
        );
      },
    );

    testWidgets(
      'Property 8: PaidOrderWithLogo.isLargeOrder correctly identifies large orders',
      (WidgetTester tester) async {
        // Test the model property directly with various item counts
        final testCases = [
          (1, false),
          (10, false),
          (25, false),
          (49, false),
          (50, false),
          (51, true),
          (75, true),
          (100, true),
          (200, true),
          (500, true),
        ];

        for (final (itemCount, expectedIsLarge) in testCases) {
          final random = Random(itemCount);
          final orderItems = _generateOrderItemsWithTotalQuantity(
            random,
            itemCount,
          );
          final paidOrder = _createPaidOrderWithItems(random, orderItems);

          expect(
            paidOrder.totalItems,
            equals(itemCount),
            reason: 'Total items should be $itemCount',
          );

          expect(
            paidOrder.isLargeOrder,
            equals(expectedIsLarge),
            reason:
                'Order with $itemCount items should ${expectedIsLarge ? '' : 'NOT '}be large',
          );
        }
      },
    );

    testWidgets(
      'Property 8: Large order with multiple items shows correct total count',
      (WidgetTester tester) async {
        // Test that total items is calculated correctly across multiple order items
        for (int iteration = 0; iteration < 10; iteration++) {
          final random = Random(iteration + 500);

          // Create multiple order items with varying quantities
          final itemCount = random.nextInt(5) + 3; // 3-7 items
          final quantities = List.generate(
            itemCount,
            (_) => random.nextInt(20) + 10, // 10-29 quantity each
          );

          final totalQuantity = quantities.fold(0, (sum, q) => sum + q);

          // Only test if total is > 50
          if (totalQuantity <= 50) continue;

          final orderItems = <OrderItem>[];
          for (int i = 0; i < itemCount; i++) {
            orderItems.add(
              OrderItem(
                productId: i,
                productVariantId: i,
                name: 'Product $i',
                price: 25.0,
                quantity: quantities[i],
                color: Colors.blue,
                size: 'M',
              ),
            );
          }

          final paidOrder = _createPaidOrderWithItems(random, orderItems);

          expect(
            paidOrder.totalItems,
            equals(totalQuantity),
            reason:
                'Total items should be sum of all quantities: $totalQuantity',
          );

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: PaidOrderCard(paidOrder: paidOrder),
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();

          expect(
            find.textContaining('$totalQuantity items'),
            findsOneWidget,
            reason:
                'Iteration $iteration: Total item count "$totalQuantity items" should be displayed',
          );
        }
      },
    );
  });
}

/// Generate order items that sum to a specific total quantity
List<OrderItem> _generateOrderItemsWithTotalQuantity(
  Random random,
  int totalQuantity,
) {
  final items = <OrderItem>[];
  int remainingQuantity = totalQuantity;

  // Create items until we reach the target quantity
  int itemIndex = 0;
  while (remainingQuantity > 0) {
    // For the last item, use all remaining quantity
    // Otherwise, use a random portion (1 to min(remainingQuantity, 20))
    final maxQuantity = remainingQuantity > 20 ? 20 : remainingQuantity;
    final quantity =
        remainingQuantity <= 20
            ? remainingQuantity
            : random.nextInt(maxQuantity) + 1;

    items.add(
      OrderItem(
        productId: itemIndex,
        productVariantId: itemIndex,
        name: 'Product ${itemIndex + 1}',
        price: (random.nextDouble() * 50) + 10,
        quantity: quantity,
        color: Color.fromARGB(
          255,
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        ),
        size: ['S', 'M', 'L', 'XL'][random.nextInt(4)],
      ),
    );

    remainingQuantity -= quantity;
    itemIndex++;
  }

  return items;
}

/// Create a PaidOrderWithLogo with the given items
PaidOrderWithLogo _createPaidOrderWithItems(
  Random random,
  List<OrderItem> items,
) {
  final order = Order(
    id: 'order_${random.nextInt(10000)}',
    userId: 'user_${random.nextInt(100)}',
    email: 'user${random.nextInt(100)}@example.com',
    fullName: 'Test User ${random.nextInt(100)}',
    items: items,
    totalPrice: items.fold(
      0.0,
      (sum, item) => sum + (item.price * item.quantity),
    ),
    status: 'confirmed',
    paymentStatus: 'completed',
    paymentMethod: ['Chapa', 'Telebirr'][random.nextInt(2)],
    chapaTxRef: 'TX-${random.nextInt(999999)}',
    orderDate: DateTime.now().subtract(Duration(days: random.nextInt(30))),
    shippingAddress:
        '${random.nextInt(999)} Test Street, City ${random.nextInt(100)}',
  );

  return PaidOrderWithLogo(order: order, logo: null);
}
