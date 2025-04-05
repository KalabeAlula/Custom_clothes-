import 'dart:ui';

class User {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String address;
  final DateTime createdAt;
  final String? role;
  final DateTime? lastLogin;

  User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.createdAt,
    this.role,
    this.lastLogin,
  });

  User copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    String? address,
    DateTime? createdAt,
    String? role,
    DateTime? lastLogin,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      role: role ?? this.role,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      role: json['role'] as String?,
      lastLogin:
          json['last_login'] != null
              ? DateTime.parse(json['last_login'] as String)
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'address': address,
      'created_at': createdAt.toIso8601String(),
      'role': role,
      'last_login': lastLogin?.toIso8601String(),
    };
  }
}

class Product {
  final int id;
  final String name;
  final List<Color> availableColors;
  final String description;
  final double price;
  final List<String> sizes;
  final String imageUrl;
  final DateTime createdAt;
  final String? category; // This will now be the category name (not ID)
  final int? stockQuantity;

  Product({
    required this.id,
    required this.name,
    required this.availableColors,
    required this.description,
    required this.price,
    required this.sizes,
    required this.imageUrl,
    required this.createdAt,
    this.category,
    this.stockQuantity,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      final colorsList = _parseColors(json['available_colors']);
      final sizesList = _parseSizes(json['sizes']);

      return Product(
        id: json['id'] as int,
        name: json['name'] as String,
        availableColors: colorsList,
        description: json['description'] as String,
        price: _parsePrice(json['price']),
        sizes: sizesList,
        imageUrl: json['image_url'] as String,
        createdAt: _parseDateTime(json['created_at']),
        category: json['category'] as String?,
        stockQuantity: json['stock_quantity'] as int?,
      );
    } catch (e) {
      throw FormatException('Failed to parse Product: $e');
    }
  }

  static List<Color> _parseColors(dynamic colorsData) {
    if (colorsData is List) {
      return colorsData.map((color) {
        if (color is String) {
          return _parseColorFromHex(color);
        }
        throw FormatException('Invalid color format');
      }).toList();
    } else if (colorsData is Map) {
      return colorsData.values.map((color) {
        if (color is String) {
          return _parseColorFromHex(color);
        }
        throw FormatException('Invalid color format');
      }).toList();
    }
    return [];
  }

  static Color _parseColorFromHex(String hex) {
    try {
      final hexCode = hex.replaceFirst('#', '').padLeft(8, 'f');
      return Color(int.parse(hexCode, radix: 16));
    } catch (e) {
      throw FormatException('Invalid color hex: $hex');
    }
  }

  static List<String> _parseSizes(dynamic sizesData) {
    if (sizesData is List) {
      return sizesData.map((size) => size.toString()).toList();
    } else if (sizesData != null) {
      return [sizesData.toString()];
    }
    return [];
  }

  static double _parsePrice(dynamic price) {
    if (price is num) {
      return price.toDouble();
    } else if (price is String) {
      return double.tryParse(price) ?? 0.0;
    }
    return 0.0;
  }

  static DateTime _parseDateTime(dynamic date) {
    if (date is String) {
      return DateTime.tryParse(date) ?? DateTime.now();
    } else if (date is int) {
      return DateTime.fromMillisecondsSinceEpoch(date);
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'available_colors': availableColors.map((c) => c.toHex()).toList(),
      'description': description,
      'price': price,
      'sizes': sizes,
      'image_url': imageUrl,
      'created_at': createdAt.toIso8601String(),
      'category': category,
      'stock_quantity': stockQuantity,
    };
  }

