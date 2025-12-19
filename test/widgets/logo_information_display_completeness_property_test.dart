import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_order_card.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 4: Logo Information Display Completeness**
/// **Validates: Requirements 3.1, 3.2, 3.3**
///
/// Property: For any paid order with an associated custom logo, the display
/// SHALL include: logo thumbnail URL, position coordinates (x, y), and
/// dimensions (width, height).

void main() {
  group('Logo Information Display Completeness Property Tests', () {
    testWidgets(
      'Property 4: Orders with logos display thumbnail, position, and dimensions',
      (WidgetTester tester) async {
        // Property-based test with multiple iterations (100+ as per design)
        for (int iteration = 0; iteration < 100; iteration++) {
          final random = Random(iteration);

          // Generate a random logo with position and dimensions
          final logo = _generateRandomLogo(random);

          // Create a paid order with the logo
          final paidOrder = _createPaidOrderWithLogo(random, logo);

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

          // Requirement 3.1: Logo thumbnail is displayed (via Image.network)
          // We verify by checking that the logo section exists and shows details
          expect(
            find.text('Custom Logo'),
            findsOneWidget,
            reason:
                'Iteration $iteration: Custom Logo section should be displayed',
          );

          // Requirement 3.2: Position coordinates are displayed
          final expectedPosition = paidOrder.logoPositionDisplay;
          expect(
            find.text(expectedPosition),
            findsOneWidget,
            reason:
                'Iteration $iteration: Position "$expectedPosition" should be displayed',
          );

          // Requirement 3.3: Dimensions are displayed
          final expectedDimensions = paidOrder.logoDimensionsDisplay;
          expect(
            find.text(expectedDimensions),
            findsOneWidget,
            reason:
                'Iteration $iteration: Dimensions "$expectedDimensions" should be displayed',
          );

          // Verify file name is displayed
          expect(
            find.text(logo.fileName),
            findsOneWidget,
            reason:
                'Iteration $iteration: File name "${logo.fileName}" should be displayed',
          );

          // Verify "No custom logo" indicator is NOT shown
          expect(
            find.text('No custom logo'),
            findsNothing,
            reason:
                'Iteration $iteration: "No custom logo" should NOT be displayed when logo exists',
          );
        }
      },
    );

    testWidgets('Property 4: Logo position display format is correct', (
      WidgetTester tester,
    ) async {
      for (int iteration = 0; iteration < 50; iteration++) {
        final random = Random(iteration + 200);

        // Generate logo with specific position values
        final posX = random.nextDouble() * 500;
        final posY = random.nextDouble() * 500;

        final logo = CustomLogo(
          id: 'logo_$iteration',
          userId: 'user_$iteration',
          orderId: 'order_$iteration',
          fileName: 'test_logo_$iteration.png',
          publicUrl: 'https://example.com/logos/test_$iteration.png',
          isPaid: true,
          createdAt: DateTime.now(),
          positionX: posX,
          positionY: posY,
          width: 100,
          height: 100,
        );

        final paidOrder = _createPaidOrderWithLogo(random, logo);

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

        // Verify position format: "X: {x}, Y: {y}"
        final expectedPosition =
            'X: ${posX.toStringAsFixed(1)}, Y: ${posY.toStringAsFixed(1)}';
        expect(
          find.text(expectedPosition),
          findsOneWidget,
          reason:
              'Iteration $iteration: Position should be formatted as "$expectedPosition"',
        );
      }
    });

    testWidgets('Property 4: Logo dimensions display format is correct', (
      WidgetTester tester,
    ) async {
      for (int iteration = 0; iteration < 50; iteration++) {
        final random = Random(iteration + 300);

        // Generate logo with specific dimension values
        final width = (random.nextDouble() * 300) + 50;
        final height = (random.nextDouble() * 300) + 50;

        final logo = CustomLogo(
          id: 'logo_$iteration',
          userId: 'user_$iteration',
          orderId: 'order_$iteration',
          fileName: 'test_logo_$iteration.png',
          publicUrl: 'https://example.com/logos/test_$iteration.png',
          isPaid: true,
          createdAt: DateTime.now(),
          positionX: 100,
          positionY: 100,
          width: width,
          height: height,
        );

        final paidOrder = _createPaidOrderWithLogo(random, logo);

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

        // Verify dimensions format: "{width}x{height}"
        final expectedDimensions =
            '${width.toStringAsFixed(0)}x${height.toStringAsFixed(0)}';
        expect(
          find.text(expectedDimensions),
          findsOneWidget,
          reason:
              'Iteration $iteration: Dimensions should be formatted as "$expectedDimensions"',
        );
      }
    });

    testWidgets('Property 4: Logo with null position values displays N/A', (
      WidgetTester tester,
    ) async {
      // Test edge case: logo with null position values
      final logo = CustomLogo(
        id: 'logo_null_pos',
        userId: 'user_1',
        orderId: 'order_1',
        fileName: 'test_logo.png',
        publicUrl: 'https://example.com/logos/test.png',
        isPaid: true,
        createdAt: DateTime.now(),
        positionX: null,
        positionY: null,
        width: 100,
        height: 100,
      );

      final paidOrder = _createPaidOrderWithLogo(Random(1), logo);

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

      // Position should show N/A for null values
      expect(
        find.text('X: N/A, Y: N/A'),
        findsOneWidget,
        reason: 'Null position values should display as "X: N/A, Y: N/A"',
      );
    });

    testWidgets('Property 4: Logo with null dimension values displays N/A', (
      WidgetTester tester,
    ) async {
      // Test edge case: logo with null dimension values
      final logo = CustomLogo(
        id: 'logo_null_dim',
        userId: 'user_1',
        orderId: 'order_1',
        fileName: 'test_logo.png',
        publicUrl: 'https://example.com/logos/test.png',
        isPaid: true,
        createdAt: DateTime.now(),
        positionX: 100,
        positionY: 100,
        width: null,
        height: null,
      );

      final paidOrder = _createPaidOrderWithLogo(Random(1), logo);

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

      // Dimensions should show N/A for null values
      expect(
        find.text('N/AxN/A'),
        findsOneWidget,
        reason: 'Null dimension values should display as "N/AxN/A"',
      );
    });
  });
}

