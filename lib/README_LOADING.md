# Loading Components for Custom Ware Clothes

This guide explains how to use the loading components in your application when fetching data from the backend.

## Available Loading Components

1. **LoadingScreen** - A full-screen loading page that appears during app initialization
2. **LoadingIndicator** - A reusable loading widget with customizable appearance
3. **LoadingOverlay** - An overlay that can be shown on top of existing screens
4. **LoadingStateMixin** - A mixin that simplifies handling loading states in your app

## 1. LoadingScreen

The `LoadingScreen` is designed to be shown during app initialization, when you need to load essential resources before showing the main UI.

```dart
// In your navigation code:
Navigator.of(context).push(
  MaterialPageRoute(builder: (_) => const LoadingScreen()),
);
```

## 2. LoadingIndicator

The `LoadingIndicator` is a flexible component that can be used in different parts of your app.

```dart
// For a simple loading indicator:
const LoadingIndicator(
  message: 'Loading products...',
);

// For a full screen loading indicator:
const LoadingIndicator(
  isFullScreen: true,
  message: 'Processing your order...',
);

// With progress indicator:
LoadingIndicator(
  message: 'Uploading image...',
  progressValue: 0.7, // 70% complete
);
```

## 3. LoadingOverlay

The `LoadingOverlay` shows a loading indicator above the current screen:

```dart
// In your widget's State class:
late LoadingOverlay _loadingOverlay;

@override
void didChangeDependencies() {
  super.didChangeDependencies();
  _loadingOverlay = LoadingOverlay.of(context);
}

// To show the loading overlay:
_loadingOverlay.show(message: 'Saving changes...');

// To update the progress:
_loadingOverlay.show(
  message: 'Uploading image... 50%',
  progressValue: 0.5,
);

// To hide the overlay when done:
_loadingOverlay.hide();
```

## 4. LoadingStateMixin

The `LoadingStateMixin` is the most powerful way to handle loading states. It manages loading, error, and empty states automatically.

```dart
// 1. Add the mixin to your State class:
class _MyScreenState extends State<MyScreen> with LoadingStateMixin {
  List<Product> _products = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  // 2. Use executeWithLoading to fetch data:
  Future<void> _fetchProducts() async {
    try {
      await executeWithLoading(
        future: () => _apiService.getProducts(),
        loadingMessage: 'Fetching products...',
        showOverlay: false, // true to use overlay instead of full screen
        handleEmpty: true,
        emptyChecker: (products) => products.isEmpty,
      );
    } catch (e) {
      // Error state already handled by the mixin
    }
  }

  // 3. Override executeWithLoading to update your state:
  @override
  Future<T> executeWithLoading<T>({
    required Future<T> Function() future,
    String loadingMessage = 'Loading...',
    bool showOverlay = false,
    bool handleEmpty = false,
    bool Function(T)? emptyChecker,
  }) async {
    final result = await super.executeWithLoading(
      future: future,
      loadingMessage: loadingMessage,
      showOverlay: showOverlay,
      handleEmpty: handleEmpty,
      emptyChecker: emptyChecker,
    );

    if (result is List<Product>) {
      setState(() {
        _products = result;
      });
    }

    return result;
  }

  // 4. Use buildLoadingState in your build method:
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Products')),
      body: buildLoadingState(
        // What to show when data is loaded:
        buildLoaded: () => ListView.builder(
          itemCount: _products.length,
          itemBuilder: (context, index) => ProductItem(_products[index]),
        ),
        // Custom empty state (optional):
        buildEmpty: () => EmptyProductsView(onRefresh: _fetchProducts),
        // Custom error state (optional):
        buildError: (errorMessage) => ErrorView(
          message: errorMessage,
          onRetry: _fetchProducts,
        ),
      ),
    );
  }
}
```

## Example Files

Check these examples to see the loading components in action:

1. `lib/LoadingScreen.dart` - The main loading screen implementation
2. `lib/widgets/LoadingIndicator.dart` - Reusable loading indicator components
3. `lib/utils/loading_state.dart` - Loading state management utilities
4. `lib/examples/DataLoadingExample.dart` - Example using basic loading components
5. `lib/examples/DataFetchingExample.dart` - Example using LoadingStateMixin

## Best Practices

1. Use `LoadingScreen` for app initialization only
2. Use `LoadingIndicator` for simple loading states within components
3. Use `LoadingOverlay` when you want to keep the UI visible during loading
4. Use `LoadingStateMixin` for screens that fetch data from API
5. Always provide meaningful loading messages to keep users informed
6. Consider adding progress indicators for operations that might take time
7. Handle empty states and error states properly to improve user experience
