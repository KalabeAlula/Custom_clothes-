import 'dart:ui';
import 'package:flutter/material.dart';

extension ColorExtensions on Color {
  // Fixed: Use toUnsigned(32) to ensure consistent hex output across platforms
  // and toLowerCase() for consistent comparison
  String toHex() =>
      '#${value.toUnsigned(32).toRadixString(16).padLeft(8, '0').substring(2).toLowerCase()}';

  String toHexWithoutAlpha() =>
      '#${value.toUnsigned(32).toRadixString(16).padLeft(6, '0').substring(2).toLowerCase()}';

  String toHexWithAlpha() =>
      '#${value.toUnsigned(32).toRadixString(16).padLeft(8, '0').substring(2).toLowerCase()}';

  // Static method to convert hex string to Color
  Color hexToColor(String hex) {
    final buffer = StringBuffer();
    if (hex.length == 6 || hex.length == 7) {
      buffer.write('ff'); // Default alpha if not provided
    }
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  // Instance method to convert this Color to hex (similar to toHex)
  String colorToHex(Color color) {
    return '#${color.value.toUnsigned(32).toRadixString(16).padLeft(8, '0').substring(2).toLowerCase()}';
  }

  // Get a human-readable name for the color
  String get colorName {
    // Common material colors map
    final Map<int, String> materialColors = {
      Colors.red.value: 'Red',
      Colors.pink.value: 'Pink',
      Colors.purple.value: 'Purple',
      Colors.deepPurple.value: 'Deep Purple',
      Colors.indigo.value: 'Indigo',
      Colors.blue.value: 'Blue',
      Colors.lightBlue.value: 'Light Blue',
      Colors.cyan.value: 'Cyan',
      Colors.teal.value: 'Teal',
      Colors.green.value: 'Green',
      Colors.lightGreen.value: 'Light Green',
      Colors.lime.value: 'Lime',
      Colors.yellow.value: 'Yellow',
      Colors.amber.value: 'Amber',
      Colors.orange.value: 'Orange',
      Colors.deepOrange.value: 'Deep Orange',
      Colors.brown.value: 'Brown',
      Colors.grey.value: 'Grey',
      Colors.blueGrey.value: 'Blue Grey',
      Colors.black.value: 'Black',
      Colors.white.value: 'White',
    };

    // Add material color shades without the numbers
    for (int i = 1; i <= 9; i++) {
      materialColors[Colors.red[i * 100]!.value] = 'Red';
      materialColors[Colors.pink[i * 100]!.value] = 'Pink';
      materialColors[Colors.purple[i * 100]!.value] = 'Purple';
      materialColors[Colors.deepPurple[i * 100]!.value] = 'Deep Purple';
      materialColors[Colors.indigo[i * 100]!.value] = 'Indigo';
      materialColors[Colors.blue[i * 100]!.value] = 'Blue';
      materialColors[Colors.lightBlue[i * 100]!.value] = 'Light Blue';
      materialColors[Colors.cyan[i * 100]!.value] = 'Cyan';
      materialColors[Colors.teal[i * 100]!.value] = 'Teal';
      materialColors[Colors.green[i * 100]!.value] = 'Green';
      materialColors[Colors.lightGreen[i * 100]!.value] = 'Light Green';
      materialColors[Colors.lime[i * 100]!.value] = 'Lime';
      materialColors[Colors.yellow[i * 100]!.value] = 'Yellow';
      materialColors[Colors.amber[i * 100]!.value] = 'Amber';
      materialColors[Colors.orange[i * 100]!.value] = 'Orange';
      materialColors[Colors.deepOrange[i * 100]!.value] = 'Deep Orange';
      materialColors[Colors.brown[i * 100]!.value] = 'Brown';
      materialColors[Colors.grey[i * 100]!.value] = 'Grey';
      materialColors[Colors.blueGrey[i * 100]!.value] = 'Blue Grey';
    }

    // Return the color name if it exists in our map
    if (materialColors.containsKey(value)) {
      return materialColors[value]!;
    }

    // If we don't have a name, try to find the closest matching color
    int minDistance = 0xFFFFFFFF;
    String closestColorName = 'Custom Color';

    materialColors.forEach((colorValue, name) {
      final Color materialColor = Color(colorValue);
      // Calculate simple RGB distance
      final int distance =
          ((materialColor.red - red).abs() +
              (materialColor.green - green).abs() +
              (materialColor.blue - blue).abs());

      if (distance < minDistance) {
        minDistance = distance;
        closestColorName = name;
      }
    });

    // If the distance is small enough, use the approximate name
    if (minDistance < 150) {
      return closestColorName;
    }

    // Fallback to simple description
    return 'Custom Color';
  }
}
