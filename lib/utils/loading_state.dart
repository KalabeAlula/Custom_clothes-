import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/widgets/LoadingIndicator.dart';

/// Different loading states that can be used in the app
enum LoadingState {
  initial, // When data has not been loaded yet
  loading, // When data is being loaded
  loaded, // When data has been loaded successfully
  error, // When there was an error loading data
  empty, // When data was loaded but empty
}

/// Mixin that can be used to add loading state functionality to any State class
mixin LoadingStateMixin<T extends StatefulWidget> on State<T> {
  LoadingState _loadingState = LoadingState.initial;
  String _errorMessage = '';
  LoadingOverlay? _loadingOverlay;

  LoadingState get loadingState => _loadingState;
  String get errorMessage => _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadingOverlay = LoadingOverlay.of(context);
  }

  /// Sets the loading state and updates the UI
  void setLoadingState(LoadingState state, {String errorMessage = ''}) {
    setState(() {
      _loadingState = state;
      _errorMessage = errorMessage;
    });
  }

  /// Executes a future and handles loading states automatically
  Future<T> executeWithLoading<T>({
    required Future<T> Function() future,
    String loadingMessage = 'Loading...',
    bool showOverlay = false,
    bool handleEmpty = false,
    bool Function(T)? emptyChecker,
  }) async {
    if (showOverlay) {
      _loadingOverlay?.show(message: loadingMessage);
    } else {
      setLoadingState(LoadingState.loading);
    }

    try {
      final result = await future();

      // Check if result is empty if handleEmpty is true
      if (handleEmpty && emptyChecker != null && emptyChecker(result)) {
        setLoadingState(LoadingState.empty);
      } else {
        setLoadingState(LoadingState.loaded);
      }

      if (showOverlay) {
        _loadingOverlay?.hide();
      }

      return result;
    } catch (e) {
      final errorMsg = e.toString();
      if (showOverlay) {
        _loadingOverlay?.hide();
      }
      setLoadingState(LoadingState.error, errorMessage: errorMsg);
      rethrow;
    }
  }

  /// Builds a widget based on the current loading state
  Widget buildLoadingState({
    required Widget Function() buildLoaded,
    Widget Function()? buildLoading,
    Widget Function(String)? buildError,
    Widget Function()? buildEmpty,
    Widget Function()? buildInitial,
  }) {
    switch (_loadingState) {
      case LoadingState.loaded:
        return buildLoaded();

      case LoadingState.loading:
        return buildLoading?.call() ??
            const Center(child: LoadingIndicator(message: 'Loading data...'));

      case LoadingState.error:
        return buildError?.call(_errorMessage) ??
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 60),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading data',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  if (_errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red[300]),
                      ),
                    ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setLoadingState(LoadingState.loading),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );

      case LoadingState.empty:
        return buildEmpty?.call() ??
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox, color: Colors.grey, size: 60),
                  SizedBox(height: 16),
                  Text(
                    'No items found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );

      case LoadingState.initial:
      default:
        return buildInitial?.call() ??
            buildLoading?.call() ??
            const SizedBox.shrink();
    }
  }
}
