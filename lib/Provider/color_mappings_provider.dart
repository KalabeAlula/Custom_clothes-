import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Model for custom color mapping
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

// Provider to manage and fetch color mappings
final colorMappingsProvider = StateNotifierProvider<
  ColorMappingsNotifier,
  AsyncValue<List<ColorMapping>>
>((ref) {
  return ColorMappingsNotifier();
});

class ColorMappingsNotifier
    extends StateNotifier<AsyncValue<List<ColorMapping>>> {
  ColorMappingsNotifier() : super(const AsyncValue.loading()) {
    loadColorMappings();
  }

  final supabase = Supabase.instance.client;

  Future<void> loadColorMappings() async {
    try {
      state = const AsyncValue.loading();

      final response = await supabase
          .from('color_mappings')
          .select()
          .order('id');

      final List<ColorMapping> mappings =
          (response as List)
              .map((item) => ColorMapping.fromJson(item))
              .toList();

      state = AsyncValue.data(mappings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

// Provider for color name lookup functionality
final colorNameProvider = Provider<ColorNameLookup>((ref) {
  final colorMappingsAsync = ref.watch(colorMappingsProvider);
  return ColorNameLookup(colorMappingsAsync);
});

class ColorNameLookup {
  final AsyncValue<List<ColorMapping>> colorMappingsAsync;

  ColorNameLookup(this.colorMappingsAsync);

  // Function to get the name of a color
  String getColorName(Color color) {
    // Define common colors and their names as a fallback
    final Map<int, String> fallbackColorNames = {
      0xFFFFFFFF: 'White',
      0xFF000000: 'Black',
      0xFFFF0000: 'Red',
      0xFF00FF00: 'Green',
      0xFF0000FF: 'Blue',
      0xFFFFFF00: 'Yellow',
      0xFF00FFFF: 'Cyan',
      0xFFFF00FF: 'Magenta',
      0xFFFFA500: 'Orange',
      0xFF800080: 'Purple',
      0xFF008000: 'Green',
      0xFF808080: 'Gray',
      0xFFC0C0C0: 'Silver',
      0xFF800000: 'Maroon',
      0xFF808000: 'Olive',
      0xFF008080: 'Teal',
      0xFF000080: 'Navy',
    };

    // Check if we have loaded custom color mappings
    if (colorMappingsAsync is AsyncData<List<ColorMapping>>) {
      final colorMappings =
          (colorMappingsAsync as AsyncData<List<ColorMapping>>).value;

      // Try to find an exact match first
      for (final mapping in colorMappings) {
        if (mapping.colorValue == color.value) {
          return mapping.colorName;
        }
      }

      // If no exact match, find closest by color distance
      if (colorMappings.isNotEmpty) {
        int minDistance = 0xFFFFFF;
        String closestName = 'Unknown';

        for (final mapping in colorMappings) {
          final colorDist = _colorDistance(color.value, mapping.colorValue);

          if (colorDist < minDistance) {
            minDistance = colorDist;
            closestName = mapping.colorName;
          }
        }

        return closestName;
      }
    }

    // Fall back to basic color names if no custom mappings are available
    // Try to find an exact match in fallback colors
    final exactMatch = fallbackColorNames[color.value];
    if (exactMatch != null) {
      return exactMatch;
    }

    // Find closest color by calculating color distance
    int minDistance = 0xFFFFFF;
    String closestName = 'Unknown';

    fallbackColorNames.forEach((colorValue, name) {
      final colorDist = _colorDistance(color.value, colorValue);

      if (colorDist < minDistance) {
        minDistance = colorDist;
        closestName = name;
      }
    });

    return closestName;
  }

  // Helper function to calculate "distance" between two colors
  int _colorDistance(int c1, int c2) {
    int r1 = (c1 >> 16) & 0xFF;
    int g1 = (c1 >> 8) & 0xFF;
    int b1 = c1 & 0xFF;

    int r2 = (c2 >> 16) & 0xFF;
    int g2 = (c2 >> 8) & 0xFF;
    int b2 = c2 & 0xFF;

    return (r1 - r2).abs() + (g1 - g2).abs() + (b1 - b2).abs();
  }
}
