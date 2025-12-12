import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/model/retry_queue_entry.dart';
import 'package:custom_ware_clothes/services/retry_queue_service.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

/// Provider for retry queue statistics
final retryQueueStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  try {
    return await retryQueueService.getQueueStatistics();
  } catch (e) {
    AppLogger.e('RetryQueueProvider: Error getting queue statistics: $e');
    return {};
  }
});

/// Provider for dead letter queue entries
final deadLetterQueueProvider =
    FutureProvider.family<List<RetryQueueEntry>, DeadLetterQueueParams>((
      ref,
      params,
    ) async {
      try {
        final entries = await retryQueueService.getDeadLetterQueue(
          limit: params.limit,
          offset: params.offset,
        );

        return entries.map((entry) => RetryQueueEntry.fromJson(entry)).toList();
      } catch (e) {
        AppLogger.e('RetryQueueProvider: Error getting dead letter queue: $e');
        return [];
      }
    });

/// Provider for retry queue management actions
final retryQueueActionsProvider = Provider<RetryQueueActions>((ref) {
  return RetryQueueActions(ref);
});

/// Parameters for dead letter queue provider
class DeadLetterQueueParams {
  final int limit;
  final int offset;

  const DeadLetterQueueParams({this.limit = 50, this.offset = 0});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeadLetterQueueParams &&
          runtimeType == other.runtimeType &&
          limit == other.limit &&
          offset == other.offset;

  @override
  int get hashCode => limit.hashCode ^ offset.hashCode;
}

/// Actions for managing retry queue
class RetryQueueActions {
  final Ref _ref;

  RetryQueueActions(this._ref);

  /// Process pending retries manually
  Future<bool> processPendingRetries() async {
    try {
      AppLogger.d('RetryQueueActions: Processing pending retries');
      await retryQueueService.processPendingRetries();

      // Refresh statistics after processing
      _ref.invalidate(retryQueueStatsProvider);

      return true;
    } catch (e) {
      AppLogger.e('RetryQueueActions: Error processing pending retries: $e');
      return false;
    }
  }

  /// Manually retry a failed entry
  Future<bool> manualRetry(String queueId) async {
    try {
      AppLogger.d('RetryQueueActions: Manual retry for entry: $queueId');
      final success = await retryQueueService.manualRetry(queueId);

      if (success) {
        // Refresh providers after successful retry
        _ref.invalidate(retryQueueStatsProvider);
        _ref.invalidate(deadLetterQueueProvider);
      }

      return success;
    } catch (e) {
      AppLogger.e('RetryQueueActions: Error in manual retry: $e');
      return false;
    }
  }

  /// Queue a failed payment operation
  Future<String?> queueFailedPaymentOperation({
    required String operationType,
    required Map<String, dynamic> paymentData,
    required String errorMessage,
    Map<String, dynamic>? errorDetails,
    int maxRetries = 3,
  }) async {
    try {
      AppLogger.d('RetryQueueActions: Queueing failed payment operation');

      final queueId = await retryQueueService.queueFailedPaymentOperation(
        operationType: operationType,
        paymentData: paymentData,
        errorMessage: errorMessage,
        errorDetails: errorDetails,
        maxRetries: maxRetries,
      );

      // Refresh statistics after queueing
      _ref.invalidate(retryQueueStatsProvider);

      return queueId;
    } catch (e) {
      AppLogger.e('RetryQueueActions: Error queueing failed operation: $e');
      return null;
    }
  }

  /// Refresh all retry queue data
  void refreshAll() {
    AppLogger.d('RetryQueueActions: Refreshing all retry queue data');
    _ref.invalidate(retryQueueStatsProvider);
    _ref.invalidate(deadLetterQueueProvider);
  }
}

/// State notifier for retry queue management
class RetryQueueNotifier extends StateNotifier<RetryQueueState> {
  RetryQueueNotifier() : super(const RetryQueueState());

  /// Initialize retry queue service
  void initialize() {
    AppLogger.d('RetryQueueNotifier: Initializing retry queue');
    retryQueueService.initialize();
    state = state.copyWith(isInitialized: true);
  }

  @override
  void dispose() {
    AppLogger.d('RetryQueueNotifier: Disposing retry queue');
    retryQueueService.dispose();
    super.dispose();
  }

  /// Start background processing
  void startBackgroundProcessing() {
    if (!state.isBackgroundProcessing) {
      AppLogger.d('RetryQueueNotifier: Starting background processing');
      state = state.copyWith(isBackgroundProcessing: true);
      // Background processing is handled by the service itself
    }
  }

  /// Stop background processing
  void stopBackgroundProcessing() {
    if (state.isBackgroundProcessing) {
      AppLogger.d('RetryQueueNotifier: Stopping background processing');
      state = state.copyWith(isBackgroundProcessing: false);
    }
  }

  /// Update processing status
  void updateProcessingStatus(bool isProcessing) {
    state = state.copyWith(isProcessing: isProcessing);
  }
}

/// Provider for retry queue state notifier
final retryQueueNotifierProvider =
    StateNotifierProvider<RetryQueueNotifier, RetryQueueState>((ref) {
      return RetryQueueNotifier();
    });

/// State for retry queue management
class RetryQueueState {
  final bool isInitialized;
  final bool isBackgroundProcessing;
  final bool isProcessing;
  final DateTime? lastProcessedAt;

  const RetryQueueState({
    this.isInitialized = false,
    this.isBackgroundProcessing = false,
    this.isProcessing = false,
    this.lastProcessedAt,
  });

  RetryQueueState copyWith({
    bool? isInitialized,
    bool? isBackgroundProcessing,
    bool? isProcessing,
    DateTime? lastProcessedAt,
  }) {
    return RetryQueueState(
      isInitialized: isInitialized ?? this.isInitialized,
      isBackgroundProcessing:
          isBackgroundProcessing ?? this.isBackgroundProcessing,
      isProcessing: isProcessing ?? this.isProcessing,
      lastProcessedAt: lastProcessedAt ?? this.lastProcessedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetryQueueState &&
          runtimeType == other.runtimeType &&
          isInitialized == other.isInitialized &&
          isBackgroundProcessing == other.isBackgroundProcessing &&
          isProcessing == other.isProcessing &&
          lastProcessedAt == other.lastProcessedAt;

  @override
  int get hashCode =>
      isInitialized.hashCode ^
      isBackgroundProcessing.hashCode ^
      isProcessing.hashCode ^
      lastProcessedAt.hashCode;
}