  Product copyWith({
    int? id,
    String? name,
    List<Color>? availableColors,
    String? description,
    double? price,
    List<String>? sizes,
    String? imageUrl,
    DateTime? createdAt,
    String? category,
    int? stockQuantity,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      availableColors: availableColors ?? this.availableColors,
      description: description ?? this.description,
      price: price ?? this.price,
      sizes: sizes ?? this.sizes,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      category: category ?? this.category,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  bool get isOutOfStock => stockQuantity != null && stockQuantity! <= 0;

  bool hasSize(String size) => sizes.contains(size);

  bool hasColor(Color color) => availableColors.contains(color);

  @override
  String toString() => 'Product(id: $id, name: $name, price: $formattedPrice)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class ProductVariant {
  final int id;
  final int productId;
  final Color color;
  final String size;
  final int stockQuantity;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProductVariant({
    required this.id,
    required this.productId,
    required this.color,
    required this.size,
    required this.stockQuantity,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] as int,
      productId: json['product_id'] as int,
      color: Color(int.parse(json['color'].replaceFirst('#', '0xFF'))),
      size: json['size'] as String,
      stockQuantity: json['stock_quantity'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'color': color.toHex(),
      'size': size,
      'stock_quantity': stockQuantity,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ProductVariant copyWith({
    int? id,
    int? productId,
    Color? color,
    String? size,
    int? stockQuantity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      color: color ?? this.color,
      size: size ?? this.size,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() =>
      'ProductVariant(id: $id, productId: $productId, color: ${color.toHex()}, size: $size)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductVariant &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class CartItem {
  final int id; // Changed to int to match Supabase schema
  final Product product;
  final int productVariantId; // Reference to ProductVariant
  final int quantity;
  final double? customPrice;

  CartItem({
    required this.id,
    required this.product,
    required this.productVariantId,
    this.quantity = 1,
    this.customPrice,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    try {
      return CartItem(
        id: json['id'] as int,
        product: Product.fromJson(json['product'] as Map<String, dynamic>),
        productVariantId: json['product_variant_id'] as int,
        quantity: json['quantity'] as int,
        customPrice: json['custom_price']?.toDouble(),
      );
    } catch (e) {
      throw FormatException('Failed to parse CartItem: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product.toJson(),
      'product_variant_id': productVariantId,
      'quantity': quantity,
      'custom_price': customPrice,
    };
  }

  double get price => customPrice ?? product.price;

  double get totalPrice => price * quantity;

  String get formattedTotalPrice => '\$${totalPrice.toStringAsFixed(2)}';

  CartItem copyWith({
    int? id,
    Product? product,
    int? productVariantId,
    int? quantity,
    double? customPrice,
  }) {
    return CartItem(
      id: id ?? this.id,
      product: product ?? this.product,
      productVariantId: productVariantId ?? this.productVariantId,
      quantity: quantity ?? this.quantity,
      customPrice: customPrice ?? this.customPrice,
    );
  }

  @override
  String toString() =>
      'CartItem(id: $id, product: ${product.name}, variantId: $productVariantId, qty: $quantity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          product == other.product &&
          productVariantId == other.productVariantId;

  @override
  int get hashCode =>
      id.hashCode ^ product.hashCode ^ productVariantId.hashCode;
}

class Order {
  final int id;
  final String userId;
  final String email;
  final String fullName;
  final List<OrderItem> items;
  final double totalPrice;
  final String status;
  final String paymentStatus;
  final String chapaTxRef;
  final DateTime? orderDate;
  final String? shippingAddress;

  Order({
    required this.id,
    required this.userId,
    required this.email,
    required this.fullName,
    required this.items,
    required this.totalPrice,
    required this.status,
    required this.paymentStatus,
    required this.chapaTxRef,
    this.orderDate,
    this.shippingAddress,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      items:
          (json['items'] as List<dynamic>)
              .map((item) => OrderItem.fromJson(item))
              .toList(),
      totalPrice: (json['total_price'] as num).toDouble(),
      status: json['status'] as String,
      paymentStatus: json['payment_status'] as String,
      chapaTxRef: json['chapa_tx_ref'] as String,
      orderDate:
          json['order_date'] != null
              ? DateTime.parse(json['order_date'] as String)
              : null,
      shippingAddress: json['shipping_address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'email': email,
      'full_name': fullName,
      'items': items.map((item) => item.toJson()).toList(),
      'total_price': totalPrice,
      'status': status,
      'payment_status': paymentStatus,
      'chapa_tx_ref': chapaTxRef,
      'order_date': orderDate?.toIso8601String(),
      'shipping_address': shippingAddress,
    };
  }

  Order copyWith({
    int? id,
    String? userId,
    String? email,
    String? fullName,
    List<OrderItem>? items,
    double? totalPrice,
    String? status,
    String? paymentStatus,
    String? chapaTxRef,
    DateTime? orderDate,
    String? shippingAddress,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      items: items ?? this.items,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      chapaTxRef: chapaTxRef ?? this.chapaTxRef,
      orderDate: orderDate ?? this.orderDate,
      shippingAddress: shippingAddress ?? this.shippingAddress,
    );
  }
}

class Payment {
  final int id;
  final String userId;
  final int orderId;
  final double amount;
  final String orderNumber;
  final String status;
  final String chapaTxRef;
  final DateTime createdAt;
  final String? paymentMethod;

  Payment({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.amount,
    required this.orderNumber,
    required this.status,
    required this.chapaTxRef,
    required this.createdAt,
    this.paymentMethod,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      orderId: json['order_id'] as int,
      amount: (json['amount'] as num).toDouble(),
      orderNumber: json['order_number'] as String,
      status: json['status'] as String,
      chapaTxRef: json['chapa_tx_ref'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      paymentMethod: json['payment_method'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'order_id': orderId,
      'amount': amount,
      'order_number': orderNumber,
      'status': status,
      'chapa_tx_ref': chapaTxRef,
      'created_at': createdAt.toIso8601String(),
      'payment_method': paymentMethod,
    };
  }

  Payment copyWith({
    int? id,
    String? userId,
    int? orderId,
    double? amount,
    String? orderNumber,
    String? status,
    String? chapaTxRef,
    DateTime? createdAt,
    String? paymentMethod,
  }) {
    return Payment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      orderNumber: orderNumber ?? this.orderNumber,
      status: status ?? this.status,
      chapaTxRef: chapaTxRef ?? this.chapaTxRef,
      createdAt: createdAt ?? this.createdAt,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

class Review {
  final int id;
  final String userId;
  final int productId;
  final int rating;
  final String review;
  final DateTime createdAt;
  final bool? isVerifiedPurchase;
  final int? helpfulVotes;

  Review({
    this.id = -1, // Default for new entries; will be overwritten by Supabase
    required this.userId,
    required this.productId,
    required this.rating,
    required this.review,
    DateTime? createdAt, // Optional, defaults to now
    this.isVerifiedPurchase,
    this.helpfulVotes,
  }) : createdAt = createdAt ?? DateTime.now();

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] as int,
      userId: json['user_id'] as String,
      productId: json['product_id'] as int,
      rating: json['rating'] as int,
      review: json['review'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      isVerifiedPurchase: json['is_verified_purchase'] as bool?,
      helpfulVotes: json['helpful_votes'] as int?,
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
    int? id,
    String? userId,
    int? productId,
    int? rating,
    String? review,
    DateTime? createdAt,
    bool? isVerifiedPurchase,
    int? helpfulVotes,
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
    );
  }
}

class OrderItem {
  final int productId;
  final int productVariantId;
  final String name;
  final double price;
  final int quantity;

  OrderItem({
    required this.productId,
    required this.productVariantId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'] as int,
      productVariantId: json['product_variant_id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_variant_id': productVariantId,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  OrderItem copyWith({
    int? productId,
    int? productVariantId,
    String? name,
    double? price,
    int? quantity,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }
}

class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('id') && json.containsKey('name')) {
      return Category(id: json['id'] as int, name: json['name'] as String);
    } else {
      throw ArgumentError('Invalid JSON data for Category');
    }
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }

  Category copyWith({int? id, String? name}) {
    return Category(id: id ?? this.id, name: name ?? this.name);
  }
}

extension ColorExtensions on Color {
  String toHex() => '#${value.toRadixString(16).padLeft(8, '0').substring}(2)}';
  String toHexWithoutAlpha() =>
      '#${value.toRadixString(16).padLeft(6, '0').substring(2)}';
  String toHexWithAlpha() =>
      '#${value.toRadixString(16).padLeft(8, '0').substring(2)}';
}
