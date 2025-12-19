# Design Document: Admin Paid Orders with Logos

## Overview

This feature adds a new "Paid Orders" tab to the admin panel that displays only orders with completed payments. Each order shows the associated custom logo (if any), order items with size/color/quantity details, customer information, and payment summary. This enables administrators to efficiently manage orders ready for production.

## Architecture

The feature follows the existing admin panel architecture:

```
┌─────────────────────────────────────────────────────────────┐
│                      Admin Panel                             │
├─────────────────────────────────────────────────────────────┤
│  Products │ Edit │ Stock │ Transactions │ Colors │ Paid Orders │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌─────────────────────────────────────────────────────┐    │
│  │              Paid Orders Tab                         │    │
│  │  ┌─────────────────────────────────────────────┐    │    │
│  │  │  PaidOrdersProvider (Riverpod)              │    │    │
│  │  │  - Fetches orders with payment_status=completed │    │
│  │  │  - Fetches associated logos for each order  │    │    │
│  │  └─────────────────────────────────────────────┘    │    │
│  │                      │                               │    │
│  │                      ▼                               │    │
│  │  ┌─────────────────────────────────────────────┐    │    │
│  │  │  PaidOrderCard Widget                       │    │    │
│  │  │  - Customer info section                    │    │    │
│  │  │  - Order items list with details            │    │    │
│  │  │  - Logo preview section                     │    │    │
│  │  │  - Payment summary section                  │    │    │
│  │  └─────────────────────────────────────────────┘    │    │
│  └─────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### 1. Data Provider: `paidOrdersWithLogosProvider`

```dart
/// Fetches all paid orders with their associated custom logos
final paidOrdersWithLogosProvider = FutureProvider<List<PaidOrderWithLogo>>((ref) async {
  final orderViewModel = ref.read(orderViewModelProvider);
  final customLogoView = ref.read(customLogoViewModelProvider);

  // Get all orders with completed payment status
  final allOrders = await orderViewModel.getAllOrders();
  final paidOrders = allOrders
      .where((order) => order.paymentStatus == 'completed')
      .toList();

  // Sort by date descending (newest first)
  paidOrders.sort((a, b) => (b.orderDate ?? DateTime(1970))
      .compareTo(a.orderDate ?? DateTime(1970)));

  // Fetch logo for each order
  final ordersWithLogos = await Future.wait(
    paidOrders.map((order) async {
      final logo = await customLogoView.getLogoForOrder(order.id);
      return PaidOrderWithLogo(order: order, logo: logo);
    }),
  );

  return ordersWithLogos;
});
```

### 2. Data Model: `PaidOrderWithLogo`

```dart
/// Combines an Order with its associated CustomLogo (if any)
class PaidOrderWithLogo {
  final Order order;
  final CustomLogo? logo;

  PaidOrderWithLogo({
    required this.order,
    this.logo,
  });

  bool get hasLogo => logo != null;

  String get logoPositionDisplay => logo != null
      ? 'X: ${logo!.positionX?.toStringAsFixed(1)}, Y: ${logo!.positionY?.toStringAsFixed(1)}'
      : 'N/A';

  String get logoDimensionsDisplay => logo != null
      ? '${logo!.width?.toStringAsFixed(0)}x${logo!.height?.toStringAsFixed(0)}'
      : 'N/A';
}
```

### 3. UI Components

#### PaidOrdersTab

Main tab widget that displays the list of paid orders.

#### PaidOrderCard

Card widget displaying a single paid order with:

- Customer information header
- Order items list with size/color/quantity
- Logo preview section (if logo exists)
- Payment summary footer

#### LogoPreviewDialog

Modal dialog for viewing full-size logo image.

## Data Models

### Existing Models Used

- `Order` - from `lib/model/order.dart`
- `OrderItem` - from `lib/model/orderItem.dart`
- `CustomLogo` - from `lib/model/customLogo.dart`

### New Model

```dart
// lib/model/paid_order_with_logo.dart
class PaidOrderWithLogo {
  final Order order;
  final CustomLogo? logo;

  const PaidOrderWithLogo({
    required this.order,
    this.logo,
  });

  bool get hasLogo => logo != null;
  int get totalItems => order.items.fold(0, (sum, item) => sum + item.quantity);
  bool get isLargeOrder => totalItems > 50;
}
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: Paid Orders Filter Correctness

_For any_ list of orders returned by the paid orders provider, all orders in the list SHALL have `paymentStatus` equal to 'completed'.

**Validates: Requirements 1.1**

### Property 2: Chronological Ordering

_For any_ list of paid orders returned by the provider, the orders SHALL be sorted by `orderDate` in descending order (newest first).

**Validates: Requirements 1.3**

### Property 3: Order Item Display Completeness

_For any_ paid order displayed in the admin panel, all order items SHALL include: product name, size, color, and quantity.

**Validates: Requirements 2.1, 2.2, 2.3, 2.4, 2.5**

### Property 4: Logo Information Display Completeness

_For any_ paid order with an associated custom logo, the display SHALL include: logo thumbnail URL, position coordinates (x, y), and dimensions (width, height).

**Validates: Requirements 3.1, 3.2, 3.3**

### Property 5: No Logo Indicator

_For any_ paid order without an associated custom logo, the display SHALL show a "No custom logo" indicator.

**Validates: Requirements 3.4**

### Property 6: Customer Information Display Completeness

_For any_ paid order displayed in the admin panel, the display SHALL include: customer full name, email, shipping address, and order date.

**Validates: Requirements 4.1, 4.2, 4.3, 4.4**

### Property 7: Payment Information Display Completeness

_For any_ paid order displayed in the admin panel, the display SHALL include: total price, payment method, and transaction reference.

**Validates: Requirements 6.1, 6.2, 6.3**

### Property 8: Large Order Balance Display

_For any_ paid order where total items exceed 50, the display SHALL show the remaining balance if applicable.

**Validates: Requirements 6.4**

## Error Handling

| Error Scenario                 | Handling Strategy                                    |
| ------------------------------ | ---------------------------------------------------- |
| Failed to fetch orders         | Display error message with retry button              |
| Failed to fetch logo for order | Display order without logo, show "Logo unavailable"  |
| Logo image fails to load       | Display placeholder image with error icon            |
| Network timeout                | Show cached data if available, otherwise error state |

## Testing Strategy

### Unit Tests

- Test `PaidOrderWithLogo` model methods
- Test logo position/dimension formatting
- Test large order detection logic

### Property-Based Tests

Using `dart_check` or similar PBT library:

1. **Filter correctness property test**: Generate random orders with various payment statuses, verify only 'completed' orders pass through
2. **Sorting property test**: Generate random orders with different dates, verify descending order
3. **Display completeness tests**: Generate random order data, verify all required fields are present in output

### Widget Tests

- Test PaidOrdersTab renders correctly with mock data
- Test empty state message when no paid orders
- Test logo preview dialog opens on thumbnail click
- Test tab integration in admin panel

### Integration Tests

- Test full flow from admin panel to paid orders tab
- Test data fetching from Supabase
- Test logo image loading from storage
