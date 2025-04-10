import 'package:flutter/src/widgets/basic.dart';
import 'package:flutter/src/widgets/framework.dart';

class User {
  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final String? address;
  final DateTime? createdAt;
  final String? role;
  final DateTime? lastLogin;

  User({
    required this.id,
    this.email,
    this.fullName,
    this.phone,
    this.address,
    this.createdAt,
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
      email: json['email'] as String?,
      fullName: json['fullname'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : null,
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
      'fullname': fullName,
      'phone': phone,
      'address': address,
      'created_at': createdAt?.toIso8601String(),
      'role': role,
      'last_login': lastLogin?.toIso8601String(),
    };
  }

  when({
    required RenderObjectWidget Function(dynamic user) data,
    required Padding Function() loading,
    required Padding Function(dynamic error, dynamic stack) error,
  }) {}
}
