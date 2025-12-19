import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_order_card.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 5: No Logo Indicator**
/// **Validates: Requirements 3.4**
///
/// Property: For any paid order without an associated custom logo, the display
/// SHALL show a "No custom logo" indicator.

void main() {
  group('No Logo Indicator Property Tests', () {
    testWidgets('Property 5: Orders without logos display "No custom logo" indicator', (
      WidgetTester tester,
    ) async {
      // Property-based test with multiple iterations (100+ as per design)
      for (int iteration = 0; iteration < 100; iteration++) {
        final random = Random(iteration);

        // Create a paid order WITHOUT a logo (logo = null)
        final paidOrder = _createPaidOrderWithoutLogo(random);

        // Verify the model correctly reports no logo
        expect(
          paidOrder.hasLogo,
          isFalse,
          reason:
              'Iteration $iteration: hasLogo should be false when logo is null',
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

        // Requirement 3.4: "No custom logo" indicator is displayed
        expect(
          find.text('No custom logo'),
          findsOneWidget,
          reason:
              'Iteration $iteration: "No custom logo" indicator should be displayed when order has no logo',
        );

        // Verify the Custom Logo section header is still present
        expect(
          find.text('Custom Logo'),
          findsOneWidget,
          reason:
              'Iteration $iteration: Custom Logo section should still be displayed',
        );

        // Verify position and dimensions show N/A
        expect(
          paidOrder.logoPositionDisplay,
          equals('N/A'),
          reason:
              'Iteration $iteration: logoPositionDisplay should be "N/A" when no logo',
        );

        expect(
          paidOrder.logoDimensionsDisplay,
          equals('N/A'),
          reason:
              'Iteration $iteration: logoDimensionsDisplay should be "N/A" when no logo',
        );
      }
    });

    testWidgets('Property 5: No logo indicator icon is displayed', (
      WidgetTester tester,
    ) async {
      for (int iteration = 0; iteration < 50; iteration++) {
        final random = Random(iteration + 500);
        final paidOrder = _createPaidOrderWithoutLogo(random);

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

        // Verify the "image not supported" icon is displayed
        expect(
          find.byIcon(Icons.image_not_supported),
          findsOneWidget,
          reason:
              'Iteration $iteration: Image not supported icon should be displayed when no logo',
        );
      }
    });

    testWidgets(
      'Property 5: Orders with various item counts still show no logo indicator',
      (WidgetTester tester) async {
        // Test with different numbers of order items
        for (int itemCount = 1; itemCount <= 20; itemCount++) {
          final random = Random(itemCount + 1000);
          final paidOrder = _createPaidOrderWithoutLogo(
            random,
            itemCount: itemCount,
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

          // Regardless of item count, no logo indicator should be shown
          expect(
            find.text('No custom logo'),
            findsOneWidget,
            reason:
                'Order with $itemCount items should still show "No custom logo" indicator',
          );
        }
      },
    );

    testWidgets('Property 5: No logo indicator is styled correctly', (
      WidgetTester tester,
    ) async {
      final random = Random(42);
      final paidOrder = _createPaidOrderWithoutLogo(random);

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

      // Find the "No custom logo" text widget
      final noLogoFinder = find.text('No custom logo');
      expect(noLogoFinder, findsOneWidget);

      // Verify the text is displayed (styling is handled by the widget)
      final textWidget = tester.widget<Text>(noLogoFinder);
      expect(
        textWidget.style?.fontStyle,
        equals(FontStyle.italic),
        reason: 'No logo text should be italic',
      );
    });

    testWidgets('Property 5: View Full Size button is NOT shown when no logo', (
      WidgetTester tester,
    ) async {
      for (int iteration = 0; iteration < 30; iteration++) {
        final random = Random(iteration + 2000);
        final paidOrder = _createPaidOrderWithoutLogo(random);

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

        // "View Full Size" button should NOT be present when there's no logo
        expect(
          find.text('View Full Size'),
          findsNothing,
          reason:
              'Iteration $iteration: "View Full Size" button should not be shown when no logo',
        );
      }
    });

    testWidgets('Property 5: Logo thumbnail area is NOT shown when no logo', (
      WidgetTester tester,
    ) async {
      final random = Random(3000);
      final paidOrder = _createPaidOrderWithoutLogo(random);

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

      // Position and Dimensions labels should NOT be shown when no logo
      // (they are only shown in the logo details section)
      expect(
        find.text('Position:'),
        findsNothing,
        reason: 'Position label should not be shown when no logo',
      );

      expect(
        find.text('Dimensions:'),
        findsNothing,
        reason: 'Dimensions label should not be shown when no logo',
      );

      expect(
        find.text('File:'),
        findsNothing,
        reason: 'File label should not be shown when no logo',
      );
    });
  });
}

/// Create a PaidOrderWithLogo WITHOUT a logo (logo = null)
PaidOrderWithLogo _createPaidOrderWithoutLogo(
  Random random, {
  int itemCount = 3,
}) {
  final productNames = [
    'Classic T-Shirt',
    'Premium Hoodie',
    'Cotton Polo',
    'Denim Jacket',
    'Sports Jersey',
  ];

  final sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  final orderItems = List.generate(itemCount, (index) {
    return OrderItem(
      productId: random.nextInt(1000),
      productVariantId: random.nextInt(5000),
      name: productNames[random.nextInt(productNames.length)],
      price: (random.nextDouble() * 50) + 15,
      quantity: random.nextInt(5) + 1,
      color: Color.fromARGB(
        255,
        random.nextInt(256),
        random.nextInt(256),
        random.nextInt(256),
      ),
      size: sizes[random.nextInt(sizes.length)],
    );
  });

  final order = Order(
    id: 'order_${random.nextInt(10000)}',
    userId: 'user_${random.nextInt(100)}',
    email: 'user${random.nextInt(100)}@example.com',
    fullName: 'Test User ${random.nextInt(100)}',
    items: orderItems,
    totalPrice: orderItems.fold(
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

  // Return PaidOrderWithLogo with logo = null
  return PaidOrderWithLogo(order: order, logo: null);
}
