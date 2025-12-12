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
  final DateTime? updatedAt;
  final String? paymentMethod;
  final Map<String, dynamic>? metadata;
  final int retryCount;
  final DateTime? lastRetryAt;
  final String? failureReason;
  final bool isVerified;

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
    this.updatedAt,
    this.paymentMethod,
    this.metadata,
    this.retryCount = 0,
    this.lastRetryAt,
    this.failureReason,
    this.isVerified = false,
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
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : null,
      paymentMethod: json['payment_method'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
      retryCount: json['retry_count'] as int? ?? 0,
      lastRetryAt:
          json['last_retry_at'] != null
              ? DateTime.parse(json['last_retry_at'] as String)
              : null,
      failureReason: json['failure_reason'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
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
      'updated_at': updatedAt?.toIso8601String(),
      'payment_method': paymentMethod,
      'metadata': metadata,
      'retry_count': retryCount,
      'last_retry_at': lastRetryAt?.toIso8601String(),
      'failure_reason': failureReason,
      'is_verified': isVerified,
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
    DateTime? updatedAt,
    String? paymentMethod,
    Map<String, dynamic>? metadata,
    int? retryCount,
    DateTime? lastRetryAt,
    String? failureReason,
    bool? isVerified,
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
      updatedAt: updatedAt ?? this.updatedAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      metadata: metadata ?? this.metadata,
      retryCount: retryCount ?? this.retryCount,
      lastRetryAt: lastRetryAt ?? this.lastRetryAt,
      failureReason: failureReason ?? this.failureReason,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}
