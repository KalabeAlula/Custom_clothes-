import 'dart:async';
import '../model/enhancement_result.dart';
import '../utils/logger.dart';

/// Tracks progress of enhancement operations with cancellation support
class EnhancementProgressTracker {
  final String operationId;
  final EnhancementType type;
  final StreamController<EnhancementProgressUpdate> _progressController;
  final Completer<void> _cancellationCompleter;

  DateTime? _startTime;
  DateTime? _endTime;
  double _currentProgress = 0.0;
  String _currentStep = '';
  bool _isCancelled = false;
  bool _isComplete = false;
  String? _error;

  EnhancementProgressTracker({required this.operationId, required this.type})
    : _progressController =
          StreamController<EnhancementProgressUpdate>.broadcast(),
      _cancellationCompleter = Completer<void>();

  /// Stream of progress updates
  Stream<EnhancementProgressUpdate> get progressStream =>
      _progressController.stream;

  /// Current progress (0.0 to 1.0)
  double get currentProgress => _currentProgress;

  /// Current step description
  String get currentStep => _currentStep;

  /// Whether the operation has been cancelled
  bool get isCancelled => _isCancelled;

  /// Whether the operation is complete
  bool get isComplete => _isComplete;

  /// Error message if operation failed
  String? get error => _error;

  /// Duration of the operation
  Duration? get duration {
    if (_startTime == null) return null;
    final end = _endTime ?? DateTime.now();
    return end.difference(_startTime!);
  }

  /// Estimated time remaining
  Duration? get estimatedTimeRemaining {
    if (_startTime == null || _currentProgress <= 0) return null;
    final elapsed = DateTime.now().difference(_startTime!);
    final totalEstimated = elapsed.inMilliseconds / _currentProgress;
    final remaining = totalEstimated - elapsed.inMilliseconds;
    return Duration(milliseconds: remaining.round());
  }

  /// Start tracking the operation
  void start() {
    _startTime = DateTime.now();
    _updateProgress(0.0, 'Starting ${type.name}...');

    AppLogger.i(
      'Enhancement operation started',
      category: LogCategory.general,
      component: 'EnhancementProgressTracker',
      operation: 'start',
      transactionId: operationId,
      context: {'type': type.name},
    );
  }

  /// Update progress
  void updateProgress(double progress, String step) {
    if (_isCancelled || _isComplete) return;
    _updateProgress(progress.clamp(0.0, 1.0), step);
  }

  /// Mark operation as complete
  void complete() {
    if (_isCancelled) return;

    _isComplete = true;
    _endTime = DateTime.now();
    _updateProgress(1.0, 'Complete');

    AppLogger.i(
      'Enhancement operation completed',
      category: LogCategory.general,
      component: 'EnhancementProgressTracker',
      operation: 'complete',
      transactionId: operationId,
      context: {'type': type.name, 'durationMs': duration?.inMilliseconds},
    );
  }

  /// Mark operation as failed
  void fail(String errorMessage) {
    if (_isCancelled || _isComplete) return;

    _error = errorMessage;
    _endTime = DateTime.now();
    _emitUpdate(
      EnhancementProgressUpdate.error(
        operationId: operationId,
        type: type,
        error: errorMessage,
      ),
    );

    AppLogger.e(
      'Enhancement operation failed',
      category: LogCategory.general,
      component: 'EnhancementProgressTracker',
      operation: 'fail',
      transactionId: operationId,
      context: {
        'type': type.name,
        'error': errorMessage,
        'durationMs': duration?.inMilliseconds,
      },
    );
  }

  /// Cancel the operation
  void cancel() {
    if (_isComplete) return;

    _isCancelled = true;
    _endTime = DateTime.now();

    if (!_cancellationCompleter.isCompleted) {
      _cancellationCompleter.complete();
    }

    _emitUpdate(
      EnhancementProgressUpdate.cancelled(operationId: operationId, type: type),
    );

    AppLogger.i(
      'Enhancement operation cancelled',
      category: LogCategory.general,
      component: 'EnhancementProgressTracker',
      operation: 'cancel',
      transactionId: operationId,
      context: {'type': type.name, 'progressAtCancel': _currentProgress},
    );
  }

  /// Check if cancellation was requested
  Future<void> checkCancellation() async {
    if (_isCancelled) {
      throw EnhancementCancelledException(operationId);
    }
  }

  /// Wait for cancellation (useful for async operations)
  Future<void> get cancellationFuture => _cancellationCompleter.future;

