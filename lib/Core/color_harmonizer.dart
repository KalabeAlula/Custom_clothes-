import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../model/color_recommendation.dart';
import '../utils/logger.dart';
import 'ai_service_base.dart';
import 'ai_error_handler.dart';

/// Provides color recommendations based on logo colors using color theory
class ColorHarmonizer extends AIServiceBase {
  ColorHarmonizer() : super(serviceName: 'ColorHarmonizer');

  /// Get harmonious colors for a list of logo colors
  Future<List<ColorRecommendation>> getHarmoniousColors(
    List<Color> logoColors, {
    List<Color>? availableProductColors,
  }) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Getting harmonious colors',
        category: LogCategory.general,
        component: 'ColorHarmonizer',
        operation: 'get_harmonious_colors',
        transactionId: operationId,
        context: {'logoColorCount': logoColors.length},
      );

      if (logoColors.isEmpty) {
        return [];
      }

      // Check cache
      final cacheKey = generateCacheKey('harmonious_colors', {
        'logoColors': logoColors.map((c) => c.toARGB32()).join(','),
        'availableColors':
            availableProductColors?.map((c) => c.toARGB32()).join(',') ?? '',
      });

      final cached = await getCachedResponse<List<ColorRecommendation>>(
        cacheKey,
      );
      if (cached != null) {
        return cached;
      }

      final recommendations = <ColorRecommendation>[];
      final dominantColor = _getDominantColor(logoColors);

      // Generate recommendations for each harmony type
      final harmonyTypes = [
        ColorHarmonyType.complementary,
        ColorHarmonyType.analogous,
        ColorHarmonyType.triadic,
        ColorHarmonyType.splitComplementary,
        ColorHarmonyType.monochromatic,
      ];

      for (final harmonyType in harmonyTypes) {
        final harmonyColors = _generateHarmonyColors(
          dominantColor,
          harmonyType,
        );

        for (final color in harmonyColors) {
          final score = _calculateCompatibilityScore(logoColors, color);
          final colorName = _getColorName(color);
          final isAvailable =
              availableProductColors == null ||
              _isColorAvailable(color, availableProductColors);

          recommendations.add(
            ColorRecommendation(
              recommendedColor: color,
              harmonyType: harmonyType,
              compatibilityScore: score,
              explanation: _generateExplanation(
                dominantColor,
                color,
                harmonyType,
              ),
              colorName: colorName,
              isAvailable: isAvailable,
            ),
          );
        }
      }

      // Add neutral colors
      final neutralColors = _getNeutralColors();
      for (final color in neutralColors) {
        final score = _calculateNeutralScore(logoColors, color);
        recommendations.add(
          ColorRecommendation(
            recommendedColor: color,
            harmonyType: ColorHarmonyType.neutral,
            compatibilityScore: score,
            explanation: 'Neutral colors work well with any logo design',
            colorName: _getColorName(color),
            isAvailable:
                availableProductColors == null ||
                _isColorAvailable(color, availableProductColors),
          ),
        );
      }

      // Sort by compatibility score
      recommendations.sort(
        (a, b) => b.compatibilityScore.compareTo(a.compatibilityScore),
      );

      // Cache the result
      await cacheResponse(cacheKey, recommendations);

      AppLogger.i(
        'Generated color recommendations',
        category: LogCategory.general,
        component: 'ColorHarmonizer',
        operation: 'get_harmonious_colors',
        transactionId: operationId,
        context: {'recommendationCount': recommendations.length},
      );

      return recommendations;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'ColorHarmonizer',
        'get_harmonious_colors',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Check compatibility between a logo color and a product color
  Future<ColorCompatibility> checkCompatibility(
    Color logoColor,
    Color productColor,
  ) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Checking color compatibility',
        category: LogCategory.general,
        component: 'ColorHarmonizer',
        operation: 'check_compatibility',
        transactionId: operationId,
      );

      // Calculate the harmony type between the two colors
      final harmonyType = _determineHarmonyType(logoColor, productColor);

      // Calculate compatibility score
      final score = _calculatePairCompatibility(logoColor, productColor);

      // Generate explanation
      final explanation = _generateCompatibilityExplanation(
        logoColor,
        productColor,
        harmonyType,
        score,
      );

      // Identify strengths and concerns
      final strengths = <String>[];
      final concerns = <String>[];

      final contrastRatio = _calculateContrastRatio(logoColor, productColor);

      if (contrastRatio >= 4.5) {
        strengths.add('Excellent contrast for visibility');
      } else if (contrastRatio >= 3.0) {
        strengths.add('Good contrast for most applications');
      } else {
        concerns.add('Low contrast may affect visibility');
      }

      if (harmonyType == ColorHarmonyType.complementary) {
        strengths.add('High visual impact with complementary colors');
      } else if (harmonyType == ColorHarmonyType.analogous) {
        strengths.add('Harmonious and cohesive appearance');
      }

      final saturationDiff = _getSaturationDifference(logoColor, productColor);
      if (saturationDiff > 0.5) {
        concerns.add('Large saturation difference may create visual tension');
      }

      return ColorCompatibility(
        logoColor: logoColor,
        productColor: productColor,
        score: score,
        harmonyType: harmonyType,
        explanation: explanation,
        strengths: strengths,
        concerns: concerns,
      );
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'ColorHarmonizer',
        'check_compatibility',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Generate color schemes from a base color
  List<HarmonyColorScheme> generateColorSchemes(Color baseColor) {
    final schemes = <HarmonyColorScheme>[];

    // Complementary scheme
    schemes.add(
      HarmonyColorScheme(
        baseColor: baseColor,
        harmonyType: ColorHarmonyType.complementary,
        colors: _generateHarmonyColors(
          baseColor,
          ColorHarmonyType.complementary,
        ),
        name: 'Complementary',
        description: 'High contrast pairing for bold designs',
      ),
    );

    // Analogous scheme
    schemes.add(
      HarmonyColorScheme(
        baseColor: baseColor,
        harmonyType: ColorHarmonyType.analogous,
        colors: _generateHarmonyColors(baseColor, ColorHarmonyType.analogous),
        name: 'Analogous',
        description: 'Harmonious colors for a cohesive look',
      ),
    );

    // Triadic scheme
    schemes.add(
      HarmonyColorScheme(
        baseColor: baseColor,
        harmonyType: ColorHarmonyType.triadic,
        colors: _generateHarmonyColors(baseColor, ColorHarmonyType.triadic),
        name: 'Triadic',
        description: 'Vibrant and balanced color combination',
      ),
    );

    // Split complementary scheme
    schemes.add(
      HarmonyColorScheme(
        baseColor: baseColor,
        harmonyType: ColorHarmonyType.splitComplementary,
        colors: _generateHarmonyColors(
          baseColor,
          ColorHarmonyType.splitComplementary,
        ),
        name: 'Split Complementary',
        description: 'Softer contrast with visual interest',
      ),
    );

    // Monochromatic scheme
    schemes.add(
      HarmonyColorScheme(
        baseColor: baseColor,
        harmonyType: ColorHarmonyType.monochromatic,
        colors: _generateHarmonyColors(
          baseColor,
          ColorHarmonyType.monochromatic,
        ),
        name: 'Monochromatic',
        description: 'Elegant variations of a single hue',
      ),
    );

    return schemes;
  }

  /// Explain why a color was recommended
  String explainColorChoice(Color recommended, Color logoColor) {
    final harmonyType = _determineHarmonyType(logoColor, recommended);
    final contrastRatio = _calculateContrastRatio(logoColor, recommended);

    final buffer = StringBuffer();

    buffer.write('This ${_getColorName(recommended)} is recommended because ');

    switch (harmonyType) {
      case ColorHarmonyType.complementary:
        buffer.write(
          'it sits opposite to your logo color on the color wheel, '
          'creating a striking visual contrast that makes your design pop.',
        );
        break;
      case ColorHarmonyType.analogous:
        buffer.write(
          'it\'s adjacent to your logo color on the color wheel, '
          'creating a harmonious and naturally pleasing combination.',
        );
        break;
      case ColorHarmonyType.triadic:
        buffer.write(
          'it forms a triadic relationship with your logo colors, '
          'providing vibrant balance while maintaining visual interest.',
        );
        break;
      case ColorHarmonyType.splitComplementary:
        buffer.write(
          'it\'s part of a split complementary scheme, '
          'offering contrast without the intensity of direct complements.',
        );
        break;
      case ColorHarmonyType.monochromatic:
        buffer.write(
          'it\'s a variation of your logo\'s dominant hue, '
          'creating an elegant and sophisticated appearance.',
        );
        break;
      case ColorHarmonyType.tetradic:
        buffer.write(
          'it completes a tetradic color scheme, '
          'offering rich variety while maintaining balance.',
        );
        break;
      case ColorHarmonyType.neutral:
        buffer.write(
          'neutral colors provide a versatile backdrop '
          'that allows your logo to stand out clearly.',
        );
        break;
    }

    if (contrastRatio >= 4.5) {
      buffer.write(
        ' The contrast ratio of ${contrastRatio.toStringAsFixed(1)}:1 '
        'ensures excellent visibility.',
      );
    } else if (contrastRatio >= 3.0) {
      buffer.write(
        ' The contrast ratio of ${contrastRatio.toStringAsFixed(1)}:1 '
        'provides good visibility for most applications.',
      );
    }

    return buffer.toString();
  }

  // ============ Private Helper Methods ============

  /// Get the dominant color from a list of colors
  Color _getDominantColor(List<Color> colors) {
    if (colors.isEmpty) {
      return Colors.grey;
    }
    if (colors.length == 1) {
      return colors.first;
    }

    // For simplicity, return the first color as dominant
    // In a more sophisticated implementation, this could consider
    // color frequency, saturation, or other factors
    return colors.first;
  }

  /// Generate harmony colors based on color theory
  List<Color> _generateHarmonyColors(
    Color baseColor,
    ColorHarmonyType harmonyType,
  ) {
    final hsl = HSLColor.fromColor(baseColor);
    final colors = <Color>[];

    switch (harmonyType) {
      case ColorHarmonyType.complementary:
        // Opposite on the color wheel (180 degrees)
        colors.add(_rotateHue(hsl, 180).toColor());
        break;

      case ColorHarmonyType.analogous:
        // Adjacent colors (30 degrees apart)
        colors.add(_rotateHue(hsl, -30).toColor());
        colors.add(_rotateHue(hsl, 30).toColor());
        break;

      case ColorHarmonyType.triadic:
        // Three colors equally spaced (120 degrees apart)
        colors.add(_rotateHue(hsl, 120).toColor());
        colors.add(_rotateHue(hsl, 240).toColor());
        break;

      case ColorHarmonyType.splitComplementary:
        // Complement's neighbors (150 and 210 degrees)
        colors.add(_rotateHue(hsl, 150).toColor());
        colors.add(_rotateHue(hsl, 210).toColor());
        break;

      case ColorHarmonyType.tetradic:
        // Four colors forming a rectangle (90 degrees apart)
        colors.add(_rotateHue(hsl, 90).toColor());
        colors.add(_rotateHue(hsl, 180).toColor());
        colors.add(_rotateHue(hsl, 270).toColor());
        break;

      case ColorHarmonyType.monochromatic:
        // Same hue, different saturation and lightness
        colors.add(
          hsl.withLightness((hsl.lightness + 0.2).clamp(0.0, 1.0)).toColor(),
        );
        colors.add(
          hsl.withLightness((hsl.lightness - 0.2).clamp(0.0, 1.0)).toColor(),
        );
        colors.add(
          hsl.withSaturation((hsl.saturation - 0.3).clamp(0.0, 1.0)).toColor(),
        );
        break;

      case ColorHarmonyType.neutral:
        // Neutral colors are handled separately
        break;
    }

    return colors;
  }

  /// Rotate hue by specified degrees
  HSLColor _rotateHue(HSLColor color, double degrees) {
    final newHue = (color.hue + degrees) % 360;
    return color.withHue(newHue < 0 ? newHue + 360 : newHue);
  }

  /// Get neutral colors that work with any logo
  List<Color> _getNeutralColors() {
    return [
      Colors.white,
      Colors.black,
      const Color(0xFFF5F5F5), // Off-white
      const Color(0xFF333333), // Dark grey
      const Color(0xFF666666), // Medium grey
      const Color(0xFF999999), // Light grey
      const Color(0xFFE8E8E8), // Very light grey
      const Color(0xFFFAF9F6), // Cream
      const Color(0xFF2C3E50), // Dark blue-grey
      const Color(0xFF34495E), // Slate
    ];
  }

  /// Calculate compatibility score between logo colors and a product color
  double _calculateCompatibilityScore(
    List<Color> logoColors,
    Color productColor,
  ) {
    if (logoColors.isEmpty) return 0.5;

    double totalScore = 0;
    for (final logoColor in logoColors) {
      totalScore += _calculatePairCompatibility(logoColor, productColor);
    }

    return totalScore / logoColors.length;
  }

  /// Calculate compatibility between two colors
  double _calculatePairCompatibility(Color color1, Color color2) {
    // Calculate contrast ratio
    final contrastRatio = _calculateContrastRatio(color1, color2);
    final contrastScore = (contrastRatio / 21.0).clamp(
      0.0,
      1.0,
    ); // Max contrast is 21:1

    // Calculate hue harmony
    final hsl1 = HSLColor.fromColor(color1);
    final hsl2 = HSLColor.fromColor(color2);
    final hueDiff = _getHueDifference(hsl1.hue, hsl2.hue);

    // Score based on color theory angles
    double harmonyScore = 0.5;
    if (_isNearAngle(hueDiff, 180, 15)) {
      harmonyScore = 0.9; // Complementary
    } else if (_isNearAngle(hueDiff, 120, 15) ||
        _isNearAngle(hueDiff, 240, 15)) {
      harmonyScore = 0.85; // Triadic
    } else if (_isNearAngle(hueDiff, 30, 15) ||
        _isNearAngle(hueDiff, 330, 15)) {
      harmonyScore = 0.8; // Analogous
    } else if (_isNearAngle(hueDiff, 150, 15) ||
        _isNearAngle(hueDiff, 210, 15)) {
      harmonyScore = 0.75; // Split complementary
    }

    // Saturation compatibility
    final satDiff = (hsl1.saturation - hsl2.saturation).abs();
    final satScore = 1.0 - (satDiff * 0.5);

    // Weighted average
    return (contrastScore * 0.4 + harmonyScore * 0.4 + satScore * 0.2).clamp(
      0.0,
      1.0,
    );
  }

  /// Calculate neutral color score
  double _calculateNeutralScore(List<Color> logoColors, Color neutralColor) {
    if (logoColors.isEmpty) return 0.7;

    // Neutral colors get a base score
    double baseScore = 0.7;

    // Adjust based on contrast with logo colors
    double avgContrast = 0;
    for (final logoColor in logoColors) {
      avgContrast += _calculateContrastRatio(logoColor, neutralColor);
    }
    avgContrast /= logoColors.length;

    // Higher contrast is better for neutrals
    final contrastBonus = (avgContrast / 21.0 * 0.3).clamp(0.0, 0.3);

    return (baseScore + contrastBonus).clamp(0.0, 1.0);
  }

  /// Calculate contrast ratio between two colors (WCAG formula)
  double _calculateContrastRatio(Color color1, Color color2) {
    final l1 = _getRelativeLuminance(color1);
    final l2 = _getRelativeLuminance(color2);

    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);

    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Calculate relative luminance of a color
  double _getRelativeLuminance(Color color) {
    final r = _linearize(color.r / 255.0);
    final g = _linearize(color.g / 255.0);
    final b = _linearize(color.b / 255.0);

    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// Linearize a color channel value
  double _linearize(double value) {
    if (value <= 0.03928) {
      return value / 12.92;
    }
    return math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  /// Get the difference between two hue values
  double _getHueDifference(double hue1, double hue2) {
    final diff = (hue1 - hue2).abs();
    return diff > 180 ? 360 - diff : diff;
  }

  /// Check if a value is near a target angle
  bool _isNearAngle(double value, double target, double tolerance) {
    return (value - target).abs() <= tolerance;
  }

  /// Get saturation difference between two colors
  double _getSaturationDifference(Color color1, Color color2) {
    final hsl1 = HSLColor.fromColor(color1);
    final hsl2 = HSLColor.fromColor(color2);
    return (hsl1.saturation - hsl2.saturation).abs();
  }

  /// Determine the harmony type between two colors
  ColorHarmonyType _determineHarmonyType(Color color1, Color color2) {
    final hsl1 = HSLColor.fromColor(color1);
    final hsl2 = HSLColor.fromColor(color2);

    // Check if either color is neutral (low saturation)
    if (hsl1.saturation < 0.1 || hsl2.saturation < 0.1) {
      return ColorHarmonyType.neutral;
    }

    final hueDiff = _getHueDifference(hsl1.hue, hsl2.hue);

    if (hueDiff < 15) {
      return ColorHarmonyType.monochromatic;
    } else if (hueDiff < 45) {
      return ColorHarmonyType.analogous;
    } else if (_isNearAngle(hueDiff, 120, 20) ||
        _isNearAngle(hueDiff, 240, 20)) {
      return ColorHarmonyType.triadic;
    } else if (_isNearAngle(hueDiff, 150, 20) ||
        _isNearAngle(hueDiff, 210, 20)) {
      return ColorHarmonyType.splitComplementary;
    } else if (_isNearAngle(hueDiff, 180, 20)) {
      return ColorHarmonyType.complementary;
    } else if (_isNearAngle(hueDiff, 90, 20) ||
        _isNearAngle(hueDiff, 270, 20)) {
      return ColorHarmonyType.tetradic;
    }

    return ColorHarmonyType.analogous; // Default
  }

  /// Check if a color is available in the product colors
  bool _isColorAvailable(Color targetColor, List<Color> availableColors) {
    const tolerance = 30; // Color distance tolerance

    for (final available in availableColors) {
      if (_colorDistance(targetColor, available) < tolerance) {
        return true;
      }
    }
    return false;
  }

  /// Calculate distance between two colors
  int _colorDistance(Color c1, Color c2) {
    final rDiff = (c1.r.toInt() - c2.r.toInt()).abs();
    final gDiff = (c1.g.toInt() - c2.g.toInt()).abs();
    final bDiff = (c1.b.toInt() - c2.b.toInt()).abs();
    return rDiff + gDiff + bDiff;
  }

  /// Generate explanation for a color recommendation
  String _generateExplanation(
    Color logoColor,
    Color recommendedColor,
    ColorHarmonyType harmonyType,
  ) {
    final logoName = _getColorName(logoColor);
    final recName = _getColorName(recommendedColor);

    switch (harmonyType) {
      case ColorHarmonyType.complementary:
        return '$recName is the complementary color to $logoName, creating maximum visual contrast';
      case ColorHarmonyType.analogous:
        return '$recName sits next to $logoName on the color wheel, creating a harmonious blend';
      case ColorHarmonyType.triadic:
        return '$recName forms a triadic harmony with $logoName for vibrant balance';
      case ColorHarmonyType.splitComplementary:
        return '$recName provides softer contrast than a direct complement to $logoName';
      case ColorHarmonyType.monochromatic:
        return '$recName is a variation of $logoName for an elegant, unified look';
      case ColorHarmonyType.tetradic:
        return '$recName completes a tetradic scheme with $logoName for rich variety';
      case ColorHarmonyType.neutral:
        return '$recName is a neutral color that works well with any logo';
    }
  }

  /// Generate compatibility explanation
  String _generateCompatibilityExplanation(
    Color logoColor,
    Color productColor,
    ColorHarmonyType harmonyType,
    double score,
  ) {
    final logoName = _getColorName(logoColor);
    final productName = _getColorName(productColor);

    String quality;
    if (score >= 0.8) {
      quality = 'excellent';
    } else if (score >= 0.6) {
      quality = 'good';
    } else if (score >= 0.4) {
      quality = 'acceptable';
    } else {
      quality = 'challenging';
    }

    return 'The combination of $logoName logo on $productName product has $quality '
        'compatibility based on ${harmonyType.displayName.toLowerCase()} color harmony.';
  }

  /// Get a human-readable name for a color
  String _getColorName(Color color) {
    // Common color names
    final colorNames = <int, String>{
      Colors.white.toARGB32(): 'White',
      Colors.black.toARGB32(): 'Black',
      Colors.red.toARGB32(): 'Red',
      Colors.pink.toARGB32(): 'Pink',
      Colors.purple.toARGB32(): 'Purple',
      Colors.deepPurple.toARGB32(): 'Deep Purple',
      Colors.indigo.toARGB32(): 'Indigo',
      Colors.blue.toARGB32(): 'Blue',
      Colors.lightBlue.toARGB32(): 'Light Blue',
      Colors.cyan.toARGB32(): 'Cyan',
      Colors.teal.toARGB32(): 'Teal',
      Colors.green.toARGB32(): 'Green',
      Colors.lightGreen.toARGB32(): 'Light Green',
      Colors.lime.toARGB32(): 'Lime',
      Colors.yellow.toARGB32(): 'Yellow',
      Colors.amber.toARGB32(): 'Amber',
      Colors.orange.toARGB32(): 'Orange',
      Colors.deepOrange.toARGB32(): 'Deep Orange',
      Colors.brown.toARGB32(): 'Brown',
      Colors.grey.toARGB32(): 'Grey',
      Colors.blueGrey.toARGB32(): 'Blue Grey',
    };

    // Check for exact match
    final exactMatch = colorNames[color.toARGB32()];
    if (exactMatch != null) {
      return exactMatch;
    }

    // Find closest color
    final hsl = HSLColor.fromColor(color);

    // Determine base color name from hue
    String baseName;
    if (hsl.saturation < 0.1) {
      // Achromatic
      if (hsl.lightness > 0.9) {
        return 'White';
      } else if (hsl.lightness < 0.1) {
        return 'Black';
      } else {
        return 'Grey';
      }
    }

    final hue = hsl.hue;
    if (hue < 15 || hue >= 345) {
      baseName = 'Red';
    } else if (hue < 45) {
      baseName = 'Orange';
    } else if (hue < 75) {
      baseName = 'Yellow';
    } else if (hue < 150) {
      baseName = 'Green';
    } else if (hue < 210) {
      baseName = 'Cyan';
    } else if (hue < 270) {
      baseName = 'Blue';
    } else if (hue < 315) {
      baseName = 'Purple';
    } else {
      baseName = 'Pink';
    }

    // Add lightness modifier
    if (hsl.lightness > 0.7) {
      return 'Light $baseName';
    } else if (hsl.lightness < 0.3) {
      return 'Dark $baseName';
    }

    return baseName;
  }
}
