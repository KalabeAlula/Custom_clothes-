import 'package:flutter/material.dart';

/// Types of color harmony relationships
enum ColorHarmonyType {
  complementary,
  analogous,
  triadic,
  splitComplementary,
  tetradic,
  monochromatic,
  neutral,
}

/// Extension to provide display names for harmony types
extension ColorHarmonyTypeExtension on ColorHarmonyType {
  String get displayName {
    switch (this) {
      case ColorHarmonyType.complementary:
        return 'Complementary';
      case ColorHarmonyType.analogous:
        return 'Analogous';
      case ColorHarmonyType.triadic:
        return 'Triadic';
      case ColorHarmonyType.splitComplementary:
        return 'Split Complementary';
      case ColorHarmonyType.tetradic:
        return 'Tetradic';
      case ColorHarmonyType.monochromatic:
        return 'Monochromatic';
      case ColorHarmonyType.neutral:
        return 'Neutral';
    }
  }

  String get description {
    switch (this) {
      case ColorHarmonyType.complementary:
        return 'Colors opposite on the color wheel create high contrast and visual impact';
      case ColorHarmonyType.analogous:
        return 'Adjacent colors on the color wheel create a harmonious, cohesive look';
      case ColorHarmonyType.triadic:
        return 'Three colors equally spaced on the color wheel for vibrant balance';
      case ColorHarmonyType.splitComplementary:
        return 'A color plus two colors adjacent to its complement for softer contrast';
      case ColorHarmonyType.tetradic:
        return 'Four colors forming a rectangle on the color wheel for rich variety';
      case ColorHarmonyType.monochromatic:
        return 'Different shades and tints of a single color for elegant simplicity';
      case ColorHarmonyType.neutral:
        return 'Neutral colors that work well with any logo';
    }
  }
}

/// Represents a color recommendation with explanation
class ColorRecommendation {
  final Color recommendedColor;
  final ColorHarmonyType harmonyType;
  final double compatibilityScore;
  final String explanation;
  final String colorName;
  final bool isAvailable;

  const ColorRecommendation({
    required this.recommendedColor,
    required this.harmonyType,
    required this.compatibilityScore,
    required this.explanation,
    required this.colorName,
    this.isAvailable = true,
  });

  /// Create a copy with modified fields
  ColorRecommendation copyWith({
    Color? recommendedColor,
    ColorHarmonyType? harmonyType,
    double? compatibilityScore,
    String? explanation,
    String? colorName,
    bool? isAvailable,
  }) {
    return ColorRecommendation(
      recommendedColor: recommendedColor ?? this.recommendedColor,
      harmonyType: harmonyType ?? this.harmonyType,
      compatibilityScore: compatibilityScore ?? this.compatibilityScore,
      explanation: explanation ?? this.explanation,
      colorName: colorName ?? this.colorName,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  String toString() {
    return 'ColorRecommendation(color: $colorName, harmony: ${harmonyType.displayName}, score: ${compatibilityScore.toStringAsFixed(2)})';
  }
}

/// Result of checking color compatibility between logo and product
class ColorCompatibility {
  final Color logoColor;
  final Color productColor;
  final double score;
  final ColorHarmonyType harmonyType;
  final String explanation;
  final List<String> strengths;
  final List<String> concerns;

  const ColorCompatibility({
    required this.logoColor,
    required this.productColor,
    required this.score,
    required this.harmonyType,
    required this.explanation,
    this.strengths = const [],
    this.concerns = const [],
  });

  /// Whether the combination is recommended
  bool get isRecommended => score >= 0.6;

  /// Whether the combination is acceptable
  bool get isAcceptable => score >= 0.4;

  @override
  String toString() {
    return 'ColorCompatibility(score: ${score.toStringAsFixed(2)}, harmony: ${harmonyType.displayName})';
  }
}

/// A complete color scheme generated from a base color
class HarmonyColorScheme {
  final Color baseColor;
  final ColorHarmonyType harmonyType;
  final List<Color> colors;
  final String name;
  final String description;

  const HarmonyColorScheme({
    required this.baseColor,
    required this.harmonyType,
    required this.colors,
    required this.name,
    required this.description,
  });

  @override
  String toString() {
    return 'HarmonyColorScheme($name, ${colors.length} colors)';
  }
}

/// Preview of how a logo will look on a product color
class ColorPreview {
  final Color logoColor;
  final Color productColor;
  final double contrastRatio;
  final bool meetsAccessibilityStandards;
  final String accessibilityLevel;

  const ColorPreview({
    required this.logoColor,
    required this.productColor,
    required this.contrastRatio,
    required this.meetsAccessibilityStandards,
    required this.accessibilityLevel,
  });

  @override
  String toString() {
    return 'ColorPreview(contrast: ${contrastRatio.toStringAsFixed(2)}, accessible: $meetsAccessibilityStandards)';
  }
}