/// Generate a random CustomLogo for testing
CustomLogo _generateRandomLogo(Random random) {
  final fileNames = [
    'company_logo.png',
    'brand_image.jpg',
    'custom_design.png',
    'team_logo.svg',
    'event_badge.png',
    'product_mark.jpg',
  ];

  return CustomLogo(
    id: 'logo_${random.nextInt(10000)}',
    userId: 'user_${random.nextInt(100)}',
    orderId: 'order_${random.nextInt(10000)}',
    fileName: fileNames[random.nextInt(fileNames.length)],
    publicUrl: 'https://example.com/logos/logo_${random.nextInt(10000)}.png',
    isPaid: true,
    createdAt: DateTime.now().subtract(Duration(days: random.nextInt(30))),
    positionX: random.nextDouble() * 500,
    positionY: random.nextDouble() * 500,
    width: (random.nextDouble() * 200) + 50,
    height: (random.nextDouble() * 200) + 50,
  );
}

/// Create a PaidOrderWithLogo with the given logo
PaidOrderWithLogo _createPaidOrderWithLogo(Random random, CustomLogo logo) {
  final orderItems = [
    OrderItem(
      productId: random.nextInt(1000),
      productVariantId: random.nextInt(5000),
      name: 'Test Product',
      price: 29.99,
      quantity: random.nextInt(5) + 1,
      color: Colors.blue,
      size: 'M',
    ),
  ];

  final order = Order(
    id: logo.orderId ?? 'order_${random.nextInt(10000)}',
    userId: logo.userId,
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

  return PaidOrderWithLogo(order: order, logo: logo);
}
