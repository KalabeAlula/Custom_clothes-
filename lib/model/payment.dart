class Payment {
  final int id;
  final String userId;
  final String orderId;
  final double amount;
  final String orderNumber;
  final String status;
  final String? chapaTxRef;
  final String? teleBirrTxRef;
  final DateTime createdAt;
  final String? paymentMethod;

  Payment({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.amount,
    required this.orderNumber,
    required this.status,
    this.chapaTxRef,
    this.teleBirrTxRef,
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
      chapaTxRef: json['chapa_tx_ref'] as String?,
      teleBirrTxRef: json['tele_birr_tx_ref'] as String?,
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
      'tele_birr_tx_ref': teleBirrTxRef,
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
    String? teleBirrTxRef,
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
      teleBirrTxRef: teleBirrTxRef ?? this.teleBirrTxRef,
      createdAt: createdAt ?? this.createdAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}
