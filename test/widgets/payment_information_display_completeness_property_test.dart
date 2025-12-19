import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_order_card.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 7: Payment Information Display Completeness**
/// **Validates: Requirements 6.1, 6.2, 6.3**
///
/// Property: For any paid order displayed in the admin panel, the display
/// SHALL include: total price, payment method, and transaction reference.

void main() {
  group('Payment Information Display Completeness Property Tests', () {
    testWidgets('Property 7: All payment information fields are displayed', (
      WidgetTester tester,
    ) async {
      // Property-based test with multiple iterations
      for (int iteration = 0; iteration < 20; iteration++) {
        final random = Random(iteration);

        // Generate random payment data
        final paymentData = _generateRandomPaymentData(random);

        // Create a paid order with the payment data
        final paidOrder = _createPaidOrderWithPaymentData(random, paymentData);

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

        // Requirement 6.1: Total price is displayed
        final totalPrice = paymentData['totalPrice'] as double;
        expect(
          find.text('\$${totalPrice.toStringAsFixed(2)}'),
          findsWidgets,
          reason:
              'Iteration $iteration: Total price "\$${totalPrice.toStringAsFixed(2)}" should be displayed',
        );

        // Requirement 6.2: Payment method is displayed
        final paymentMethod = paymentData['paymentMethod'] as String;
        expect(
          find.text(paymentMethod),
          findsWidgets,
          reason:
              'Iteration $iteration: Payment method "$paymentMethod" should be displayed',
        );

        // Requirement 6.3: Transaction reference is displayed
        final txRef = paymentData['txRef'] as String;
        expect(
          find.text(txRef),
          findsWidgets,
          reason:
              'Iteration $iteration: Transaction reference "$txRef" should be displayed',
        );
      }
    });

    testWidgets('Property 7: Payment summary section has proper labels', (
      WidgetTester tester,
    ) async {
      final random = Random(42);
      final paymentData = _generateRandomPaymentData(random);
      final paidOrder = _createPaidOrderWithPaymentData(random, paymentData);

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

      // Verify section header
      expect(
        find.text('Payment Summary'),
        findsOneWidget,
        reason: 'Payment Summary header should be displayed',
      );

      // Verify labels are present
      expect(
        find.text('Total'),
        findsOneWidget,
        reason: 'Total label should be displayed',
      );

      expect(
        find.text('Method'),
        findsOneWidget,
        reason: 'Method label should be displayed',
      );

      expect(
        find.text('Tx Ref'),
        findsOneWidget,
        reason: 'Tx Ref label should be displayed',
      );
    });

    testWidgets('Property 7: Chapa payment method is displayed correctly', (
      WidgetTester tester,
    ) async {
      // Test Chapa payment method specifically
      for (int iteration = 0; iteration < 10; iteration++) {
        final random = Random(iteration + 200);
        final txRef =
            'CHAPA-${random.nextInt(999999).toString().padLeft(6, '0')}';

        final order = Order(
          id: 'order_${random.nextInt(10000)}',
          userId: 'user_1',
          email: 'test@example.com',
          fullName: 'Test User',
          items: _generateRandomOrderItems(random, 2),
          totalPrice: 100.0 + random.nextDouble() * 500,
          status: 'confirmed',
          paymentStatus: 'completed',
          paymentMethod: 'Chapa',
          chapaTxRef: txRef,
          orderDate: DateTime.now(),
          shippingAddress: '123 Test St',
        );

        final paidOrder = PaidOrderWithLogo(order: order, logo: null);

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

        // Verify Chapa is displayed
        expect(
          find.text('Chapa'),
          findsWidgets,
          reason:
              'Iteration $iteration: Chapa payment method should be displayed',
        );

        // Verify transaction reference
        expect(
          find.text(txRef),
          findsWidgets,
          reason:
              'Iteration $iteration: Chapa tx ref "$txRef" should be displayed',
        );
      }
    });

    testWidgets('Property 7: Telebirr payment method is displayed correctly', (
      WidgetTester tester,
    ) async {
      // Test Telebirr payment method specifically
      for (int iteration = 0; iteration < 10; iteration++) {
        final random = Random(iteration + 300);
        final txRef = 'TB-${random.nextInt(999999).toString().padLeft(6, '0')}';

        final order = Order(
          id: 'order_${random.nextInt(10000)}',
          userId: 'user_1',
          email: 'test@example.com',
          fullName: 'Test User',
          items: _generateRandomOrderItems(random, 2),
          totalPrice: 100.0 + random.nextDouble() * 500,
          status: 'confirmed',
          paymentStatus: 'completed',
          paymentMethod: 'Telebirr',
          teleBirrTxRef: txRef,
          orderDate: DateTime.now(),
          shippingAddress: '123 Test St',
        );

        final paidOrder = PaidOrderWithLogo(order: order, logo: null);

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

        // Verify Telebirr is displayed
        expect(
          find.text('Telebirr'),
          findsWidgets,
          reason:
              'Iteration $iteration: Telebirr payment method should be displayed',
        );

        // Verify transaction reference
        expect(
          find.text(txRef),
          findsWidgets,
          reason:
              'Iteration $iteration: Telebirr tx ref "$txRef" should be displayed',
        );
      }
    });

    testWidgets('Property 7: Missing transaction reference shows N/A', (
      WidgetTester tester,
    ) async {
      // Test edge case: order with no transaction reference
      final order = Order(
        id: 'order_test',
        userId: 'user_1',
        email: 'test@example.com',
        fullName: 'Test User',
        items: [],
        totalPrice: 100.0,
        status: 'confirmed',
        paymentStatus: 'completed',
        paymentMethod: 'Chapa',
        chapaTxRef: null,
        teleBirrTxRef: null,
        orderDate: DateTime.now(),
        shippingAddress: '123 Test St',
      );

      final paidOrder = PaidOrderWithLogo(order: order, logo: null);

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

      // Verify N/A is shown for missing transaction reference
      expect(
        find.text('N/A'),
        findsWidgets,
        reason: 'Missing transaction reference should show "N/A"',
      );
    });

    testWidgets(
      'Property 7: Various total price formats are displayed correctly',
      (WidgetTester tester) async {
        // Test various price formats
        final prices = [0.01, 1.00, 99.99, 100.00, 1234.56, 9999.99];

        for (final price in prices) {
          final order = Order(
            id: 'order_test',
            userId: 'user_1',
            email: 'test@example.com',
            fullName: 'Test User',
            items: [],
            totalPrice: price,
            status: 'confirmed',
            paymentStatus: 'completed',
            paymentMethod: 'Chapa',
            chapaTxRef: 'TX-123456',
            orderDate: DateTime.now(),
            shippingAddress: '123 Test St',
          );

          final paidOrder = PaidOrderWithLogo(order: order, logo: null);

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
            find.text('\$${price.toStringAsFixed(2)}'),
            findsOneWidget,
            reason:
                'Price "\$${price.toStringAsFixed(2)}" should be displayed correctly',
          );
        }
      },
    );
  });
}

