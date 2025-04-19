import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/model/review.dart';
import 'package:custom_ware_clothes/View/ReviewView.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final productReviewsProvider = FutureProvider.family<List<Review>, int>((
  ref,
  productId,
) async {
  final reviewView = Reviewview();
  final reviews = await reviewView.getProductReviews(productId);
  return reviews;
});

class ProductReviews extends ConsumerWidget {
  final int productId;

  const ProductReviews({Key? key, required this.productId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsyncValue = ref.watch(productReviewsProvider(productId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Customer Reviews',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red[200],
              ),
            ),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final user = Supabase.instance.client.auth.currentUser;
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please log in to write a review'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Check if the user has purchased this product
                    final reviewView = Reviewview();
                    final hasPurchased = await reviewView
                        .hasUserPurchasedProduct(user.id, productId);

                    if (!hasPurchased) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'You can only review products you have purchased',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Navigate to reviews page with this product pre-selected
                    Navigator.pushNamed(
                      context,
                      '/reviews',
                      arguments: {'preselectedProductId': productId},
                    );
                  },
                  icon: const Icon(Icons.rate_review),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[200],
                    foregroundColor: Colors.white,
                  ),
                  label: const Text('Write Review'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/reviews',
                      arguments: {'preselectedProductId': productId},
                    );
                  },
                  child: Text(
                    'View All',
                    style: TextStyle(
                      color: Colors.red[200],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        reviewsAsyncValue.when(
          data: (reviews) {
            if (reviews.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  children: [
                    Icon(FontAwesomeIcons.star, color: Colors.grey, size: 24),
                    SizedBox(height: 16),
                    Text(
                      'No reviews yet',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Be the first to review this product',
                      style: TextStyle(color: Colors.grey),
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              );
            }

            return Column(
              children: [
                // Average rating
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _calculateAverageRating(reviews).toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(5, (index) {
                              return Icon(
                                index < _calculateAverageRating(reviews).floor()
                                    ? Icons.star
                                    : index < _calculateAverageRating(reviews)
                                    ? Icons.star_half
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 24,
                              );
                            }),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Based on ${reviews.length} ${reviews.length == 1 ? 'review' : 'reviews'}',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Top reviews
                ...reviews
                    .take(3) // Show only top 3 reviews
                    .map((review) => _buildReviewItem(review))
                    .toList(),

                if (reviews.length > 3)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Center(
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/reviews');
                        },
                        icon: Icon(Icons.more_horiz, color: Colors.red[200]),
                        label: Text(
                          'See more reviews',
                          style: TextStyle(
                            color: Colors.red[200],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
          loading:
              () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              ),
          error:
              (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Text(
                    'Error loading reviews: ${error.toString()}',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
        ),
      ],
    );
  }

  Widget _buildReviewItem(Review review) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.grey[200],
                child: const Icon(
                  FontAwesomeIcons.user,
                  color: Colors.grey,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer ${review.userId.substring(0, 4)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
              const Spacer(),
              if (review.isVerifiedPurchase == true)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.verified, size: 12, color: Colors.green[700]),
                      const SizedBox(width: 4),
                      Text(
                        'Verified',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < review.rating ? Icons.star : Icons.star_border,
                color: Colors.amber,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            review.review,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '${review.helpfulVotes ?? 0} people found this helpful',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _calculateAverageRating(List<Review> reviews) {
    if (reviews.isEmpty) return 0;
    final sum = reviews.fold(0, (total, review) => total + review.rating);
    return sum / reviews.length;
  }
}
