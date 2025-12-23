import 'package:custom_ware_clothes/model/cartItem.dart';

/// Extra data for checkout success route
/// Contains all required parameters for displaying the checkout success page
class CheckoutSuccessExtra {
  final String txRef;
  final List<CartItem> items;
  final double total;
  final String? orderId;
  final String paymentMethod;

  const CheckoutSuccessExtra({
    required this.txRef,
    required this.items,
    required this.total,
    this.orderId,
    required this.paymentMethod,
  });

  /// Create from a Map (for backward compatibility with existing navigation)
  factory CheckoutSuccessExtra.fromMap(Map<String, dynamic> map) {
    return CheckoutSuccessExtra(
      txRef: map['txRef'] as String,
      items: map['items'] as List<CartItem>,
      total: map['total'] as double,
      orderId: map['orderId'] as String?,
      paymentMethod: map['paymentMethod'] as String,
    );
  }

  /// Convert to Map (for backward compatibility)
  Map<String, dynamic> toMap() {
    return {
      'txRef': txRef,
      'items': items,
      'total': total,
      'orderId': orderId,
      'paymentMethod': paymentMethod,
    };
  }

  @override
  String toString() {
    return 'CheckoutSuccessExtra(txRef: $txRef, items: ${items.length}, total: $total, orderId: $orderId, paymentMethod: $paymentMethod)';
  }
}

/// Extra data for order details route
/// Contains the order ID for fetching order details
class OrderDetailsExtra {
  final String orderId;

  const OrderDetailsExtra({required this.orderId});

  /// Create from a Map (for backward compatibility)
  factory OrderDetailsExtra.fromMap(Map<String, dynamic> map) {
    return OrderDetailsExtra(orderId: map['orderId'] as String);
  }

  /// Convert to Map (for backward compatibility)
  Map<String, dynamic> toMap() {
    return {'orderId': orderId};
  }

  @override
  String toString() {
    return 'OrderDetailsExtra(orderId: $orderId)';
  }
}
