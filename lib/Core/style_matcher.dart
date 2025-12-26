import 'package:flutter/material.dart';
import '../model/logo_analysis_result.dart';
import '../model/style_match_result.dart';
import '../model/product.dart';
import '../utils/logger.dart';
import 'ai_service_base.dart';
import 'ai_error_handler.dart';

/// Matches logo styles with appropriate products
class StyleMatcher extends AIServiceBase {
  StyleMatcher() : super(serviceName: 'StyleMatcher');

  // Style compatibility matrix: LogoStyle -> ProductStyle -> compatibility score
  static final Map<LogoStyle, Map<ProductStyle, double>> _styleCompatibility = {
    LogoStyle.minimalist: {
      ProductStyle.minimalist: 1.0,
      ProductStyle.formal: 0.85,
      ProductStyle.luxury: 0.8,
      ProductStyle.casual: 0.75,
      ProductStyle.athleisure: 0.7,
      ProductStyle.workwear: 0.65,
      ProductStyle.sporty: 0.6,
      ProductStyle.streetwear: 0.55,
      ProductStyle.vintage: 0.4,
      ProductStyle.bohemian: 0.35,
    },
    LogoStyle.vintage: {
      ProductStyle.vintage: 1.0,
      ProductStyle.bohemian: 0.85,
      ProductStyle.casual: 0.75,
      ProductStyle.streetwear: 0.7,
      ProductStyle.workwear: 0.65,
      ProductStyle.athleisure: 0.5,
      ProductStyle.formal: 0.45,
      ProductStyle.minimalist: 0.4,
      ProductStyle.sporty: 0.35,
      ProductStyle.luxury: 0.4,
    },
    LogoStyle.corporate: {
      ProductStyle.formal: 1.0,
      ProductStyle.workwear: 0.9,
      ProductStyle.minimalist: 0.8,
      ProductStyle.luxury: 0.75,
      ProductStyle.casual: 0.6,
      ProductStyle.athleisure: 0.45,
      ProductStyle.sporty: 0.4,
      ProductStyle.streetwear: 0.35,
      ProductStyle.vintage: 0.3,
      ProductStyle.bohemian: 0.25,
    },
    LogoStyle.artistic: {
      ProductStyle.bohemian: 1.0,
      ProductStyle.streetwear: 0.85,
      ProductStyle.casual: 0.8,
      ProductStyle.vintage: 0.75,
      ProductStyle.athleisure: 0.6,
      ProductStyle.luxury: 0.55,
      ProductStyle.sporty: 0.5,
      ProductStyle.minimalist: 0.45,
      ProductStyle.workwear: 0.4,
      ProductStyle.formal: 0.35,
    },
    LogoStyle.geometric: {
      ProductStyle.minimalist: 0.95,
      ProductStyle.sporty: 0.85,
      ProductStyle.streetwear: 0.8,
      ProductStyle.athleisure: 0.8,
      ProductStyle.casual: 0.75,
      ProductStyle.formal: 0.65,
      ProductStyle.workwear: 0.6,
      ProductStyle.luxury: 0.55,
      ProductStyle.vintage: 0.4,
      ProductStyle.bohemian: 0.35,
    },
    LogoStyle.handwritten: {
      ProductStyle.bohemian: 0.95,
      ProductStyle.casual: 0.9,
      ProductStyle.vintage: 0.85,
      ProductStyle.streetwear: 0.75,
      ProductStyle.athleisure: 0.6,
      ProductStyle.luxury: 0.5,
      ProductStyle.workwear: 0.45,
      ProductStyle.sporty: 0.4,
      ProductStyle.minimalist: 0.35,
      ProductStyle.formal: 0.3,
    },
    LogoStyle.modern: {
      ProductStyle.streetwear: 0.95,
      ProductStyle.athleisure: 0.9,
      ProductStyle.sporty: 0.85,
      ProductStyle.casual: 0.8,
      ProductStyle.minimalist: 0.75,
      ProductStyle.luxury: 0.7,
      ProductStyle.workwear: 0.6,
      ProductStyle.formal: 0.55,
      ProductStyle.vintage: 0.4,
      ProductStyle.bohemian: 0.45,
    },
    LogoStyle.classic: {
      ProductStyle.formal: 0.95,
      ProductStyle.luxury: 0.9,
      ProductStyle.vintage: 0.85,
      ProductStyle.workwear: 0.8,
      ProductStyle.casual: 0.7,
      ProductStyle.minimalist: 0.65,
      ProductStyle.athleisure: 0.5,
      ProductStyle.sporty: 0.45,
      ProductStyle.streetwear: 0.4,
      ProductStyle.bohemian: 0.5,
    },
    LogoStyle.unknown: {
      ProductStyle.casual: 0.7,
      ProductStyle.streetwear: 0.65,
      ProductStyle.athleisure: 0.65,
      ProductStyle.sporty: 0.6,
      ProductStyle.minimalist: 0.6,
      ProductStyle.vintage: 0.55,
      ProductStyle.workwear: 0.55,
      ProductStyle.formal: 0.5,
      ProductStyle.bohemian: 0.5,
      ProductStyle.luxury: 0.5,
    },
  };

