import 'package:custom_ware_clothes/model/review.dart' as custom;
import 'package:supabase_flutter/supabase_flutter.dart';

class Reviewview {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Add a function to check if user has purchased the product
  Future<bool> hasUserPurchasedProduct(String userId, int productId) async {
    try {
      // First get all orders for this user
      final userOrders = await _supabase
          .from('orders')
          .select('id')
          .eq('user_id', userId)
          .eq('status', 'completed');

      if (userOrders.isEmpty) {
        return false;
      }

      // Get order IDs
      final orderIds =
          (userOrders as List<dynamic>)
              .map((order) => order['id'] as int)
              .toList();

      // Check if any order_items contain the product
      final orderItems = await _supabase
          .from('order_items')
          .select()
          .eq('product_id', productId)
          .inFilter('order_id', orderIds);

      // If we found any order items, the user has purchased this product
      return orderItems.isNotEmpty;
    } catch (e) {
      print('Error checking purchase history: $e');
      return false;
    }
  }

  Future<List<custom.Review>> getTopReviews({int limit = 10}) async {
    try {
      // Get reviews with rating of 4 or 5, ordered by rating and helpful votes
      final response = await _supabase
          .from('reviews')
          .select()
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
                'is_verified_purchase': review.isVerifiedPurchase,
                'helpful_votes': review.helpfulVotes,
              })
              .select()
              .single();
      return custom.Review.fromJson(response);
    } catch (e) {
      print('Error submitting review: $e');
      return null;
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
}
