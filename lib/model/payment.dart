class Payment {
  final int id;
  final String userId;
  final String orderId;
  final double amount;
  final String orderNumber;
  final String status;
  final String chapaTxRef;
  final DateTime createdAt;
  final String? paymentMethod;

  Payment({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.amount,
    required this.orderNumber,
    required this.status,
    required this.chapaTxRef,
    required this.createdAt,
    this.paymentMethod,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      orderId: json['order_id'].toString(),
      amount: (json['amount'] as num).toDouble(),
      orderNumber: json['order_number'] as String,
      status: json['status'] as String,
      chapaTxRef: json['chapa_tx_ref'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      paymentMethod: json['payment_method'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'order_id': orderId,
      'amount': amount,
      'order_number': orderNumber,
      'status': status,
      'chapa_tx_ref': chapaTxRef,
      'created_at': createdAt.toIso8601String(),
      'payment_method': paymentMethod,
    };
  }

  Payment copyWith({
    int? id,
    String? userId,
    String? orderId,
    double? amount,
    String? orderNumber,
    String? status,
    String? chapaTxRef,
    DateTime? createdAt,
    String? paymentMethod,
  }) {
    return Payment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      orderNumber: orderNumber ?? this.orderNumber,
      status: status ?? this.status,
      chapaTxRef: chapaTxRef ?? this.chapaTxRef,
      createdAt: createdAt ?? this.createdAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}
