import 'dart:ui';

import 'package:custom_ware_clothes/model/product.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class CartItem {
  final int id;
  final Product product;
  final int productVariantId;
  final int quantity;
  final double? customPrice;
  final String userId;
  final Color color; // Added color field
  final String size; // Added size field

  CartItem({
    required this.id,
    required this.product,
    required this.productVariantId,
    this.quantity = 1,
    this.customPrice,
    required this.userId,
    required this.color,
    required this.size,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    try {
      return CartItem(
        id: json['id'] as int,
        product: Product.fromJson(json['product'] as Map<String, dynamic>),
        productVariantId: json['product_variant_id'] as int,
        quantity: json['quantity'] as int,
        customPrice: json['custom_price']?.toDouble(),
        userId: json['user_id'] as String,
        color: Color(
          int.parse(
            (json['product_variants']['color'] as String).replaceFirst(
              '#',
              '0xFF',
            ),
          ),
        ),
        size: json['product_variants']['size'] as String,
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
      'user_id': userId,
      'color': colorToHex(color), // Include color in JSON
      'size': size, // Include size in JSON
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
    String? userId,
    Color? color,
    String? size,
  }) {
    return CartItem(
      id: id ?? this.id,
      product: product ?? this.product,
      productVariantId: productVariantId ?? this.productVariantId,
      quantity: quantity ?? this.quantity,
      customPrice: customPrice ?? this.customPrice,
      userId: userId ?? this.userId,
      color: color ?? this.color,
      size: size ?? this.size,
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