  void _updateProgress(double progress, String step) {
    _currentProgress = progress;
    _currentStep = step;

    _emitUpdate(
      EnhancementProgressUpdate(
        operationId: operationId,
        type: type,
        progress: progress,
        step: step,
        estimatedTimeRemaining: estimatedTimeRemaining,
        isComplete: _isComplete,
        isCancelled: _isCancelled,
      ),
    );
  }

  void _emitUpdate(EnhancementProgressUpdate update) {
    if (!_progressController.isClosed) {
      _progressController.add(update);
    }
  }

  /// Dispose resources
  void dispose() {
    _progressController.close();
    if (!_cancellationCompleter.isCompleted) {
      _cancellationCompleter.complete();
    }
  }
}

/// Progress update data
class EnhancementProgressUpdate {
  final String operationId;
  final EnhancementType type;
  final double progress;
  final String step;
  final Duration? estimatedTimeRemaining;
  final bool isComplete;
  final bool isCancelled;
  final String? error;

  const EnhancementProgressUpdate({
    required this.operationId,
    required this.type,
    required this.progress,
    required this.step,
    this.estimatedTimeRemaining,
    this.isComplete = false,
    this.isCancelled = false,
    this.error,
  });

  factory EnhancementProgressUpdate.error({
    required String operationId,
    required EnhancementType type,
    required String error,
  }) {
    return EnhancementProgressUpdate(
      operationId: operationId,
      type: type,
      progress: 0.0,
      step: 'Error',
      error: error,
    );
  }

  factory EnhancementProgressUpdate.cancelled({
    required String operationId,
    required EnhancementType type,
  }) {
    return EnhancementProgressUpdate(
      operationId: operationId,
      type: type,
      progress: 0.0,
      step: 'Cancelled',
      isCancelled: true,
    );
  }

  /// Progress as percentage string
  String get progressPercentage => '${(progress * 100).toStringAsFixed(0)}%';

  /// Estimated time remaining as formatted string
  String? get estimatedTimeRemainingFormatted {
    if (estimatedTimeRemaining == null) return null;
    final seconds = estimatedTimeRemaining!.inSeconds;
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes}m ${remainingSeconds}s';
  }

  @override
  String toString() {
    return 'EnhancementProgressUpdate{'
        'type: ${type.name}, '
        'progress: $progressPercentage, '
        'step: $step, '
        'eta: $estimatedTimeRemainingFormatted}';
  }
}

/// Exception thrown when enhancement is cancelled
class EnhancementCancelledException implements Exception {
  final String operationId;

  const EnhancementCancelledException(this.operationId);

  @override
  String toString() => 'Enhancement operation $operationId was cancelled';
}

/// Manager for tracking multiple enhancement operations
class EnhancementOperationManager {
  static final EnhancementOperationManager _instance =
      EnhancementOperationManager._internal();
  factory EnhancementOperationManager() => _instance;
  EnhancementOperationManager._internal();

  final Map<String, EnhancementProgressTracker> _activeOperations = {};
  final StreamController<EnhancementProgressUpdate> _globalProgressController =
      StreamController<EnhancementProgressUpdate>.broadcast();

  /// Stream of all progress updates
  Stream<EnhancementProgressUpdate> get globalProgressStream =>
      _globalProgressController.stream;

  /// Get all active operations
  List<EnhancementProgressTracker> get activeOperations =>
      _activeOperations.values.toList();

  /// Create and register a new progress tracker
  EnhancementProgressTracker createTracker(EnhancementType type) {
    final operationId = '${type.name}_${DateTime.now().millisecondsSinceEpoch}';
    final tracker = EnhancementProgressTracker(
      operationId: operationId,
      type: type,
    );

    _activeOperations[operationId] = tracker;

    // Forward progress updates to global stream
    tracker.progressStream.listen((update) {
      if (!_globalProgressController.isClosed) {
        _globalProgressController.add(update);
      }

      // Remove completed/cancelled operations
      if (update.isComplete || update.isCancelled || update.error != null) {
        _activeOperations.remove(operationId);
      }
    });

    return tracker;
  }

  /// Get tracker by operation ID
  EnhancementProgressTracker? getTracker(String operationId) {
    return _activeOperations[operationId];
  }

  /// Cancel all active operations
  void cancelAll() {
    for (final tracker in _activeOperations.values) {
      tracker.cancel();
    }
    _activeOperations.clear();
  }

  /// Cancel specific operation
  void cancelOperation(String operationId) {
    _activeOperations[operationId]?.cancel();
    _activeOperations.remove(operationId);
  }

  /// Dispose all resources
  void dispose() {
    cancelAll();
    _globalProgressController.close();
  }
}
