import 'package:flutter/material.dart';

class CustomLogo {
  final String id;
  final String userId;
  final String? orderId;
  final String fileName;
  final String publicUrl;
  final bool isPaid;
  final DateTime createdAt;
  final double? positionX;
  final double? positionY;
  final double? width;
  final double? height;

  CustomLogo({
    required this.id,
    required this.userId,
    this.orderId,
    required this.fileName,
    required this.publicUrl,
    required this.isPaid,
    required this.createdAt,
    this.positionX,
    this.positionY,
    this.width,
    this.height,
  });

  factory CustomLogo.fromJson(Map<String, dynamic> json) {
    return CustomLogo(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      orderId: json['order_id'] != null ? json['order_id'].toString() : null,
      fileName: json['file_name'] as String,
      publicUrl: json['public_url'] as String,
      isPaid: json['is_paid'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      positionX: (json['position_x'] as num?)?.toDouble(),
      positionY: (json['position_y'] as num?)?.toDouble(),
      width: (json['width'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'order_id': orderId,
      'file_name': fileName,
      'public_url': publicUrl,
      'is_paid': isPaid,
      'created_at': createdAt.toIso8601String(),
      'position_x': positionX,
      'position_y': positionY,
      'width': width,
      'height': height,
    };
  }

  CustomLogo copyWith({
    String? id,
    String? userId,
    String? orderId,
    String? fileName,
    String? publicUrl,
    bool? isPaid,
    DateTime? createdAt,
    double? positionX,
    double? positionY,
    double? width,
    double? height,
  }) {
    return CustomLogo(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      orderId: orderId ?? this.orderId,
      fileName: fileName ?? this.fileName,
      publicUrl: publicUrl ?? this.publicUrl,
      isPaid: isPaid ?? this.isPaid,
      createdAt: createdAt ?? this.createdAt,
      positionX: positionX ?? this.positionX,
      positionY: positionY ?? this.positionY,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}
