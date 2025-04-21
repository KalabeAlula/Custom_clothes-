import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/widgets/LoadingIndicator.dart';
import 'package:custom_ware_clothes/utils/loading_state.dart';
import 'package:custom_ware_clothes/features/Products/ProductRoutes.dart';

/// This example demonstrates different patterns for using loading screens
/// in the custom_ware_clothes application
class LoadingExample extends StatefulWidget {
  const LoadingExample({Key? key}) : super(key: key);

  @override
  _LoadingExampleState createState() => _LoadingExampleState();
}

class _LoadingExampleState extends State<LoadingExample>
    with LoadingStateMixin {
  bool _isLoading = false;
  late LoadingOverlay _loadingOverlay;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadingOverlay = LoadingOverlay.of(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loading Examples')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _buildSection(
              title: '1. Full Screen Loading',
              description:
                  'Shows a full screen loading indicator that replaces the entire UI. '
                  'Good for initial data loading or transitions between screens.',
              example: ElevatedButton(
                onPressed: _showFullScreenLoadingExample,
                child: const Text('Show Full Screen Loading'),
              ),
            ),

            _buildSection(
              title: '2. Overlay Loading',
              description:
                  'Shows a loading indicator on top of the current screen. '
                  'Useful for operations where you want to keep the UI visible.',
              example: ElevatedButton(
                onPressed: _showOverlayLoadingExample,
                child: const Text('Show Overlay Loading'),
              ),
            ),

            _buildSection(
              title: '3. LoadingStateMixin Usage',
              description:
                  'Uses the LoadingStateMixin to handle loading, error, and empty states '
                  'in a standardized way across your app.',
              example: ElevatedButton(
                onPressed: _fetchWithLoadingMixin,
                child: const Text('Fetch Data with LoadingStateMixin'),
              ),
            ),

            _buildSection(
              title: '4. Go to Product Page',
              description:
                  'Navigate to the product page which shows the loading screen while products are loaded.',
              example: ElevatedButton(
                onPressed: () => ProductRoutes.navigateToProductsPage(context),
                child: const Text('Go to Product Page'),
              ),
            ),

            const SizedBox(height: 20),

            const Divider(),

            // Show loading state content using buildLoadingState
            const Text(
              'LoadingStateMixin Example:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Container(
              height: 200,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: buildLoadingState(
                buildLoaded:
                    () =>
                        const Center(child: Text('Data loaded successfully!')),
                buildLoading:
                    () => const Center(
                      child: LoadingIndicator(message: 'Loading data...'),
                    ),
                buildError:
                    (error) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          Text('Error: $error', textAlign: TextAlign.center),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _fetchWithLoadingMixin,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                buildEmpty:
                    () => const Center(child: Text('No data available')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String description,
    required Widget example,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(description),
          const SizedBox(height: 12),
          example,
        ],
      ),
    );
  }

  // Example 1: Full Screen Loading
  void _showFullScreenLoadingExample() {
    setState(() {
      _isLoading = true;
    });

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        pageBuilder:
            (_, __, ___) => const LoadingIndicator(
              isFullScreen: true,
              message: 'Loading data...',
              showProgressBar: true,
            ),
      ),
    );

    // Simulate delay then pop loading screen
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Full screen loading completed!')),
      );

      setState(() {
        _isLoading = false;
      });
    });
  }

  // Example 2: Overlay Loading
  void _showOverlayLoadingExample() async {
    _loadingOverlay.show(message: 'Processing request...');

    // Simulate incremental progress
    for (int i = 0; i <= 100; i += 10) {
      if (!mounted) return;

      await Future.delayed(const Duration(milliseconds: 200));
      _loadingOverlay.show(
        message: 'Processing... ${i}%',
        progressValue: i / 100,
      );
    }

    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;
    _loadingOverlay.hide();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Overlay loading completed!')));
  }

  // Example 3: Loading State Mixin
  Future<void> _fetchWithLoadingMixin() async {
    try {
      await executeWithLoading(
        future: () => _simulateFetch(),
        loadingMessage: 'Fetching data...',
        showOverlay: false,
        handleEmpty: true,
        emptyChecker: (result) => result == null,
      );
    } catch (e) {
      // Error is already handled by LoadingStateMixin
    }
  }

  // Simulate a network request that might succeed, fail, or return empty
  Future<String?> _simulateFetch() async {
    await Future.delayed(const Duration(seconds: 2));

    // Randomly decide what to return
    final random = DateTime.now().second % 3;

    switch (random) {
      case 0:
        return 'Data loaded successfully';
      case 1:
        return null; // Empty result
      default:
        throw Exception('Network error: could not fetch data');
    }
  }
}