/// Generate random payment data for testing
Map<String, dynamic> _generateRandomPaymentData(Random random) {
  final paymentMethods = ['Chapa', 'Telebirr'];
  final paymentMethod = paymentMethods[random.nextInt(paymentMethods.length)];

  String txRef;
  if (paymentMethod == 'Chapa') {
    txRef = 'CHAPA-${random.nextInt(999999).toString().padLeft(6, '0')}';
  } else {
    txRef = 'TB-${random.nextInt(999999).toString().padLeft(6, '0')}';
  }

  final totalPrice = (random.nextDouble() * 1000) + 10;

  return {
    'paymentMethod': paymentMethod,
    'txRef': txRef,
    'totalPrice': totalPrice,
  };
}

/// Generate random order items for testing
List<OrderItem> _generateRandomOrderItems(Random random, int count) {
  final items = <OrderItem>[];
  for (int i = 0; i < count; i++) {
    items.add(
      OrderItem(
        productId: random.nextInt(1000),
        productVariantId: random.nextInt(5000),
        name: 'Product ${random.nextInt(100)}',
        price: (random.nextDouble() * 100) + 10,
        quantity: random.nextInt(5) + 1,
        color: Color.fromARGB(
          255,
          random.nextInt(256),
          random.nextInt(256),
          random.nextInt(256),
        ),
        size: ['S', 'M', 'L', 'XL'][random.nextInt(4)],
      ),
    );
  }
  return items;
}

/// Create a PaidOrderWithLogo with the given payment data
PaidOrderWithLogo _createPaidOrderWithPaymentData(
  Random random,
  Map<String, dynamic> paymentData,
) {
  final paymentMethod = paymentData['paymentMethod'] as String;
  final txRef = paymentData['txRef'] as String;
  final totalPrice = paymentData['totalPrice'] as double;

  final order = Order(
    id: 'order_${random.nextInt(10000)}',
    userId: 'user_${random.nextInt(100)}',
    email: 'user${random.nextInt(100)}@example.com',
    fullName: 'Test User ${random.nextInt(100)}',
    items: _generateRandomOrderItems(random, random.nextInt(5) + 1),
    totalPrice: totalPrice,
    status: 'confirmed',
    paymentStatus: 'completed',
    paymentMethod: paymentMethod,
    chapaTxRef: paymentMethod == 'Chapa' ? txRef : null,
    teleBirrTxRef: paymentMethod == 'Telebirr' ? txRef : null,
    orderDate: DateTime.now().subtract(Duration(days: random.nextInt(30))),
    shippingAddress:
        '${random.nextInt(999)} Test Street, City ${random.nextInt(100)}',
  );

  return PaidOrderWithLogo(order: order, logo: null);
}
