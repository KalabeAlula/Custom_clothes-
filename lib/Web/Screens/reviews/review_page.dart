import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:custom_ware_clothes/model/review.dart';
import 'package:custom_ware_clothes/View/ReviewView.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';
import 'package:custom_ware_clothes/utils/navigation_helper.dart';

final reviewProvider = FutureProvider<List<Review>>((ref) async {
  final reviewView = Reviewview();
  final allReviews = await reviewView.getTopReviews();
  return allReviews;
});

/// Provider for fetching all products available for review
final reviewableProductsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];

  final reviewView = Reviewview();
  // Get all products
  final allProducts = await reviewView.getAllProductsForReview();

  // Get products user has already reviewed
  final existingReviews = await Supabase.instance.client
      .from('reviews')
      .select('product_id')
      .eq('user_id', user.id);

  final reviewedProductIds =
      (existingReviews as List<dynamic>)
          .map((r) => r['product_id'] as int)
          .toSet();

  // Filter out already reviewed products
  return allProducts
      .where((p) => !reviewedProductIds.contains(p['id'] as int))
      .toList();
});

/// Provider for fetching all user's purchased products
final purchasedProductsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];

  final reviewView = Reviewview();
  return await reviewView.getUserPurchasedProducts(user.id);
});

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  final _formKey = GlobalKey<FormState>();
  final _reviewController = TextEditingController();
  int _rating = 0;
  int? _selectedProductId;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Check if we were passed a product ID in the arguments
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('preselectedProductId')) {
      final productId = args['preselectedProductId'] as int;
      setState(() {
        _selectedProductId = productId;
      });
    }
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedProductId == null) {
        _showSnackBar('Please select a product to review', isError: true);
        return;
      }

      if (_rating == 0) {
        _showSnackBar('Please select a rating', isError: true);
        return;
      }

      setState(() {
        _isSubmitting = true;
      });

      try {
        final user = Supabase.instance.client.auth.currentUser;
        if (user == null) {
          _showSnackBar(
            'You must be logged in to submit a review',
            isError: true,
          );
          setState(() {
            _isSubmitting = false;
          });
          return;
        }

        final reviewView = Reviewview();

        // Check if user has already reviewed this product
        final hasReviewed = await reviewView.hasUserReviewedProduct(
          user.id,
          _selectedProductId!,
        );

        if (hasReviewed) {
          _showSnackBar(
            'You have already reviewed this product',
            isError: true,
          );
          setState(() {
            _isSubmitting = false;
          });
          return;
        }

        // Check if this is a verified purchase
        final hasPurchased = await reviewView.hasUserPurchasedProduct(
          user.id,
          _selectedProductId!,
        );

        final review = Review(
          userId: user.id,
          productId: _selectedProductId!,
          rating: _rating,
          review: _reviewController.text,
          isVerifiedPurchase: hasPurchased,
        );

        final result = await reviewView.submitReview(review);
        if (result != null) {
          _showSnackBar(
            'Review submitted successfully! Thank you for your feedback.',
            isError: false,
          );
          _reviewController.clear();
          setState(() {
            _rating = 0;
            _selectedProductId = null;
          });
          // Refresh the reviews list and reviewable products
          ref.invalidate(reviewProvider);
          ref.invalidate(reviewableProductsProvider);
        } else {
          _showSnackBar(
            'Failed to submit review. Please try again.',
            isError: true,
          );
        }
      } catch (e) {
        _showSnackBar('Error: ${e.toString()}', isError: true);
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsyncValue = ref.watch(reviewProvider);
    final reviewableProductsAsync = ref.watch(reviewableProductsProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;
    final isMobile = ResponsiveUtils.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: isMobile ? null : const AppDrawer(),
      endDrawer: const CartDrawer(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(isDesktop)),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 1200 : double.infinity,
                ),
                child: Padding(
                  padding: EdgeInsets.all(isDesktop ? 32.0 : 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildReviewsSection(reviewsAsyncValue, isDesktop),
                      const SizedBox(height: 32),
                      _buildReviewFormSection(
                        reviewableProductsAsync,
                        isDesktop,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 32 : 24),
      color: Colors.white,
      child: Column(
        children: [
          Text(
            'Customer Reviews',
            style: TextStyle(
              fontSize: isDesktop ? 32 : 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Share your experience with our products',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: isDesktop ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(
    AsyncValue<List<Review>> reviewsAsyncValue,
    bool isDesktop,
  ) {
    return Container(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Reviews',
            style: TextStyle(
              fontSize: isDesktop ? 20 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          reviewsAsyncValue.when(
            data: (reviews) {
              if (reviews.isEmpty) {
                return _buildEmptyReviewsState();
              }
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length > 5 ? 5 : reviews.length,
                separatorBuilder: (_, __) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  return ReviewCard(review: reviews[index]);
                },
              );
            },
            loading:
                () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
            error:
                (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Text(
                      'Error loading reviews',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyReviewsState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(Icons.star_border, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No reviews yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Be the first to share your experience!',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewFormSection(
    AsyncValue<List<Map<String, dynamic>>> reviewableProductsAsync,
    bool isDesktop,
  ) {
    final user = Supabase.instance.client.auth.currentUser;
    final isLoggedIn = user != null;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 24 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Write a Review',
              style: TextStyle(
                fontSize: isDesktop ? 20 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (!isLoggedIn)
              _buildLoginPrompt()
            else
              reviewableProductsAsync.when(
                data: (products) {
                  if (products.isEmpty) {
                    return _buildNoPurchasesState();
                  }
                  return _buildReviewForm(products, isDesktop);
                },
                loading:
                    () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                error:
                    (error, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          'Error loading products',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(Icons.login, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Login Required',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Please log in to submit a review',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => NavigationHelper.goToLogin(context),
              child: const Text('Log In'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoPurchasesState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(Icons.check_circle_outline, size: 48, color: Colors.green),
            const SizedBox(height: 16),
            const Text(
              'All Caught Up!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'You\'ve reviewed all available products',
              style: TextStyle(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewForm(List<Map<String, dynamic>> products, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Product',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          value: _selectedProductId,
          decoration: const InputDecoration(
            hintText: 'Choose a product to review',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          items:
              products.map((product) {
                return DropdownMenuItem<int>(
                  value: product['id'] as int,
                  child: Text(product['name'] as String),
                );
              }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedProductId = value;
            });
          },
        ),
        const SizedBox(height: 20),
        const Text(
          'Your Rating',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        _buildStarRating(),
        const SizedBox(height: 20),
        const Text(
          'Your Review',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _reviewController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Share your experience...',
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.all(12),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your review';
            }
            if (value.trim().length < 10) {
              return 'Review must be at least 10 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _submitReview,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child:
                _isSubmitting
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Text('Submit Review'),
          ),
        ),
      ],
    );
  }

  Widget _buildStarRating() {
    return Row(
      children: List.generate(5, (index) {
        final isSelected = index < _rating;
        return GestureDetector(
          onTap: () {
            setState(() {
              _rating = index + 1;
            });
          },
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              isSelected ? Icons.star : Icons.star_border,
              color: isSelected ? Colors.amber : Colors.grey,
              size: 32,
            ),
          ),
        );
      }),
    );
  }
}

class ReviewCard extends StatelessWidget {
  final Review review;

  const ReviewCard({Key? key, required this.review}) : super(key: key);

  String _getDisplayName() {
    if (review.userName != null && review.userName!.isNotEmpty) {
      return review.userName!;
    }
    if (review.userEmail != null) {
      // Show first part of email before @
      final emailParts = review.userEmail!.split('@');
      return emailParts.isNotEmpty ? emailParts[0] : 'Anonymous';
    }
    return 'Anonymous';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.grey[300],
                child: Icon(Icons.person, color: Colors.grey[600]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getDisplayName(),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _formatDate(review.createdAt),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (review.isVerifiedPurchase == true)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Verified',
                    style: TextStyle(fontSize: 11, color: Colors.green),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < review.rating ? Icons.star : Icons.star_border,
                color: index < review.rating ? Colors.amber : Colors.grey,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(review.review, style: TextStyle(color: Colors.grey[800])),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}
