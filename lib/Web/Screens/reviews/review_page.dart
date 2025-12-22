import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:custom_ware_clothes/model/review.dart';
import 'package:custom_ware_clothes/View/ReviewView.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';
import 'dart:async';

final reviewProvider = FutureProvider<List<Review>>((ref) async {
  final reviewView = Reviewview();
  // Get top-rated reviews (5-star reviews)
  final allReviews = await reviewView.getTopReviews();
  return allReviews;
});

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  final _formKey = GlobalKey<FormState>();
  final _reviewController = TextEditingController();
  int _rating = 5;
  int _selectedProductId = 1; // Default product ID
  bool _isSubmitting = false;
  Timer? _carouselTimer;
  int _currentReviewIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    // Start carousel timer
    _carouselTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      final reviews = ref.read(reviewProvider).value ?? [];
      if (reviews.isNotEmpty) {
        _currentReviewIndex = (_currentReviewIndex + 1) % reviews.length;
        _pageController.animateToPage(
          _currentReviewIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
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
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      try {
        final user = Supabase.instance.client.auth.currentUser;
        if (user == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You must be logged in to submit a review'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() {
            _isSubmitting = false;
          });
          return;
        }

        final reviewView = Reviewview();

        // Check if the user has purchased this product
        final hasPurchased = await reviewView.hasUserPurchasedProduct(
          user.id,
          _selectedProductId,
        );

        if (!hasPurchased) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('You can only review products you have purchased'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() {
            _isSubmitting = false;
          });
          return;
        }

        final review = Review(
          userId: user.id,
          productId: _selectedProductId,
          rating: _rating,
          review: _reviewController.text,
          isVerifiedPurchase: true, // Always true since we've verified purchase
        );

        final result = await reviewView.submitReview(review);
        if (result != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Review submitted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          _reviewController.clear();
          _rating = 5;
          ref.invalidate(reviewProvider); // Refresh the reviews list
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to submit review. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsyncValue = ref.watch(reviewProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 800;

    // Check if we're in mobile view - hide drawer since bottom nav bar handles navigation
    final isMobile = ResponsiveUtils.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      // Only show drawer on desktop - mobile uses bottom nav bar
      drawer: isMobile ? null : const AppDrawer(),
      endDrawer: const CartDrawer(),
      body: Column(
        children: [
          // App bar style header
          Container(
            width: double.infinity,
            color: Colors.red[200],
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Customer Reviews',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isDesktop ? 24 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // LandingNavBar at the top of the body
          const LandingNavBar(),

          // Rest of the content wrapped in Expanded and SingleChildScrollView
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 1200 : double.infinity,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 32.0 : 16.0,
                      vertical: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // Top Reviews Carousel Section
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.star,
                                    color: Colors.amber[700],
                                    size: 24,
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Top Customer Reviews',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              reviewsAsyncValue.when(
                                data: (reviews) {
                                  if (reviews.isEmpty) {
                                    return const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(20.0),
                                        child: Text(
                                          'No reviews yet. Be the first to share your experience!',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  return SizedBox(
                                    height: isDesktop ? 240 : 220,
                                    child: PageView.builder(
                                      controller: _pageController,
                                      itemCount: reviews.length,
                                      onPageChanged: (index) {
                                        setState(() {
                                          _currentReviewIndex = index;
                                        });
                                      },
                                      itemBuilder: (context, index) {
                                        final review = reviews[index];
                                        return ReviewCard(
                                          review: review,
                                          isDesktop: isDesktop,
                                        );
                                      },
                                    ),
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
                                          style: const TextStyle(
                                            color: Colors.red,
                                          ),
                                        ),
                                      ),
                                    ),
                              ),

                              // Carousel indicators
                              reviewsAsyncValue.maybeWhen(
                                data: (reviews) {
                                  if (reviews.isEmpty)
                                    return const SizedBox.shrink();

                                  return Padding(
                                    padding: const EdgeInsets.only(top: 16.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(
                                        reviews.length,
                                        (index) => Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          width: 10,
                                          height: 10,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color:
                                                _currentReviewIndex == index
                                                    ? Colors.red[200]
                                                    : Colors.grey[300],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                orElse: () => const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),

                        // Submit Review Form Section
                        Container(
                          padding: EdgeInsets.all(isDesktop ? 32 : 24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Share Your Experience',
                                  style: TextStyle(
                                    fontSize: isDesktop ? 26 : 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: isDesktop ? 32 : 24),

                                // Product Selection Dropdown
                                DropdownButtonFormField<int>(
                                  decoration: InputDecoration(
                                    labelText: 'Select Product',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[50],
                                  ),
                                  value: _selectedProductId,
                                  items: const [
                                    DropdownMenuItem(
                                      value: 1,
                                      child: Text('Custom T-Shirt'),
                                    ),
                                    DropdownMenuItem(
                                      value: 2,
                                      child: Text('Custom Jacket'),
                                    ),
                                    DropdownMenuItem(
                                      value: 3,
                                      child: Text('Custom Pants'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedProductId = value!;
                                    });
                                  },
                                ),

                                const SizedBox(height: 24),

                                // Notice about purchase requirement
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.blue[200]!,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        color: Colors.blue[700],
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'You can only review products that you have purchased. The system will verify your purchase history before submitting.',
                                          style: TextStyle(
                                            color: Colors.blue[700],
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 24),

                                // --- FIX START ---
                                // Star Rating
                                // Replaced Row with Wrap to prevent overflow on small screens.
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 4.0, // Horizontal space
                                  runSpacing: 4.0, // Vertical space if it wraps
                                  children: [
                                    const Text(
                                      'Rating: ',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: List.generate(5, (index) {
                                        return IconButton(
                                          // Reduced padding and added constraints to make the button more compact
                                          padding: const EdgeInsets.all(2.0),
                                          constraints: const BoxConstraints(),
                                          icon: Icon(
                                            index < _rating
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: Colors.amber,
                                            // Slightly reduced size for mobile
                                            size: isDesktop ? 36 : 30,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _rating = index + 1;
                                            });
                                          },
                                        );
                                      }),
                                    ),
                                  ],
                                ),

                                // --- FIX END ---
                                const SizedBox(height: 24),

                                // Review Text Area
                                TextFormField(
                                  controller: _reviewController,
                                  maxLines: isDesktop ? 7 : 5,
                                  decoration: InputDecoration(
                                    labelText: 'Your Review',
                                    alignLabelWithHint: true,
                                    hintText:
                                        'Share your experience with our product...',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey[50],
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

                                // Submit Button
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed:
                                        _isSubmitting ? null : _submitReview,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red[200],
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                        vertical: isDesktop ? 20 : 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child:
                                        _isSubmitting
                                            ? const CircularProgressIndicator(
                                              color: Colors.white,
                                            )
                                            : Text(
                                              'Submit Review',
                                              style: TextStyle(
                                                fontSize: isDesktop ? 18 : 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewCard extends StatelessWidget {
  final Review review;
  final bool isDesktop;

  const ReviewCard({Key? key, required this.review, required this.isDesktop})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(isDesktop ? 20.0 : 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.grey[200],
                  radius: isDesktop ? 22 : 18,
                  child: Icon(
                    FontAwesomeIcons.user,
                    color: Colors.grey,
                    size: isDesktop ? 20 : 18,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer ${review.userId.substring(0, 4)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: isDesktop ? 18 : 16,
                      ),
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
                        Icon(
                          Icons.verified,
                          size: 12,
                          color: Colors.green[700],
                        ),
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
                  index < review.rating ? Icons.star : Icons.star_outline,
                  color: Colors.amber,
                  size: isDesktop ? 24 : 20,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Text(
                review.review,
                style: TextStyle(fontSize: isDesktop ? 16 : 14, height: 1.5),
                maxLines: isDesktop ? 4 : 3,
                overflow: TextOverflow.ellipsis,
              ),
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
      ),
    );
  }
}
