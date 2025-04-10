import 'package:custom_ware_clothes/model/review.dart' as custom;
import 'package:supabase_flutter/supabase_flutter.dart';

class Reviewview {
  final SupabaseClient _supabase = Supabase.instance.client;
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
