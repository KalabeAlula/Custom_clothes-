import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/utils/loading_state.dart';
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:custom_ware_clothes/widgets/LoadingIndicator.dart';
import 'package:custom_ware_clothes/features/Products/ProductDetailPage.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> sizes;
  final List<Color> colors;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.sizes,
    required this.colors,
  });
}

class ProductPage extends StatefulWidget {
  const ProductPage({Key? key}) : super(key: key);

  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> with LoadingStateMixin {
  List<Product> _products = [];
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      await executeWithLoading(
        future: () => _fetchProductsFromApi(),
        loadingMessage: 'Loading products collection...',
        showOverlay:
            !_isInitialLoad, // Full screen for initial load, overlay for refreshes
      );

      // After first successful load, set initial load to false
      if (_isInitialLoad) {
        setState(() {
          _isInitialLoad = false;
        });
      }
    } catch (e) {
      AppLogger.debug('Error fetching products: $e');
      // Error is already handled by the LoadingStateMixin
    }
  }

  Future<List<Product>> _fetchProductsFromApi() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // In a real app, you would fetch data from your API
    // For demo purposes, we'll create mock data
    return List.generate(
      15,
      (index) => Product(
        id: 'prod-${index + 1}',
        name: 'Premium Custom Clothing ${index + 1}',
        description:
            'High-quality custom clothing made with premium materials and tailored to your exact specifications.',
        price: 49.99 + (index * 5.0),
        imageUrl: 'https://placeholder.com/300x400',
        sizes: ['S', 'M', 'L', 'XL'],
        colors: [Colors.black, Colors.blue, Colors.red, Colors.green],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Collection'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchProducts,
          ),
        ],
      ),
      body:
          _isInitialLoad
              ? const LoadingIndicator(
                isFullScreen: true,
                message: 'Loading product collection...',
              )
              : buildLoadingState(
                buildLoaded: () => _buildProductGrid(),
                buildEmpty: () => _buildEmptyState(),
                buildError: (error) => _buildErrorState(error),
              ),
    );
  }

  Widget _buildProductGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return _buildProductCard(product);
      },
    );
  }

  Widget _buildProductCard(Product product) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Navigate to product detail page
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ProductDetailPage(productId: product.id),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product image
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: Colors.grey[300],
                    child: Center(
                      child: Icon(
                        Icons.shopping_bag,
                        size: 50,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                  // Quick view button
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.visibility),
                        iconSize: 20,
                        onPressed: () {
                          // Show quick view modal
                          _showQuickViewModal(product);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Product info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${product.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Size options
                  Row(
                    children: [
                      const Text('Sizes:', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      ...product.sizes.map(
                        (size) => Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            size,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuickViewModal(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Modal header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Quick View',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),

                // Modal content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product image
                        Center(
                          child: Container(
                            height: 200,
                            width: 200,
                            color: Colors.grey[300],
                            child: Center(
                              child: Icon(
                                Icons.shopping_bag,
                                size: 80,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Product info
                        Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          product.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // View details button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (context) => ProductDetailPage(
                                        productId: product.id,
                                      ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text(
                              'View Full Details',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 24),
          const Text(
            'No products available',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Check back later for our new collection',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _fetchProducts,
            child: const Text('Refresh'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.red),
          const SizedBox(height: 24),
          const Text(
            'Something went wrong',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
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
