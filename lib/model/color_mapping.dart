import 'package:flutter/material.dart';

class ColorMapping {
  final int id;
  final int colorValue;
  final String colorName;

  ColorMapping({
    required this.id,
    required this.colorValue,
    required this.colorName,
  });

  factory ColorMapping.fromJson(Map<String, dynamic> json) {
    return ColorMapping(
      id: json['id'] as int,
      colorValue: json['color_value'] as int,
      colorName: json['color_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'color_value': colorValue, 'color_name': colorName};
  }

  Color get color => Color(colorValue);
}
