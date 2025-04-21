import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/utils/loading_state.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
  });
}

class DataFetchingExample extends StatefulWidget {
  const DataFetchingExample({Key? key}) : super(key: key);

  @override
  _DataFetchingExampleState createState() => _DataFetchingExampleState();
}

class _DataFetchingExampleState extends State<DataFetchingExample>
    with LoadingStateMixin {
  List<Product> _products = [];
  bool _useOverlay = false;

  @override
  void initState() {
    super.initState();
    // Load data when screen initializes
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      await executeWithLoading(
        future: () => _mockFetchProductsFromApi(),
        loadingMessage: 'Fetching latest products...',
        showOverlay: _useOverlay,
        handleEmpty: true,
        emptyChecker: (products) => products.isEmpty,
      );
    } catch (e) {
      AppLogger.debug('Error fetching products: $e');
      // Error state is already handled by executeWithLoading
    }
  }

  Future<List<Product>> _mockFetchProductsFromApi() async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 2));

    // Randomly decide if we should throw an error for demo purposes
    if (DateTime.now().second % 10 == 0) {
      throw Exception(
        'Failed to connect to the server. Please check your internet connection.',
      );
    }

    // Randomly decide if we should return empty list for demo purposes
    if (DateTime.now().second % 7 == 0) {
      return [];
    }

    // Mock product data
    return List.generate(
      10,
      (index) => Product(
        id: 'prod-${index + 1}',
        name: 'Custom Clothing Item ${index + 1}',
        description:
            'This is a beautiful custom clothing item with high quality materials.',
        price: 49.99 + (index * 10),
        imageUrl: 'https://placeholder.com/150x200',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Catalog'),
        actions: [
          IconButton(
            icon: Icon(_useOverlay ? Icons.layers : Icons.layers_outlined),
            onPressed: () {
              setState(() {
                _useOverlay = !_useOverlay;
              });
            },
            tooltip:
                _useOverlay
                    ? 'Using overlay loading'
                    : 'Using full page loading',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchProducts,
          ),
        ],
      ),
      body: buildLoadingState(
        buildLoaded:
            () => ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.shopping_bag,
                            size: 40,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                product.description,
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '\$${product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        buildEmpty:
            () => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_bag_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No products available',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Check back later for new arrivals',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _fetchProducts,
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            ),
        buildError:
            (errorMessage) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 80,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Oops! Something went wrong',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _fetchProducts,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
      ),
    );
  }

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
}
