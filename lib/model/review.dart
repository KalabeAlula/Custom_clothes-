class Review {
  final String id;
  final String userId;
  final int productId;
  final int rating;
  final String review;
  final DateTime createdAt;
  final bool? isVerifiedPurchase;
  final int? helpfulVotes;
  final String? userName;
  final String? userEmail;

  Review({
    this.id = '', // Default for new entries; will be overwritten by Supabase
    required this.userId,
    required this.productId,
    required this.rating,
    required this.review,
    DateTime? createdAt, // Optional, defaults to now
    this.isVerifiedPurchase,
    this.helpfulVotes,
    this.userName,
    this.userEmail,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Review.fromJson(Map<String, dynamic> json) {
    // Extract user info if available from join
    String? userName;
    String? userEmail;
    if (json['users'] != null) {
      final userInfo = json['users'] as Map<String, dynamic>;
      userName = userInfo['full_name'] as String?;
      userEmail = userInfo['email'] as String?;
    }

    return Review(
      id: json['id'].toString(), // Convert to String to handle UUID
      userId: json['user_id'] as String,
      productId: json['product_id'] as int,
      rating: json['rating'] as int,
      review: json['review'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      isVerifiedPurchase: json['is_verified_purchase'] as bool?,
      helpfulVotes: json['helpful_votes'] as int?,
      userName: userName,
      userEmail: userEmail,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'product_id': productId,
      'rating': rating,
      'review': review,
      'created_at': createdAt.toIso8601String(),
      'is_verified_purchase': isVerifiedPurchase,
      'helpful_votes': helpfulVotes,
    };
  }

  Review copyWith({
    String? id,
    String? userId,
    int? productId,
    int? rating,
    String? review,
    DateTime? createdAt,
    bool? isVerifiedPurchase,
    int? helpfulVotes,
    String? userName,
    String? userEmail,
  }) {
    return Review(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      createdAt: createdAt ?? this.createdAt,
      isVerifiedPurchase: isVerifiedPurchase ?? this.isVerifiedPurchase,
      helpfulVotes: helpfulVotes ?? this.helpfulVotes,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
    );
  }
}
