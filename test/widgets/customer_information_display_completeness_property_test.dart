import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_order_card.dart';
import 'dart:math';

/// **Feature: admin-paid-orders-with-logos, Property 6: Customer Information Display Completeness**
/// **Validates: Requirements 4.1, 4.2, 4.3, 4.4**
///
/// Property: For any paid order displayed in the admin panel, the display
/// SHALL include: customer full name, email, shipping address, and order date.

void main() {
  group('Customer Information Display Completeness Property Tests', () {
    testWidgets('Property 6: All customer information fields are displayed', (
      WidgetTester tester,
    ) async {
      // Property-based test with multiple iterations
      for (int iteration = 0; iteration < 20; iteration++) {
        final random = Random(iteration);

        // Generate random customer data
        final customerData = _generateRandomCustomerData(random);

        // Create a paid order with the customer data
        final paidOrder = _createPaidOrderWithCustomerData(
          random,
          customerData,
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

        // Requirement 4.1: Customer full name is displayed
        expect(
          find.text(customerData['fullName']!),
          findsWidgets,
          reason:
              'Iteration $iteration: Customer name "${customerData['fullName']}" should be displayed',
        );

        // Requirement 4.2: Customer email is displayed
        expect(
          find.text(customerData['email']!),
          findsWidgets,
          reason:
              'Iteration $iteration: Customer email "${customerData['email']}" should be displayed',
        );

        // Requirement 4.3: Shipping address is displayed
        expect(
          find.text(customerData['shippingAddress']!),
          findsWidgets,
          reason:
              'Iteration $iteration: Shipping address "${customerData['shippingAddress']}" should be displayed',
        );

        // Requirement 4.4: Order date is displayed (verify date format)
        // The date is formatted as "MMM dd, yyyy HH:mm"
        final orderDate = DateTime.parse(customerData['orderDate']!);
        final formattedDate = _formatDate(orderDate);
        expect(
          find.text(formattedDate),
          findsWidgets,
          reason:
              'Iteration $iteration: Order date "$formattedDate" should be displayed',
        );
      }
    });

    testWidgets('Property 6: Customer info section has proper labels', (
      WidgetTester tester,
    ) async {
      final random = Random(42);
      final customerData = _generateRandomCustomerData(random);
      final paidOrder = _createPaidOrderWithCustomerData(random, customerData);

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

      // Verify labels are present
      expect(
        find.text('Customer: '),
        findsOneWidget,
        reason: 'Customer label should be displayed',
      );

      expect(
        find.text('Email: '),
        findsOneWidget,
        reason: 'Email label should be displayed',
      );

      expect(
        find.text('Address: '),
        findsOneWidget,
        reason: 'Address label should be displayed',
      );

      expect(
        find.text('Order Date: '),
        findsOneWidget,
        reason: 'Order Date label should be displayed',
      );
    });

    testWidgets('Property 6: Missing shipping address shows fallback message', (
      WidgetTester tester,
    ) async {
      // Test edge case: order with no shipping address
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
        orderDate: DateTime.now(),
        shippingAddress: null, // No shipping address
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

      // Verify fallback message is shown
      expect(
        find.text('No address provided'),
        findsOneWidget,
        reason: 'Missing address should show "No address provided" message',
      );
    });

    testWidgets('Property 6: Missing order date shows N/A', (
      WidgetTester tester,
    ) async {
      // Test edge case: order with no date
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
        orderDate: null, // No order date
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

      // Verify N/A is shown for missing date
      expect(
        find.text('N/A'),
        findsWidgets,
        reason: 'Missing order date should show "N/A"',
      );
    });

    testWidgets('Property 6: Various email formats are displayed correctly', (
      WidgetTester tester,
    ) async {
      // Test various email formats
      final emailFormats = [
        'simple@example.com',
        'user.name@domain.co.uk',
        'user+tag@example.org',
        'firstname.lastname@company.com',
        'test123@test-domain.net',
      ];

      for (final email in emailFormats) {
        final order = Order(
          id: 'order_test',
          userId: 'user_1',
          email: email,
          fullName: 'Test User',
          items: [],
          totalPrice: 100.0,
          status: 'confirmed',
          paymentStatus: 'completed',
          paymentMethod: 'Chapa',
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
          find.text(email),
          findsOneWidget,
          reason: 'Email "$email" should be displayed correctly',
        );
      }
    });
  });
}

/// Generate random customer data for testing
Map<String, String> _generateRandomCustomerData(Random random) {
  final firstNames = [
    'John',
    'Jane',
    'Michael',
    'Sarah',
    'David',
    'Emily',
    'Robert',
    'Lisa',
  ];
  final lastNames = [
    'Smith',
    'Johnson',
    'Williams',
    'Brown',
    'Jones',
    'Davis',
    'Miller',
    'Wilson',
  ];
  final domains = ['example.com', 'test.org', 'mail.net', 'company.co'];
  final streets = ['Main St', 'Oak Ave', 'Park Blvd', 'Elm Road', 'Cedar Lane'];
  final cities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix'];

  final firstName = firstNames[random.nextInt(firstNames.length)];
  final lastName = lastNames[random.nextInt(lastNames.length)];
  final fullName = '$firstName $lastName';
  final email =
      '${firstName.toLowerCase()}.${lastName.toLowerCase()}@${domains[random.nextInt(domains.length)]}';
  final streetNum = random.nextInt(999) + 1;
  final street = streets[random.nextInt(streets.length)];
  final city = cities[random.nextInt(cities.length)];
  final shippingAddress = '$streetNum $street, $city';

  // Generate a random date within the last 30 days
  final orderDate = DateTime.now().subtract(
    Duration(
      days: random.nextInt(30),
      hours: random.nextInt(24),
      minutes: random.nextInt(60),
    ),
  );

  return {
    'fullName': fullName,
    'email': email,
    'shippingAddress': shippingAddress,
    'orderDate': orderDate.toIso8601String(),
  };
}

/// Create a PaidOrderWithLogo with the given customer data
PaidOrderWithLogo _createPaidOrderWithCustomerData(
  Random random,
  Map<String, String> customerData,
) {
  final order = Order(
    id: 'order_${random.nextInt(10000)}',
    userId: 'user_${random.nextInt(100)}',
    email: customerData['email']!,
    fullName: customerData['fullName']!,
    items: [
      OrderItem(
        productId: 1,
        productVariantId: 1,
        name: 'Test Product',
        price: 25.0,
        quantity: 1,
        color: Colors.blue,
        size: 'M',
      ),
    ],
    totalPrice: 25.0,
    status: 'confirmed',
    paymentStatus: 'completed',
    paymentMethod: ['Chapa', 'Telebirr'][random.nextInt(2)],
    orderDate: DateTime.parse(customerData['orderDate']!),
    shippingAddress: customerData['shippingAddress'],
  );

  return PaidOrderWithLogo(order: order, logo: null);
}

/// Format date to match the PaidOrderCard format
String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final month = months[date.month - 1];
  final day = date.day.toString().padLeft(2, '0');
  final year = date.year;
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$month $day, $year $hour:$minute';
}
