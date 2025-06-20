import 'package:custom_ware_clothes/model/orderItem.dart';

class Order {
  final String id;
  final String userId;
  final String email;
  final String fullName;
  final List<OrderItem> items;
  final double totalPrice;
  final String status;
  final String paymentStatus;
  final String? chapaTxRef;
  final String? teleBirrTxRef;
  final String paymentMethod;
  final DateTime? orderDate;
  final String? shippingAddress;

  Order({
    required this.id,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    this.chapaTxRef,
    this.teleBirrTxRef,
    required this.paymentMethod,
    this.orderDate,
    this.shippingAddress,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'].toString(),
      userId: json['user_id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      items:
          json['items'] != null
              ? (json['items'] as List<dynamic>)
                  .map((item) => OrderItem.fromJson(item))
                  .toList()
              : [],
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'] as String,
      paymentStatus: json['payment_status'] as String,
      chapaTxRef: json['chapa_tx_ref'] as String?,
      teleBirrTxRef: json['tele_birr_tx_ref'] as String?,
      paymentMethod: json['payment_method'] as String? ?? 'Chapa', // Default to Chapa for backward compatibility
      orderDate:
          json['order_date'] != null
              ? DateTime.parse(json['order_date'] as String)
              : null,
      shippingAddress: json['shipping_address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'email': email,
      'full_name': fullName,
      'items': items.map((item) => item.toJson()).toList(),
      'total_price': totalPrice,
      'status': status,
      'payment_status': paymentStatus,
      'chapa_tx_ref': chapaTxRef,
      'tele_birr_tx_ref': teleBirrTxRef,
      'payment_method': paymentMethod,
      'order_date': orderDate?.toIso8601String(),
      'shipping_address': shippingAddress,
    };
  }

  Order copyWith({
    String? id,
    String? userId,
    String? email,
    String? fullName,
    List<OrderItem>? items,
    double? totalPrice,
    String? status,
    String? paymentStatus,
    String? chapaTxRef,
    String? teleBirrTxRef,
    String? paymentMethod,
    DateTime? orderDate,
    String? shippingAddress,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      items: items ?? this.items,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      chapaTxRef: chapaTxRef ?? this.chapaTxRef,
      teleBirrTxRef: teleBirrTxRef ?? this.teleBirrTxRef,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      orderDate: orderDate ?? this.orderDate,
      shippingAddress: shippingAddress ?? this.shippingAddress,
    );
  }
}
