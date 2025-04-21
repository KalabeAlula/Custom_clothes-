import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/widgets/LoadingIndicator.dart';

class DataLoadingExample extends StatefulWidget {
  const DataLoadingExample({Key? key}) : super(key: key);

  @override
  _DataLoadingExampleState createState() => _DataLoadingExampleState();
}

class _DataLoadingExampleState extends State<DataLoadingExample> {
  bool _isLoading = false;
  bool _isFullScreenLoading = false;
  bool _isOverlayLoading = false;
  List<String> _loadedItems = [];
  late LoadingOverlay _loadingOverlay;

  @override
  void initState() {
    super.initState();
    // Simulate initial data loading
    _loadData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadingOverlay = LoadingOverlay.of(context);
  }

  // Simulate fetching data from backend
  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Simulate getting data from backend
    final newItems = List.generate(
      10,
      (index) => 'Item ${_loadedItems.length + index + 1}',
    );

    setState(() {
      _loadedItems.addAll(newItems);
      _isLoading = false;
    });
  }

  // Show full screen loading simulation
  Future<void> _showFullScreenLoading() async {
    setState(() {
      _isFullScreenLoading = true;
    });

    // Simulate network operation
    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _isFullScreenLoading = false;
      _loadedItems.add('Full screen loading completed!');
    });
  }

  // Show overlay loading simulation
  Future<void> _showOverlayLoading() async {
    _loadingOverlay.show(message: 'Fetching latest data...');
    setState(() {
      _isOverlayLoading = true;
    });

    // Simulate incremental progress for overlay
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 200));
      _loadingOverlay.show(
        message: 'Processing data... ${i}%',
        progressValue: i / 100,
      );
    }

    await Future.delayed(const Duration(milliseconds: 500));
    _loadingOverlay.hide();

    setState(() {
      _isOverlayLoading = false;
      _loadedItems.add('Overlay loading completed!');
    });
  }

  @override
  Widget build(BuildContext context) {
    // If full screen loading is active
    if (_isFullScreenLoading) {
      return const LoadingIndicator(
        isFullScreen: true,
        message: 'Processing your request...',
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Data Loading Examples')),
      body:
          _isLoading
              ? const Center(
                child: LoadingIndicator(message: 'Loading initial data...'),
              )
              : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Data Loading Patterns',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isOverlayLoading ? null : _loadData,
                    child: const Text('Load More Data'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed:
                        _isOverlayLoading ? null : _showFullScreenLoading,
                    child: const Text('Show Full Screen Loading'),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _isOverlayLoading ? null : _showOverlayLoading,
                    child: const Text('Show Overlay Loading'),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Loaded Items:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(
                    _loadedItems.length,
                    (index) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(_loadedItems[index]),
                        subtitle: Text('Item details #${index + 1}'),
                        leading: const Icon(Icons.shopping_bag),
                      ),
                    ),
                  ),
                ],
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Clear items and reload
          setState(() {
            _loadedItems.clear();
          });
          _loadData();
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
