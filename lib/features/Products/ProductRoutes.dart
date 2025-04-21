import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/features/Products/ProductPage.dart';
import 'package:custom_ware_clothes/features/Products/ProductDetailPage.dart';

/// Helper class for navigating to product-related screens
class ProductRoutes {
  /// Navigate to the main products listing page
  static void navigateToProductsPage(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const ProductPage()));
  }

  /// Navigate to the product detail page for a specific product ID
  static void navigateToProductDetail(BuildContext context, String productId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(productId: productId),
      ),
    );
  }

  /// Navigate directly to the products page and replace the current route
  static void replaceWithProductsPage(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const ProductPage()),
    );
  }
}

/// Example usage in your app's main navigation:
/// 
/// ```dart
/// ElevatedButton(
///   onPressed: () {
///     ProductRoutes.navigateToProductsPage(context);
///   },
///   child: Text('Browse Products'),
/// )
/// ``` 