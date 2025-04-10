import 'dart:ui';

import 'package:custom_ware_clothes/utils/colors.dart';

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