  /// Detect the style of a logo from analysis result
  StyleDetectionResult classifyStyle(LogoAnalysisResult analysis) {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Classifying logo style',
        category: LogCategory.general,
        component: 'StyleMatcher',
        operation: 'classify_style',
        transactionId: operationId,
      );

      final styleScores = <LogoStyle, double>{};
      final detectedFeatures = <String>[];

      // Analyze quality characteristics for style hints
      final quality = analysis.qualityAssessment;
      final colors = analysis.dominantColors;

      // High contrast often indicates modern or corporate
      if (quality.contrast >= 7.0) {
        styleScores[LogoStyle.modern] =
            (styleScores[LogoStyle.modern] ?? 0) + 0.2;
        styleScores[LogoStyle.corporate] =
            (styleScores[LogoStyle.corporate] ?? 0) + 0.15;
        detectedFeatures.add('High contrast');
      }

      // Low contrast might indicate vintage or artistic
      if (quality.contrast < 5.0) {
        styleScores[LogoStyle.vintage] =
            (styleScores[LogoStyle.vintage] ?? 0) + 0.2;
        styleScores[LogoStyle.artistic] =
            (styleScores[LogoStyle.artistic] ?? 0) + 0.15;
        detectedFeatures.add('Soft contrast');
      }

      // Analyze color palette
      if (colors.isNotEmpty) {
        final colorAnalysis = _analyzeColorPalette(colors);
        styleScores.addAll(_mergeScores(styleScores, colorAnalysis.scores));
        detectedFeatures.addAll(colorAnalysis.features);
      }

      // Analyze image properties
      final properties = analysis.properties;
      if (properties.aspectRatio > 2.0 || properties.aspectRatio < 0.5) {
        styleScores[LogoStyle.modern] =
            (styleScores[LogoStyle.modern] ?? 0) + 0.1;
        detectedFeatures.add('Non-standard aspect ratio');
      }

      // High clarity often indicates minimalist or corporate
      if (quality.clarity >= 8.0) {
        styleScores[LogoStyle.minimalist] =
            (styleScores[LogoStyle.minimalist] ?? 0) + 0.15;
        styleScores[LogoStyle.corporate] =
            (styleScores[LogoStyle.corporate] ?? 0) + 0.1;
        detectedFeatures.add('Sharp edges');
      }

      // Transparency often indicates modern or minimalist design
      if (analysis.hasTransparency) {
        styleScores[LogoStyle.modern] =
            (styleScores[LogoStyle.modern] ?? 0) + 0.15;
        styleScores[LogoStyle.minimalist] =
            (styleScores[LogoStyle.minimalist] ?? 0) + 0.1;
        detectedFeatures.add('Transparent background');
      }

      // Normalize scores
      final totalScore = styleScores.values.fold(0.0, (a, b) => a + b);
      if (totalScore > 0) {
        styleScores.updateAll((key, value) => value / totalScore);
      }

      // Find primary style
      LogoStyle primaryStyle = LogoStyle.unknown;
      double maxScore = 0;
      styleScores.forEach((style, score) {
        if (score > maxScore) {
          maxScore = score;
          primaryStyle = style;
        }
      });

      // Calculate confidence
      final confidence = maxScore.clamp(0.0, 1.0);

      AppLogger.i(
        'Style classification complete',
        category: LogCategory.general,
        component: 'StyleMatcher',
        operation: 'classify_style',
        transactionId: operationId,
        context: {
          'primaryStyle': primaryStyle.name,
          'confidence': confidence,
          'featuresDetected': detectedFeatures.length,
        },
      );

