import 'dart:ui';

import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class OrderItem {
  final int productId;
  final int productVariantId;
  final String name;
  final double price;
  final int quantity;
  final Color color;
  final String size; // Added size field

  OrderItem({
    required this.productId,
    required this.productVariantId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.color,
    required this.size,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'] as int,
      productVariantId: json['product_variant_id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: json['quantity'] as int,
      color: Color(int.parse(json['color'].replaceFirst('#', '0xFF'))),
      size: json['size'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_variant_id': productVariantId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'color': colorToHex(color),
      'size': size,
    };
  }

  OrderItem copyWith({
    int? productId,
    int? productVariantId,
    String? name,
    double? price,
    int? quantity,
    Color? color,
    String? size,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      color: color ?? this.color,
      size: size ?? this.size,
    );
  }
}
