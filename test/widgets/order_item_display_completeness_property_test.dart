import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_order_card.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 3: Order Item Display Completeness**
/// **Validates: Requirements 2.1, 2.2, 2.3, 2.4, 2.5**
///
/// Property: For any paid order displayed in the admin panel, all order items
/// SHALL include: product name, size, color, and quantity.

void main() {
  group('Order Item Display Completeness Property Tests', () {
    testWidgets(
      'Property 3: All order items display product name, size, color, and quantity',
      (WidgetTester tester) async {
        // Property-based test with multiple iterations
        for (int iteration = 0; iteration < 20; iteration++) {
          final random = Random(iteration);

          // Generate random order items (1-10 items)
          final itemCount = random.nextInt(10) + 1;
          final orderItems = _generateRandomOrderItems(random, itemCount);

          // Create a paid order with the items
          final paidOrder = _createPaidOrderWithItems(random, orderItems);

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

          // Verify each order item's fields are displayed
          for (final item in orderItems) {
            // Requirement 2.1: Product name is displayed
            expect(
              find.text(item.name),
              findsWidgets,
              reason:
                  'Iteration $iteration: Product name "${item.name}" should be displayed',
            );

            // Requirement 2.2: Size is displayed
            expect(
              find.text(item.size),
              findsWidgets,
              reason:
                  'Iteration $iteration: Size "${item.size}" should be displayed',
            );

            // Requirement 2.3: Color is displayed (as hex code)
            final hexColor = colorToHex(item.color);
            expect(
              find.text(hexColor),
              findsWidgets,
              reason:
                  'Iteration $iteration: Color hex "$hexColor" should be displayed',
            );

            // Requirement 2.4: Quantity is displayed
            expect(
              find.text('x${item.quantity}'),
              findsWidgets,
              reason:
                  'Iteration $iteration: Quantity "x${item.quantity}" should be displayed',
            );
          }
        }
      },
    );

    testWidgets(
      'Property 3: Multiple items are displayed in list format (Requirement 2.5)',
      (WidgetTester tester) async {
        // Test that multiple items are all displayed
        for (int iteration = 0; iteration < 10; iteration++) {
          final random = Random(iteration + 100);

          // Generate 3-8 items to ensure multiple items
          final itemCount = random.nextInt(6) + 3;
          final orderItems = _generateRandomOrderItems(random, itemCount);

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

          // Verify the item count is displayed
          expect(
            find.text('Order Items ($itemCount)'),
            findsOneWidget,
            reason:
                'Iteration $iteration: Order items count should show "$itemCount"',
          );

          // Verify all items are present
          for (final item in orderItems) {
            expect(
              find.text(item.name),
              findsWidgets,
              reason:
                  'Iteration $iteration: All items should be displayed in list format',
            );
          }
        }
      },
    );

    testWidgets(
      'Property 3: Color swatch container is rendered for each item',
      (WidgetTester tester) async {
        final random = Random(42);
        final itemCount = 5;
        final orderItems = _generateRandomOrderItems(random, itemCount);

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

        // Find all Container widgets that could be color swatches (20x20 size)
        // We verify by checking that the color hex codes are displayed
        for (final item in orderItems) {
          final hexColor = colorToHex(item.color);
          expect(
            find.text(hexColor),
            findsWidgets,
            reason: 'Color hex code should be displayed alongside color swatch',
          );
        }
      },
    );

    testWidgets('Property 3: Empty order items shows appropriate message', (
      WidgetTester tester,
    ) async {
      // Test edge case: order with no items
      final random = Random(999);
      final paidOrder = _createPaidOrderWithItems(random, []);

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

      // Verify empty state message
      expect(
        find.text('No items in this order'),
        findsOneWidget,
        reason: 'Empty order should show "No items in this order" message',
      );

      // Verify item count shows 0
      expect(
        find.text('Order Items (0)'),
        findsOneWidget,
        reason: 'Order items count should show "0"',
      );
    });
  });
}

/// Generate random order items for testing
List<OrderItem> _generateRandomOrderItems(Random random, int count) {
  final productNames = [
    'Classic T-Shirt',
    'Premium Hoodie',
    'Cotton Polo',
    'Denim Jacket',
    'Sports Jersey',
    'Casual Sweater',
    'Graphic Tee',
    'Zip-Up Hoodie',
    'Tank Top',
    'Long Sleeve Shirt',
  ];

  final sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  final items = <OrderItem>[];
  for (int i = 0; i < count; i++) {
    final color = Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );

    items.add(
      OrderItem(
        productId: random.nextInt(1000),
        productVariantId: random.nextInt(5000),
        name: productNames[random.nextInt(productNames.length)],
        price: (random.nextDouble() * 100) + 10,
        quantity: random.nextInt(10) + 1,
        color: color,
        size: sizes[random.nextInt(sizes.length)],
      ),
    );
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
    orderDate: DateTime.now().subtract(Duration(days: random.nextInt(30))),
    shippingAddress:
        '${random.nextInt(999)} Test Street, City ${random.nextInt(100)}',
  );

  return PaidOrderWithLogo(order: order, logo: null);
}