      return StyleDetectionResult(
        primaryStyle: primaryStyle,
        confidence: confidence,
        styleScores: styleScores,
        detectedFeatures: detectedFeatures,
      );
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'StyleMatcher',
        'classify_style',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Get matching products for a logo style
  Future<List<ProductRecommendation>> getMatchingProducts(
    LogoStyle logoStyle,
    List<Product> products,
  ) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Getting matching products',
        category: LogCategory.general,
        component: 'StyleMatcher',
        operation: 'get_matching_products',
        transactionId: operationId,
        context: {'logoStyle': logoStyle.name, 'productCount': products.length},
      );

      // Check cache
      final cacheKey = generateCacheKey('matching_products', {
        'logoStyle': logoStyle.name,
        'productIds': products.map((p) => p.id).join(','),
      });

      final cached = await getCachedResponse<List<ProductRecommendation>>(
        cacheKey,
      );
      if (cached != null) {
        return cached;
      }

      final recommendations = <ProductRecommendation>[];

      for (final product in products) {
        final productStyle = _inferProductStyle(product);
        final score = calculateStyleCompatibility(logoStyle, productStyle);
        final isHighlighted = score >= 0.7;

        recommendations.add(
          ProductRecommendation(
            productId: product.id,
            productName: product.name,
            productCategory: product.category,
            productStyle: productStyle,
            compatibilityScore: score,
            explanation: _generateMatchExplanation(
              logoStyle,
              productStyle,
              score,
            ),
            strengths: _getMatchStrengths(logoStyle, productStyle, score),
            isHighlighted: isHighlighted,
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
        'Product matching complete',
        category: LogCategory.general,
        component: 'StyleMatcher',
        operation: 'get_matching_products',
        transactionId: operationId,
        context: {
          'recommendationCount': recommendations.length,
          'highlightedCount':
              recommendations.where((r) => r.isHighlighted).length,
        },
      );

      return recommendations;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'StyleMatcher',
        'get_matching_products',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Calculate style compatibility between logo and product
  double calculateStyleCompatibility(
    LogoStyle logoStyle,
    ProductStyle productStyle,
  ) {
    final compatibilityMap = _styleCompatibility[logoStyle];
    if (compatibilityMap == null) {
      return 0.5; // Default neutral score
    }
    return compatibilityMap[productStyle] ?? 0.5;
  }

  /// Filter products by style compatibility threshold
  List<Product> filterByStyle(
    LogoStyle logoStyle,
    List<Product> products, {
    double threshold = 0.6,
  }) {
    return products.where((product) {
      final productStyle = _inferProductStyle(product);
      final score = calculateStyleCompatibility(logoStyle, productStyle);
      return score >= threshold;
    }).toList();
  }

  /// Infer product style from product data
  ProductStyle _inferProductStyle(Product product) {
    final name = product.name.toLowerCase();
    final category = product.category?.toLowerCase() ?? '';
    final description = product.description.toLowerCase();

    // Check for specific keywords
    if (_containsAny(name + category + description, [
      'sport',
      'athletic',
      'performance',
      'gym',
      'fitness',
    ])) {
      return ProductStyle.sporty;
    }
    if (_containsAny(name + category + description, [
      'formal',
      'business',
      'office',
      'professional',
      'suit',
    ])) {
      return ProductStyle.formal;
    }
    if (_containsAny(name + category + description, [
      'vintage',
      'retro',
      'classic',
      'old school',
    ])) {
      return ProductStyle.vintage;
    }
    if (_containsAny(name + category + description, [
      'street',
      'urban',
      'hip hop',
      'skate',
    ])) {
      return ProductStyle.streetwear;
    }
    if (_containsAny(name + category + description, [
      'minimal',
      'simple',
      'clean',
      'basic',
    ])) {
      return ProductStyle.minimalist;
    }
    if (_containsAny(name + category + description, [
      'luxury',
      'premium',
      'designer',
      'exclusive',
    ])) {
      return ProductStyle.luxury;
    }
    if (_containsAny(name + category + description, [
      'work',
      'durable',
      'heavy duty',
      'utility',
    ])) {
      return ProductStyle.workwear;
    }
    if (_containsAny(name + category + description, [
      'athleisure',
      'comfort',
      'lounge',
      'yoga',
    ])) {
      return ProductStyle.athleisure;
    }
    if (_containsAny(name + category + description, [
      'boho',
      'bohemian',
      'artistic',
      'eclectic',
    ])) {
      return ProductStyle.bohemian;
    }

    // Default to casual
    return ProductStyle.casual;
  }

  /// Check if text contains any of the keywords
  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  /// Analyze color palette for style hints
  _ColorAnalysisResult _analyzeColorPalette(List<Color> colors) {
    final scores = <LogoStyle, double>{};
    final features = <String>[];

    if (colors.isEmpty) {
      return _ColorAnalysisResult(scores: scores, features: features);
    }

    // Check for monochromatic palette
    final isMonochromatic = _isMonochromatic(colors);
    if (isMonochromatic) {
      scores[LogoStyle.minimalist] = 0.25;
      scores[LogoStyle.corporate] = 0.2;
      features.add('Monochromatic palette');
    }

    // Check for vibrant colors
    final hasVibrantColors = colors.any((c) {
      final hsl = HSLColor.fromColor(c);
      return hsl.saturation > 0.7;
    });
    if (hasVibrantColors) {
      scores[LogoStyle.modern] = (scores[LogoStyle.modern] ?? 0) + 0.2;
      scores[LogoStyle.artistic] = (scores[LogoStyle.artistic] ?? 0) + 0.15;
      features.add('Vibrant colors');
    }

    // Check for muted/desaturated colors
    final hasMutedColors = colors.any((c) {
      final hsl = HSLColor.fromColor(c);
      return hsl.saturation < 0.3 && hsl.saturation > 0.05;
    });
    if (hasMutedColors) {
      scores[LogoStyle.vintage] = (scores[LogoStyle.vintage] ?? 0) + 0.2;
      scores[LogoStyle.classic] = (scores[LogoStyle.classic] ?? 0) + 0.15;
      features.add('Muted tones');
    }

    // Check for black and white
    final hasBlackOrWhite = colors.any((c) {
      final hsl = HSLColor.fromColor(c);
      return hsl.lightness < 0.1 || hsl.lightness > 0.9;
    });
    if (hasBlackOrWhite) {
      scores[LogoStyle.minimalist] = (scores[LogoStyle.minimalist] ?? 0) + 0.15;
      scores[LogoStyle.corporate] = (scores[LogoStyle.corporate] ?? 0) + 0.1;
      features.add('Black/white elements');
    }

    // Check for warm colors
    final hasWarmColors = colors.any((c) {
      final hsl = HSLColor.fromColor(c);
      return (hsl.hue >= 0 && hsl.hue <= 60) || hsl.hue >= 300;
    });
    if (hasWarmColors) {
      scores[LogoStyle.vintage] = (scores[LogoStyle.vintage] ?? 0) + 0.1;
      scores[LogoStyle.handwritten] =
          (scores[LogoStyle.handwritten] ?? 0) + 0.1;
      features.add('Warm color tones');
    }

    // Check for cool colors
    final hasCoolColors = colors.any((c) {
      final hsl = HSLColor.fromColor(c);
      return hsl.hue >= 180 && hsl.hue <= 270;
    });
    if (hasCoolColors) {
      scores[LogoStyle.corporate] = (scores[LogoStyle.corporate] ?? 0) + 0.1;
      scores[LogoStyle.modern] = (scores[LogoStyle.modern] ?? 0) + 0.1;
      features.add('Cool color tones');
    }

    return _ColorAnalysisResult(scores: scores, features: features);
  }

  /// Check if colors form a monochromatic palette
  bool _isMonochromatic(List<Color> colors) {
    if (colors.length < 2) return true;

    final firstHsl = HSLColor.fromColor(colors.first);
    const hueTolerance = 30.0;

    return colors.every((c) {
      final hsl = HSLColor.fromColor(c);
      // Skip achromatic colors
      if (hsl.saturation < 0.1) return true;
      final hueDiff = (hsl.hue - firstHsl.hue).abs();
      return hueDiff < hueTolerance || hueDiff > (360 - hueTolerance);
    });
  }

  /// Merge style scores
  Map<LogoStyle, double> _mergeScores(
    Map<LogoStyle, double> existing,
    Map<LogoStyle, double> newScores,
  ) {
    final merged = Map<LogoStyle, double>.from(existing);
    newScores.forEach((style, score) {
      merged[style] = (merged[style] ?? 0) + score;
    });
    return merged;
  }

  /// Generate explanation for style match
  String _generateMatchExplanation(
    LogoStyle logoStyle,
    ProductStyle productStyle,
    double score,
  ) {
    if (score >= 0.85) {
      return 'Your ${logoStyle.displayName.toLowerCase()} logo is an excellent match for '
          '${productStyle.displayName.toLowerCase()} products. The styles complement each other perfectly.';
    } else if (score >= 0.7) {
      return 'Your ${logoStyle.displayName.toLowerCase()} logo works very well with '
          '${productStyle.displayName.toLowerCase()} products, creating a cohesive look.';
    } else if (score >= 0.5) {
      return 'Your ${logoStyle.displayName.toLowerCase()} logo can work with '
          '${productStyle.displayName.toLowerCase()} products, though other styles might be a better fit.';
    } else {
      return 'Your ${logoStyle.displayName.toLowerCase()} logo may not be the ideal match for '
          '${productStyle.displayName.toLowerCase()} products. Consider products with a different style.';
    }
  }

  /// Get strengths of a style match
  List<String> _getMatchStrengths(
    LogoStyle logoStyle,
    ProductStyle productStyle,
    double score,
  ) {
    final strengths = <String>[];

    if (score >= 0.8) {
      strengths.add('Excellent style harmony');
    }
    if (score >= 0.7) {
      strengths.add('Professional appearance');
    }

    // Add specific strengths based on combinations
    if (logoStyle == LogoStyle.minimalist &&
        productStyle == ProductStyle.minimalist) {
      strengths.add('Clean, unified aesthetic');
    }
    if (logoStyle == LogoStyle.vintage &&
        productStyle == ProductStyle.vintage) {
      strengths.add('Authentic retro appeal');
    }
    if (logoStyle == LogoStyle.corporate &&
        productStyle == ProductStyle.formal) {
      strengths.add('Business-appropriate look');
    }
    if (logoStyle == LogoStyle.modern &&
        productStyle == ProductStyle.streetwear) {
      strengths.add('Trendy, contemporary style');
    }
    if (logoStyle == LogoStyle.artistic &&
        productStyle == ProductStyle.bohemian) {
      strengths.add('Creative, expressive combination');
    }

    return strengths;
  }
}

/// Helper class for color analysis results
class _ColorAnalysisResult {
  final Map<LogoStyle, double> scores;
  final List<String> features;

  _ColorAnalysisResult({required this.scores, required this.features});
}

// ============ Task 7.2: Style Mismatch Explanations and Multi-Logo Support ============

extension StyleMatcherMismatchExtension on StyleMatcher {
  /// Generate explanation for style mismatch
  StyleMismatchExplanation explainStyleMismatch(
    LogoStyle logoStyle,
    Product product,
  ) {
    final productStyle = _inferProductStylePublic(product);
    final score = calculateStyleCompatibility(logoStyle, productStyle);
    final mismatchSeverity = 1.0 - score;

    final reason = _generateMismatchReason(logoStyle, productStyle, score);
    final suggestion = _generateMismatchSuggestion(logoStyle, productStyle);

    return StyleMismatchExplanation(
      productId: product.id,
      productName: product.name,
      productStyle: productStyle,
      logoStyle: logoStyle,
      reason: reason,
      suggestion: suggestion,
      mismatchSeverity: mismatchSeverity,
    );
  }

  /// Check compatibility of multiple logos together
  MultiLogoCompatibility checkMultiLogoCompatibility(
    List<LogoStyle> logoStyles,
  ) {
    if (logoStyles.isEmpty) {
      return const MultiLogoCompatibility(
        logoStyles: [],
        areCompatible: true,
        compatibilityScore: 1.0,
        explanation: 'No logos to analyze',
        recommendedProductStyles: [],
        concerns: [],
      );
    }

    if (logoStyles.length == 1) {
      return MultiLogoCompatibility(
        logoStyles: logoStyles,
        areCompatible: true,
        compatibilityScore: 1.0,
        explanation: 'Single logo - no compatibility issues',
        recommendedProductStyles: _getRecommendedProductStyles(
          logoStyles.first,
        ),
        concerns: [],
      );
    }

    // Calculate pairwise compatibility
    double totalScore = 0;
    int pairCount = 0;
    final concerns = <String>[];

    for (int i = 0; i < logoStyles.length; i++) {
      for (int j = i + 1; j < logoStyles.length; j++) {
        final pairScore = _calculateLogoStyleCompatibility(
          logoStyles[i],
          logoStyles[j],
        );
        totalScore += pairScore;
        pairCount++;

        if (pairScore < 0.5) {
          concerns.add(
            '${logoStyles[i].displayName} and ${logoStyles[j].displayName} '
            'styles may clash visually',
          );
        }
      }
    }

    final avgScore = pairCount > 0 ? totalScore / pairCount : 1.0;
    final areCompatible = avgScore >= 0.5;

    // Find product styles that work with all logos
    final recommendedStyles = _findCommonProductStyles(logoStyles);

    final explanation = _generateMultiLogoExplanation(
      logoStyles,
      avgScore,
      areCompatible,
    );

    return MultiLogoCompatibility(
      logoStyles: logoStyles,
      areCompatible: areCompatible,
      compatibilityScore: avgScore,
      explanation: explanation,
      recommendedProductStyles: recommendedStyles,
      concerns: concerns,
    );
  }

  /// Get products that work well with all provided logos
  Future<List<ProductRecommendation>> getProductsForMultipleLogos(
    List<LogoStyle> logoStyles,
    List<Product> products,
  ) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Getting products for multiple logos',
        category: LogCategory.general,
        component: 'StyleMatcher',
        operation: 'get_products_for_multiple_logos',
        transactionId: operationId,
        context: {
          'logoCount': logoStyles.length,
          'productCount': products.length,
        },
      );

      if (logoStyles.isEmpty) {
        return [];
      }

      final recommendations = <ProductRecommendation>[];

      for (final product in products) {
        final productStyle = _inferProductStylePublic(product);

        // Calculate average compatibility across all logos
        double totalScore = 0;
        for (final logoStyle in logoStyles) {
          totalScore += calculateStyleCompatibility(logoStyle, productStyle);
        }
        final avgScore = totalScore / logoStyles.length;

        // Calculate minimum score (worst compatibility)
        double minScore = 1.0;
        for (final logoStyle in logoStyles) {
          final score = calculateStyleCompatibility(logoStyle, productStyle);
          if (score < minScore) {
            minScore = score;
          }
        }

        // Use weighted combination of average and minimum
        final finalScore = (avgScore * 0.6 + minScore * 0.4);
        final isHighlighted = finalScore >= 0.65;

        recommendations.add(
          ProductRecommendation(
            productId: product.id,
            productName: product.name,
            productCategory: product.category,
            productStyle: productStyle,
            compatibilityScore: finalScore,
            explanation: _generateMultiLogoProductExplanation(
              logoStyles,
              productStyle,
              finalScore,
            ),
            strengths: _getMultiLogoMatchStrengths(
              logoStyles,
              productStyle,
              finalScore,
            ),
            isHighlighted: isHighlighted,
          ),
        );
      }

      // Sort by compatibility score
      recommendations.sort(
        (a, b) => b.compatibilityScore.compareTo(a.compatibilityScore),
      );

      AppLogger.i(
        'Multi-logo product matching complete',
        category: LogCategory.general,
        component: 'StyleMatcher',
        operation: 'get_products_for_multiple_logos',
        transactionId: operationId,
        context: {
          'recommendationCount': recommendations.length,
          'highlightedCount':
              recommendations.where((r) => r.isHighlighted).length,
        },
      );

      return recommendations;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'StyleMatcher',
        'get_products_for_multiple_logos',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Highlight products based on style compatibility
  List<int> getHighlightedProductIds(
    LogoStyle logoStyle,
    List<Product> products, {
    double threshold = 0.7,
  }) {
    return products
        .where((product) {
          final productStyle = _inferProductStylePublic(product);
          final score = calculateStyleCompatibility(logoStyle, productStyle);
          return score >= threshold;
        })
        .map((p) => p.id)
        .toList();
  }

  // ============ Private Helper Methods for Extension ============

  /// Public wrapper for _inferProductStyle
  ProductStyle _inferProductStylePublic(Product product) {
    final name = product.name.toLowerCase();
    final category = product.category?.toLowerCase() ?? '';
    final description = product.description.toLowerCase();

    if (_containsAnyPublic(name + category + description, [
      'sport',
      'athletic',
      'performance',
      'gym',
      'fitness',
    ])) {
      return ProductStyle.sporty;
    }
    if (_containsAnyPublic(name + category + description, [
      'formal',
      'business',
      'office',
      'professional',
      'suit',
    ])) {
      return ProductStyle.formal;
    }
    if (_containsAnyPublic(name + category + description, [
      'vintage',
      'retro',
      'classic',
      'old school',
    ])) {
      return ProductStyle.vintage;
    }
    if (_containsAnyPublic(name + category + description, [
      'street',
      'urban',
      'hip hop',
      'skate',
    ])) {
      return ProductStyle.streetwear;
    }
    if (_containsAnyPublic(name + category + description, [
      'minimal',
      'simple',
      'clean',
      'basic',
    ])) {
      return ProductStyle.minimalist;
    }
    if (_containsAnyPublic(name + category + description, [
      'luxury',
      'premium',
      'designer',
      'exclusive',
    ])) {
      return ProductStyle.luxury;
    }
    if (_containsAnyPublic(name + category + description, [
      'work',
      'durable',
      'heavy duty',
      'utility',
    ])) {
      return ProductStyle.workwear;
    }
    if (_containsAnyPublic(name + category + description, [
      'athleisure',
      'comfort',
      'lounge',
      'yoga',
    ])) {
      return ProductStyle.athleisure;
    }
    if (_containsAnyPublic(name + category + description, [
      'boho',
      'bohemian',
      'artistic',
      'eclectic',
    ])) {
      return ProductStyle.bohemian;
    }

    return ProductStyle.casual;
  }

  bool _containsAnyPublic(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  /// Generate reason for style mismatch
  String _generateMismatchReason(
    LogoStyle logoStyle,
    ProductStyle productStyle,
    double score,
  ) {
    if (score >= 0.7) {
      return 'This combination works well - no significant style mismatch.';
    }

    final buffer = StringBuffer();
    buffer.write('Your ${logoStyle.displayName.toLowerCase()} logo ');

    // Specific mismatch reasons
    if (logoStyle == LogoStyle.corporate &&
        productStyle == ProductStyle.streetwear) {
      buffer.write(
        'has a professional, business-oriented aesthetic that contrasts with '
        'the casual, urban vibe of streetwear products.',
      );
    } else if (logoStyle == LogoStyle.vintage &&
        productStyle == ProductStyle.minimalist) {
      buffer.write(
        'features retro, detailed elements that may feel out of place on '
        'clean, simple minimalist products.',
      );
    } else if (logoStyle == LogoStyle.artistic &&
        productStyle == ProductStyle.formal) {
      buffer.write(
        'has creative, expressive elements that may not align with the '
        'professional, structured nature of formal wear.',
      );
    } else if (logoStyle == LogoStyle.minimalist &&
        productStyle == ProductStyle.bohemian) {
      buffer.write(
        'emphasizes simplicity and clean lines, which contrasts with the '
        'eclectic, detailed nature of bohemian style.',
      );
    } else if (logoStyle == LogoStyle.handwritten &&
        productStyle == ProductStyle.sporty) {
      buffer.write(
        'has a personal, artistic feel that may not match the dynamic, '
        'performance-oriented aesthetic of sporty products.',
      );
    } else {
      buffer.write(
        'has a ${logoStyle.displayName.toLowerCase()} aesthetic that may not '
        'harmonize well with ${productStyle.displayName.toLowerCase()} products.',
      );
    }

    return buffer.toString();
  }

  /// Generate suggestion for style mismatch
  String _generateMismatchSuggestion(
    LogoStyle logoStyle,
    ProductStyle productStyle,
  ) {
    // Get recommended product styles for this logo
    final recommended = _getRecommendedProductStyles(logoStyle);

    if (recommended.isEmpty) {
      return 'Consider exploring different product categories that might better complement your logo style.';
    }

    final topRecommendations = recommended
        .take(3)
        .map((s) => s.displayName.toLowerCase())
        .join(', ');

    return 'For your ${logoStyle.displayName.toLowerCase()} logo, consider '
        '$topRecommendations products for a more cohesive look.';
  }

  /// Get recommended product styles for a logo style
  List<ProductStyle> _getRecommendedProductStyles(LogoStyle logoStyle) {
    final compatibilityMap = StyleMatcher._styleCompatibility[logoStyle];
    if (compatibilityMap == null) {
      return [ProductStyle.casual];
    }

    final sortedStyles =
        compatibilityMap.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return sortedStyles.where((e) => e.value >= 0.7).map((e) => e.key).toList();
  }

  /// Calculate compatibility between two logo styles
  double _calculateLogoStyleCompatibility(LogoStyle style1, LogoStyle style2) {
    // Same style is perfectly compatible
    if (style1 == style2) return 1.0;

    // Define style groups that work well together
    const modernGroup = [
      LogoStyle.modern,
      LogoStyle.geometric,
      LogoStyle.minimalist,
    ];
    const classicGroup = [
      LogoStyle.classic,
      LogoStyle.vintage,
      LogoStyle.corporate,
    ];
    const creativeGroup = [LogoStyle.artistic, LogoStyle.handwritten];

    // Check if both styles are in the same group
    if (modernGroup.contains(style1) && modernGroup.contains(style2)) {
      return 0.85;
    }
    if (classicGroup.contains(style1) && classicGroup.contains(style2)) {
      return 0.8;
    }
    if (creativeGroup.contains(style1) && creativeGroup.contains(style2)) {
      return 0.75;
    }

    // Cross-group compatibility
    if ((modernGroup.contains(style1) && classicGroup.contains(style2)) ||
        (classicGroup.contains(style1) && modernGroup.contains(style2))) {
      return 0.5;
    }

    // Default moderate compatibility
    return 0.6;
  }

  /// Find product styles that work with all logos
  List<ProductStyle> _findCommonProductStyles(List<LogoStyle> logoStyles) {
    if (logoStyles.isEmpty) return [];

    // Start with all product styles
    var commonStyles = ProductStyle.values.toList();

    // Filter to styles that have good compatibility with all logos
    commonStyles =
        commonStyles.where((productStyle) {
          for (final logoStyle in logoStyles) {
            final score = calculateStyleCompatibility(logoStyle, productStyle);
            if (score < 0.5) return false;
          }
          return true;
        }).toList();

    // Sort by average compatibility
    commonStyles.sort((a, b) {
      double avgA = 0, avgB = 0;
      for (final logoStyle in logoStyles) {
        avgA += calculateStyleCompatibility(logoStyle, a);
        avgB += calculateStyleCompatibility(logoStyle, b);
      }
      return avgB.compareTo(avgA);
    });

    return commonStyles.take(5).toList();
  }

  /// Generate explanation for multi-logo compatibility
  String _generateMultiLogoExplanation(
    List<LogoStyle> logoStyles,
    double score,
    bool areCompatible,
  ) {
    final styleNames = logoStyles
        .map((s) => s.displayName.toLowerCase())
        .join(', ');

    if (areCompatible && score >= 0.7) {
      return 'Your logos ($styleNames) work well together and can be used on the same products.';
    } else if (areCompatible) {
      return 'Your logos ($styleNames) are compatible, though some products may work better than others.';
    } else {
      return 'Your logos ($styleNames) have contrasting styles. Consider using them on different products '
          'or selecting products that can bridge these style differences.';
    }
  }

  /// Generate explanation for multi-logo product match
  String _generateMultiLogoProductExplanation(
    List<LogoStyle> logoStyles,
    ProductStyle productStyle,
    double score,
  ) {
    if (score >= 0.7) {
      return 'This ${productStyle.displayName.toLowerCase()} product works well with all your logos.';
    } else if (score >= 0.5) {
      return 'This ${productStyle.displayName.toLowerCase()} product is acceptable for your logo combination, '
          'though some logos may fit better than others.';
    } else {
      return 'This ${productStyle.displayName.toLowerCase()} product may not be ideal for your logo combination.';
    }
  }

  /// Get strengths for multi-logo match
  List<String> _getMultiLogoMatchStrengths(
    List<LogoStyle> logoStyles,
    ProductStyle productStyle,
    double score,
  ) {
    final strengths = <String>[];

    if (score >= 0.7) {
      strengths.add('Works well with all logos');
    }
    if (score >= 0.8) {
      strengths.add('Excellent style harmony');
    }

    // Check if product style is in recommended list for all logos
    bool universalMatch = true;
    for (final logoStyle in logoStyles) {
      final recommended = _getRecommendedProductStyles(logoStyle);
      if (!recommended.contains(productStyle)) {
        universalMatch = false;
        break;
      }
    }
    if (universalMatch) {
      strengths.add('Recommended for all logo styles');
    }

    return strengths;
  }
}
