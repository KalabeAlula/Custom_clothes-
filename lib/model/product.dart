import 'dart:ui';
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/utils/logger.dart'; // Import the logger

class Product {
  final int id;
  final String name;
  final List<Color> availableColors;
  final String description;
  final double price;
  final List<String> sizes;
  final String imageUrl;
  final DateTime createdAt;
  final String? category;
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

  // Add this factory constructor
  factory Product.create({
    required String name,
    required List<Color> availableColors,
    required String description,
    required double price,
    required List<String> sizes,
    required String imageUrl,
    String? category,
    int? stockQuantity,
  }) {
    return Product(
      id: 0, // Temporary; Supabase will assign
      name: name,
      availableColors: availableColors,
      description: description,
      price: price,
      sizes: sizes,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
      category: category,
      stockQuantity: stockQuantity,
    );
  }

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
    AppLogger.d('Raw colors data: $colorsData'); // Debug
    if (colorsData is List) {
      return colorsData.map((color) {
        if (color is String) {
          try {
            // Check if the color is a hex code or a color name
            if (color.startsWith('#')) {
              return _parseColorFromHex(color);
            } else {
              // Try to parse from the predefined Material color names
              final materialColors = {
                'Red': Colors.red,
                'Pink': Colors.pink,
                'Purple': Colors.purple,
                'Deep Purple': Colors.deepPurple,
                'Indigo': Colors.indigo,
                'Blue': Colors.blue,
                'Light Blue': Colors.lightBlue,
                'Cyan': Colors.cyan,
                'Teal': Colors.teal,
                'Green': Colors.green,
                'Light Green': Colors.lightGreen,
                'Lime': Colors.lime,
                'Yellow': Colors.yellow,
                'Amber': Colors.amber,
                'Orange': Colors.orange,
                'Deep Orange': Colors.deepOrange,
                'Brown': Colors.brown,
                'Grey': Colors.grey,
                'Blue Grey': Colors.blueGrey,
                'Black': Colors.black,
                'White': Colors.white,
              };

              // Check for color name with shade (e.g., "Red 500")
              if (color.contains(' ')) {
                final parts = color.split(' ');
                if (parts.length == 2) {
                  final baseName = parts[0];
                  final shade = parts[1];

                  if (materialColors.containsKey(baseName) &&
                      shade.endsWith('00') &&
                      shade.length <= 3) {
                    final baseColor = materialColors[baseName]!;
                    final shadeValue = int.tryParse(shade) ?? 500;

                    // Try to get the shade
                    if (baseColor is MaterialColor) {
                      return baseColor[shadeValue] ?? baseColor;
                    }
                  }
                }
              }

              // Return the base color if found, or grey as fallback
              return materialColors[color] ?? Colors.grey;
            }
          } catch (e) {
            AppLogger.e('Skipping invalid color: $color - Error: $e');
            return Colors.grey; // Fallback color
          }
        }
        AppLogger.d('Invalid color format (not a string): $color');
        return Colors.grey; // Fallback for non-string values
      }).toList();
    } else if (colorsData is Map) {
      return colorsData.values.map((color) {
        if (color is String) {
          try {
            // Check if the color is a hex code or a color name
            if (color.startsWith('#')) {
              return _parseColorFromHex(color);
            } else {
              // Try to parse from the predefined Material color names
              final materialColors = {
                'Red': Colors.red,
                'Pink': Colors.pink,
                'Purple': Colors.purple,
                'Deep Purple': Colors.deepPurple,
                'Indigo': Colors.indigo,
                'Blue': Colors.blue,
                'Light Blue': Colors.lightBlue,
                'Cyan': Colors.cyan,
                'Teal': Colors.teal,
                'Green': Colors.green,
                'Light Green': Colors.lightGreen,
                'Lime': Colors.lime,
                'Yellow': Colors.yellow,
                'Amber': Colors.amber,
                'Orange': Colors.orange,
                'Deep Orange': Colors.deepOrange,
                'Brown': Colors.brown,
                'Grey': Colors.grey,
                'Blue Grey': Colors.blueGrey,
                'Black': Colors.black,
                'White': Colors.white,
              };

              // Return the color if found, or grey as fallback
              return materialColors[color] ?? Colors.grey;
            }
          } catch (e) {
            AppLogger.e('Skipping invalid color: $color - Error: $e');
            return Colors.grey; // Fallback color
          }
        }
        AppLogger.d('Invalid color format (not a string): $color');
        return Colors.grey; // Fallback for non-string values
      }).toList();
    }
    AppLogger.d('No colors provided, returning empty list');
    return [];
  }

  static Color _parseColorFromHex(String hex) {
    try {
      AppLogger.d('Parsing color hex: $hex'); // Debug
      final hexCode = hex.replaceFirst('#', '').padLeft(8, 'f');
      return Color(int.parse(hexCode, radix: 16));
    } catch (e) {
      AppLogger.e('Failed to parse color hex: $hex - Error: $e');
      throw FormatException('Invalid color hex: $hex');
    }
  }

  static List<String> _parseSizes(dynamic sizesData) {
    AppLogger.d('Raw sizes data: $sizesData');
    if (sizesData is List) {
      return sizesData.map((size) => size.toString()).toList();
    } else if (sizesData is String) {
      // Handle the case where sizes comes as a JSON string like ["S","M","L","XL"]
      try {
        if (sizesData.startsWith('[') && sizesData.endsWith(']')) {
          // Remove the brackets and split by commas
          final cleaned = sizesData.substring(1, sizesData.length - 1);
          // Split by commas and clean up the quotes
          return cleaned
              .split(',')
              .map((s) => s.trim().replaceAll('"', '').replaceAll("'", ''))
              .where((s) => s.isNotEmpty)
              .toList();
        }
        // If it's not a JSON array string, return it as a single element
        return [sizesData];
      } catch (e) {
        AppLogger.e('Error parsing sizes string: $e');
        return [sizesData];
      }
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
      'available_colors': availableColors.map((c) => c.colorName).toList(),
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
