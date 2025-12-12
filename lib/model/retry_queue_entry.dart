/// Model for retry queue entries
class RetryQueueEntry {
  final String id;
  final String operationType;
  final Map<String, dynamic> paymentData;
  final String errorMessage;
  final Map<String, dynamic>? errorDetails;
  final int retryCount;
  final int maxRetries;
  final DateTime nextRetryAt;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  RetryQueueEntry({
    required this.id,
    required this.operationType,
    required this.paymentData,
    required this.errorMessage,
    this.errorDetails,
    required this.retryCount,
    required this.maxRetries,
    required this.nextRetryAt,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RetryQueueEntry.fromJson(Map<String, dynamic> json) {
    return RetryQueueEntry(
      id: json['id'] as String,
      operationType: json['operation_type'] as String,
      paymentData: json['payment_data'] as Map<String, dynamic>,
      errorMessage: json['error_message'] as String,
      errorDetails: json['error_details'] as Map<String, dynamic>?,
      retryCount: json['retry_count'] as int,
      maxRetries: json['max_retries'] as int,
      nextRetryAt: DateTime.parse(json['next_retry_at'] as String),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'operation_type': operationType,
      'payment_data': paymentData,
      'error_message': errorMessage,
      'error_details': errorDetails,
      'retry_count': retryCount,
      'max_retries': maxRetries,
      'next_retry_at': nextRetryAt.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  RetryQueueEntry copyWith({
    String? id,
    String? operationType,
    Map<String, dynamic>? paymentData,
    String? errorMessage,
    Map<String, dynamic>? errorDetails,
    int? retryCount,
    int? maxRetries,
    DateTime? nextRetryAt,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RetryQueueEntry(
      id: id ?? this.id,
      operationType: operationType ?? this.operationType,
      paymentData: paymentData ?? this.paymentData,
      errorMessage: errorMessage ?? this.errorMessage,
      errorDetails: errorDetails ?? this.errorDetails,
      retryCount: retryCount ?? this.retryCount,
      maxRetries: maxRetries ?? this.maxRetries,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Check if this entry is ready for retry
  bool get isReadyForRetry {
    return status == 'pending' && DateTime.now().isAfter(nextRetryAt);
  }

  /// Check if this entry has exceeded max retries
  bool get hasExceededMaxRetries {
    return retryCount >= maxRetries;
  }

  /// Check if this entry is in dead letter queue
  bool get isInDeadLetterQueue {
    return status == 'failed' && hasExceededMaxRetries;
  }

  /// Get time until next retry
  Duration? get timeUntilNextRetry {
    if (status != 'pending') return null;

    final now = DateTime.now();
    if (now.isAfter(nextRetryAt)) return Duration.zero;

    return nextRetryAt.difference(now);
  }

  /// Get human-readable status description
  String get statusDescription {
    switch (status) {
      case 'pending':
        final timeUntil = timeUntilNextRetry;
        if (timeUntil == null) return 'Pending';
        if (timeUntil == Duration.zero) return 'Ready for retry';
        return 'Retry in ${_formatDuration(timeUntil)}';
      case 'processing':
        return 'Processing';
      case 'completed':
        return 'Completed';
      case 'failed':
        return 'Failed (Dead Letter)';
      default:
        return 'Unknown';
    }
  }

  /// Format duration for display
  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d ${duration.inHours % 24}h';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes}m';
    } else {
      return '${duration.inSeconds}s';
    }
  }
}

/// Enum for retry queue status
enum RetryQueueStatus {
  pending,
  processing,
  completed,
  failed;

  String get value {
    switch (this) {
      case RetryQueueStatus.pending:
        return 'pending';
      case RetryQueueStatus.processing:
        return 'processing';
      case RetryQueueStatus.completed:
        return 'completed';
      case RetryQueueStatus.failed:
        return 'failed';
    }
  }

  static RetryQueueStatus fromString(String value) {
    switch (value) {
      case 'pending':
        return RetryQueueStatus.pending;
      case 'processing':
        return RetryQueueStatus.processing;
      case 'completed':
        return RetryQueueStatus.completed;
      case 'failed':
        return RetryQueueStatus.failed;
      default:
        throw ArgumentError('Invalid retry queue status: $value');
    }
  }
}

/// Enum for operation types
enum RetryOperationType {
  paymentPersistence,
  orderUpdate,
  notificationSend;

  String get value {
    switch (this) {
      case RetryOperationType.paymentPersistence:
        return 'payment_persistence';
      case RetryOperationType.orderUpdate:
        return 'order_update';
      case RetryOperationType.notificationSend:
        return 'notification_send';
    }
  }

  static RetryOperationType fromString(String value) {
    switch (value) {
      case 'payment_persistence':
        return RetryOperationType.paymentPersistence;
      case 'order_update':
        return RetryOperationType.orderUpdate;
      case 'notification_send':
        return RetryOperationType.notificationSend;
      default:
        throw ArgumentError('Invalid retry operation type: $value');
    }
  }
}
