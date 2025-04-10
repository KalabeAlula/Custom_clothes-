import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/review.dart' as custom;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final productReviewsProvider = FutureProvider.family<List<custom.Review>, int>((
  ref,
  productId,
) async {
  final reviewViewModel = ref.read(reviewViewModelProvider);
  return await reviewViewModel.getProductReviews(productId);
});

class ReviewFormState {
  final int rating;
  final String reviewText;
  final bool isLoading;
  final String? error;

  ReviewFormState({
    this.rating = 0,
    this.reviewText = '',
    this.isLoading = false,
    this.error,
  });

  ReviewFormState copyWith({
    int? rating,
    String? reviewText,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ReviewFormState(
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ReviewFormNotifier extends StateNotifier<ReviewFormState> {
  final Ref ref;

  ReviewFormNotifier(this.ref) : super(ReviewFormState());

  void setRating(int rating) => state = state.copyWith(rating: rating);
  void setReviewText(String text) => state = state.copyWith(reviewText: text);

  Future<bool> submitReview(int productId) async {
    if (state.rating == 0) {
      state = state.copyWith(error: 'Please select a rating');
      return false;
    }
    if (state.reviewText.isEmpty) {
      state = state.copyWith(error: 'Please write a review');
      return false;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final currentUserAsync = ref.read(currentUserProvider);
      final currentUser =
          currentUserAsync.value; // Synchronous access, assumes resolved
      if (currentUser == null) throw Exception('User not authenticated');
      final reviewViewModel = ref.read(reviewViewModelProvider);
      final review = custom.Review(
        userId: currentUser.id,
        productId: productId,
        rating: state.rating,
        review: state.reviewText,
        isVerifiedPurchase: false,
        helpfulVotes: 0,
      );
      final success = await reviewViewModel.submitReview(review) != null;
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final reviewFormProvider =
    StateNotifierProvider<ReviewFormNotifier, ReviewFormState>(
      (ref) => ReviewFormNotifier(ref),
    );
