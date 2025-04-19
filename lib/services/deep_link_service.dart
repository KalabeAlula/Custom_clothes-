import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for the deep link service
final deepLinkServiceProvider = Provider<DeepLinkService>((ref) {
  return DeepLinkService();
});

class DeepLinkService {
  // Stream controller for deep links
  final _deepLinkStreamController = StreamController<Uri>.broadcast();

  // Expose stream of deep links
  Stream<Uri> get deepLinks => _deepLinkStreamController.stream;

  // Method channel for platform communication
  static const platform = MethodChannel('app.customware/deeplinks');

  DeepLinkService() {
    // Initialize deep link handling
    _initDeepLinkHandling();
  }

  // Initialize deep link handling
  Future<void> _initDeepLinkHandling() async {
    // Listen for deep links that open the app
    platform.setMethodCallHandler((call) async {
      if (call.method == 'handleDeepLink') {
        final String? link = call.arguments as String?;
        if (link != null) {
          _handleDeepLink(link);
        }
      }
      return null;
    });

    // Check if app was opened with a deep link
    try {
      final initialLink = await platform.invokeMethod<String>('getInitialLink');
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }
    } on PlatformException catch (e) {
      debugPrint('Failed to get initial deep link: ${e.message}');
    }
  }

  // Process the incoming deep link
  void _handleDeepLink(String link) {
    try {
      final uri = Uri.parse(link);
      _deepLinkStreamController.add(uri);
    } catch (e) {
      debugPrint('Error parsing deep link: $e');
    }
  }

  // Navigate based on the deep link
  void handleNavigation(BuildContext context, Uri uri) {
    // Extract the path segments from the URI
    final pathSegments = uri.pathSegments;

    // Example navigation based on deep link structure
    if (pathSegments.isNotEmpty) {
      switch (pathSegments[0]) {
        case 'product':
          if (pathSegments.length > 1) {
            final productId = pathSegments[1];
            // Navigate to product details
            Navigator.of(context).pushNamed('/product/$productId');
          }
          break;
        case 'category':
          if (pathSegments.length > 1) {
            final categoryName = pathSegments[1];
            // Navigate to category
            Navigator.of(context).pushNamed('/category/$categoryName');
          }
          break;
        case 'cart':
          // Navigate to cart
          Navigator.of(context).pushNamed('/cart');
          break;
        default:
          // Handle unknown routes
          debugPrint('Unknown deep link: $uri');
      }
    }
  }

  // Dispose resources
  void dispose() {
    _deepLinkStreamController.close();
  }
}
