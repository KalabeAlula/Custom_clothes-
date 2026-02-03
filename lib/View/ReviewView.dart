import 'package:custom_ware_clothes/model/review.dart' as custom;
import 'package:supabase_flutter/supabase_flutter.dart';

class Reviewview {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Add a function to check if user has purchased the product
  // Now accepts orders where either status OR payment_status is 'completed'
  Future<bool> hasUserPurchasedProduct(String userId, int productId) async {
    try {
      // Get all orders for this user where either status OR payment_status is completed
      // This allows users to review products they've paid for, even if delivery is pending
      final userOrders = await _supabase
          .from('orders')
          .select('id, status, payment_status')
          .eq('user_id', userId);

      if (userOrders.isEmpty) {
        return false;
      }

      // Filter orders where either status or payment_status is 'completed'
      final completedOrders =
          (userOrders as List<dynamic>).where((order) {
            final status = (order['status'] as String?)?.toLowerCase() ?? '';
            final paymentStatus =
                (order['payment_status'] as String?)?.toLowerCase() ?? '';
            return status == 'completed' || paymentStatus == 'completed';
          }).toList();

      if (completedOrders.isEmpty) {
        return false;
      }

      // Get order IDs from completed orders
      final orderIds =
          completedOrders.map((order) => order['id'] as int).toList();

      // Check if any order_items contain the product
      final orderItems = await _supabase
          .from('order_items')
          .select('product_id')
          .inFilter('order_id', orderIds);

      // Check if any order item matches the product ID
      // Handle both String and int types for product_id
      final hasProduct = (orderItems as List<dynamic>).any((item) {
        final itemProductId = item['product_id'];
        if (itemProductId is String) {
          return int.parse(itemProductId) == productId;
        }
        return (itemProductId as int) == productId;
      });

      return hasProduct;
    } catch (e) {
      print('Error checking purchase history: $e');
      return false;
    }
  }

  Future<List<custom.Review>> getTopReviews({int limit = 10}) async {
    try {
      // Get reviews with user information joined
      final response = await _supabase
          .from('reviews')
          .select('*, users(full_name, email)')
          .gte('rating', 4) // Only get reviews with rating 4 or 5
          .order('rating', ascending: false)
          .order('helpful_votes', ascending: false)
          .limit(limit);

      return (response as List<dynamic>)
          .map((r) => custom.Review.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching top reviews: $e');
      return [];
    }
  }

  Future<List<custom.Review>> getProductReviews(int productId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('product_id', productId);
      return (response as List<dynamic>)
          .map((r) => custom.Review.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching product reviews: $e');
      return [];
    }
  }

  Future<List<custom.Review>> getUserReviews(String userId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('user_id', userId);
      return (response as List<dynamic>)
          .map((r) => custom.Review.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching reviews for user $userId: $e');
      return [];
    }
  }

  Future<custom.Review?> submitReview(custom.Review review) async {
    try {
      final response =
          await _supabase
              .from('reviews')
              .insert({
                'user_id': review.userId,
                'product_id': review.productId,
                'rating': review.rating,
                'review': review.review,
                'created_at': review.createdAt.toIso8601String(),
                'is_verified_purchase': review.isVerifiedPurchase,
                'helpful_votes': review.helpfulVotes ?? 0,
              })
              .select()
              .single();
      return custom.Review.fromJson(response);
    } catch (e) {
      print('Error submitting review: $e');
      return null;
    }
  }

  /// Get all products for review (no purchase requirement)
  Future<List<Map<String, dynamic>>> getAllProductsForReview() async {
    try {
      final products = await _supabase
          .from('products')
          .select('id, name, image_url')
          .order('name');

      return (products as List<dynamic>)
          .map((p) => p as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('Error fetching products for review: $e');
      return [];
    }
  }

  Future<void> updateReview(custom.Review review) async {
    try {
      await _supabase
          .from('reviews')
          .update({
            'rating': review.rating,
            'review': review.review,
            'is_verified_purchase': review.isVerifiedPurchase,
            'helpful_votes': review.helpfulVotes,
          })
          .eq('id', review.id);
    } catch (e) {
      print('Error updating review: $e');
      rethrow;
    }
  }

  Future<void> deleteReview(int reviewId) async {
    try {
      await _supabase.from('reviews').delete().eq('id', reviewId);
    } catch (e) {
      print('Error deleting review: $e');
      rethrow;
    }
  }

  /// Get all products that a user has purchased (with completed orders or completed payment)
  /// Now accepts orders where either status OR payment_status is 'completed'
  Future<List<Map<String, dynamic>>> getUserPurchasedProducts(
    String userId,
  ) async {
    try {
      // Get all orders for this user
      final userOrders = await _supabase
          .from('orders')
          .select('id, status, payment_status')
          .eq('user_id', userId);

      if (userOrders.isEmpty) {
        return [];
      }

      // Filter orders where either status or payment_status is 'completed'
      final completedOrders =
          (userOrders as List<dynamic>).where((order) {
            final status = (order['status'] as String?)?.toLowerCase() ?? '';
            final paymentStatus =
                (order['payment_status'] as String?)?.toLowerCase() ?? '';
            return status == 'completed' || paymentStatus == 'completed';
          }).toList();

      if (completedOrders.isEmpty) {
        return [];
      }

      // Get order IDs from completed orders
      final orderIds =
          completedOrders.map((order) => order['id'] as int).toList();

      // Get all order_items for these orders
      final orderItems = await _supabase
          .from('order_items')
          .select('product_id')
          .inFilter('order_id', orderIds);

      if (orderItems.isEmpty) {
        return [];
      }

      // Get unique product IDs
      final productIds =
          (orderItems as List<dynamic>)
              .map((item) {
                final productId = item['product_id'];
                // Handle both String and int types
                if (productId is String) {
                  return int.parse(productId);
                }
                return productId as int;
              })
              .toSet()
              .toList();

      // Get product details
      final products = await _supabase
          .from('products')
          .select('id, name, image_url')
          .inFilter('id', productIds);

      return (products as List<dynamic>)
          .map((p) => p as Map<String, dynamic>)
          .toList();
    } catch (e) {
      print('Error fetching user purchased products: $e');
      return [];
    }
  }

  /// Get products that user has purchased but hasn't reviewed yet
  Future<List<Map<String, dynamic>>> getReviewableProducts(
    String userId,
  ) async {
    try {
      // Get all purchased products
      final purchasedProducts = await getUserPurchasedProducts(userId);

      if (purchasedProducts.isEmpty) {
        return [];
      }

      // Get product IDs that user has already reviewed
      final existingReviews = await _supabase
          .from('reviews')
          .select('product_id')
          .eq('user_id', userId);

      final reviewedProductIds =
          (existingReviews as List<dynamic>).map((r) {
            final productId = r['product_id'];
            // Handle both String and int types
            if (productId is String) {
              return int.parse(productId);
            }
            return productId as int;
          }).toSet();

      // Filter out already reviewed products
      return purchasedProducts
          .where((p) => !reviewedProductIds.contains(p['id'] as int))
          .toList();
    } catch (e) {
      print('Error fetching reviewable products: $e');
      return [];
    }
  }

  /// Check if user has already reviewed a product
  Future<bool> hasUserReviewedProduct(String userId, int productId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select('id')
          .eq('user_id', userId)
          .eq('product_id', productId)
          .limit(1);

      return (response as List<dynamic>).isNotEmpty;
    } catch (e) {
      print('Error checking if user reviewed product: $e');
      return false;
    }
  }
}
