import 'logo_analysis_result.dart';

/// Result of style matching analysis
class StyleMatchResult {
  final LogoStyle logoStyle;
  final List<ProductRecommendation> recommendations;
  final List<StyleMismatchExplanation> mismatches;
  final double overallConfidence;

  const StyleMatchResult({
    required this.logoStyle,
    required this.recommendations,
    required this.mismatches,
    required this.overallConfidence,
  });

  Map<String, dynamic> toJson() {
    return {
      'logoStyle': logoStyle.name,
      'recommendations': recommendations.map((r) => r.toJson()).toList(),
      'mismatches': mismatches.map((m) => m.toJson()).toList(),
      'overallConfidence': overallConfidence,
    };
  }

  factory StyleMatchResult.fromJson(Map<String, dynamic> json) {
    return StyleMatchResult(
      logoStyle: LogoStyle.values.firstWhere(
        (s) => s.name == json['logoStyle'],
        orElse: () => LogoStyle.unknown,
      ),
      recommendations:
          (json['recommendations'] as List)
              .map((r) => ProductRecommendation.fromJson(r))
              .toList(),
      mismatches:
          (json['mismatches'] as List)
              .map((m) => StyleMismatchExplanation.fromJson(m))
              .toList(),
      overallConfidence: json['overallConfidence'].toDouble(),
    );
  }
}

/// Product recommendation based on style matching
class ProductRecommendation {
  final int productId;
  final String productName;
  final String? productCategory;
  final ProductStyle productStyle;
  final double compatibilityScore;
  final String explanation;
  final List<String> strengths;
  final bool isHighlighted;

  const ProductRecommendation({
    required this.productId,
    required this.productName,
    this.productCategory,
    required this.productStyle,
    required this.compatibilityScore,
    required this.explanation,
    required this.strengths,
    required this.isHighlighted,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'productCategory': productCategory,
      'productStyle': productStyle.name,
      'compatibilityScore': compatibilityScore,
      'explanation': explanation,
      'strengths': strengths,
      'isHighlighted': isHighlighted,
    };
  }

  factory ProductRecommendation.fromJson(Map<String, dynamic> json) {
    return ProductRecommendation(
      productId: json['productId'],
      productName: json['productName'],
      productCategory: json['productCategory'],
      productStyle: ProductStyle.values.firstWhere(
        (s) => s.name == json['productStyle'],
        orElse: () => ProductStyle.casual,
      ),
      compatibilityScore: json['compatibilityScore'].toDouble(),
      explanation: json['explanation'],
      strengths: List<String>.from(json['strengths']),
      isHighlighted: json['isHighlighted'],
    );
  }
}

/// Explanation for style mismatch
class StyleMismatchExplanation {
  final int productId;
  final String productName;
  final ProductStyle productStyle;
  final LogoStyle logoStyle;
  final String reason;
  final String suggestion;
  final double mismatchSeverity; // 0.0 to 1.0

  const StyleMismatchExplanation({
    required this.productId,
    required this.productName,
    required this.productStyle,
    required this.logoStyle,
    required this.reason,
    required this.suggestion,
    required this.mismatchSeverity,
  });

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'productStyle': productStyle.name,
      'logoStyle': logoStyle.name,
      'reason': reason,
      'suggestion': suggestion,
      'mismatchSeverity': mismatchSeverity,
    };
  }

  factory StyleMismatchExplanation.fromJson(Map<String, dynamic> json) {
    return StyleMismatchExplanation(
      productId: json['productId'],
      productName: json['productName'],
      productStyle: ProductStyle.values.firstWhere(
        (s) => s.name == json['productStyle'],
        orElse: () => ProductStyle.casual,
      ),
      logoStyle: LogoStyle.values.firstWhere(
        (s) => s.name == json['logoStyle'],
        orElse: () => LogoStyle.unknown,
      ),
      reason: json['reason'],
      suggestion: json['suggestion'],
      mismatchSeverity: json['mismatchSeverity'].toDouble(),
    );
  }
}

/// Product style classification
enum ProductStyle {
  casual,
  formal,
  sporty,
  streetwear,
  vintage,
  minimalist,
  luxury,
  workwear,
  athleisure,
  bohemian,
}

/// Extension for ProductStyle display names
extension ProductStyleExtension on ProductStyle {
  String get displayName {
    switch (this) {
      case ProductStyle.casual:
        return 'Casual';
      case ProductStyle.formal:
        return 'Formal';
      case ProductStyle.sporty:
        return 'Sporty';
      case ProductStyle.streetwear:
        return 'Streetwear';
      case ProductStyle.vintage:
        return 'Vintage';
      case ProductStyle.minimalist:
        return 'Minimalist';
      case ProductStyle.luxury:
        return 'Luxury';
      case ProductStyle.workwear:
        return 'Workwear';
      case ProductStyle.athleisure:
        return 'Athleisure';
      case ProductStyle.bohemian:
        return 'Bohemian';
    }
  }

  String get description {
    switch (this) {
      case ProductStyle.casual:
        return 'Relaxed, everyday wear suitable for informal occasions';
      case ProductStyle.formal:
        return 'Professional and elegant attire for business or special events';
      case ProductStyle.sporty:
        return 'Athletic and performance-oriented clothing';
      case ProductStyle.streetwear:
        return 'Urban, trendy fashion with bold statements';
      case ProductStyle.vintage:
        return 'Classic, retro-inspired designs with timeless appeal';
      case ProductStyle.minimalist:
        return 'Clean, simple designs with understated elegance';
      case ProductStyle.luxury:
        return 'Premium, high-end fashion with sophisticated details';
      case ProductStyle.workwear:
        return 'Durable, functional clothing for professional settings';
      case ProductStyle.athleisure:
        return 'Comfortable athletic wear suitable for casual settings';
      case ProductStyle.bohemian:
        return 'Free-spirited, artistic designs with eclectic patterns';
    }
  }
}

/// Extension for LogoStyle display names
extension LogoStyleExtension on LogoStyle {
  String get displayName {
    switch (this) {
      case LogoStyle.minimalist:
        return 'Minimalist';
      case LogoStyle.vintage:
        return 'Vintage';
      case LogoStyle.corporate:
        return 'Corporate';
      case LogoStyle.artistic:
        return 'Artistic';
      case LogoStyle.geometric:
        return 'Geometric';
      case LogoStyle.handwritten:
        return 'Handwritten';
      case LogoStyle.modern:
        return 'Modern';
      case LogoStyle.classic:
        return 'Classic';
      case LogoStyle.unknown:
        return 'Unknown';
    }
  }

  String get description {
    switch (this) {
      case LogoStyle.minimalist:
        return 'Clean, simple design with minimal elements';
      case LogoStyle.vintage:
        return 'Retro-inspired with classic typography and aged aesthetics';
      case LogoStyle.corporate:
        return 'Professional, business-oriented design';
      case LogoStyle.artistic:
        return 'Creative, expressive design with unique elements';
      case LogoStyle.geometric:
        return 'Based on geometric shapes and patterns';
      case LogoStyle.handwritten:
        return 'Script or hand-drawn appearance';
      case LogoStyle.modern:
        return 'Contemporary design with current trends';
      case LogoStyle.classic:
        return 'Timeless, traditional design elements';
      case LogoStyle.unknown:
        return 'Style could not be determined';
    }
  }
}

/// Multi-logo compatibility result
class MultiLogoCompatibility {
  final List<LogoStyle> logoStyles;
  final bool areCompatible;
  final double compatibilityScore;
  final String explanation;
  final List<ProductStyle> recommendedProductStyles;
  final List<String> concerns;

  const MultiLogoCompatibility({
    required this.logoStyles,
    required this.areCompatible,
    required this.compatibilityScore,
    required this.explanation,
    required this.recommendedProductStyles,
    required this.concerns,
  });

  Map<String, dynamic> toJson() {
    return {
      'logoStyles': logoStyles.map((s) => s.name).toList(),
      'areCompatible': areCompatible,
      'compatibilityScore': compatibilityScore,
      'explanation': explanation,
      'recommendedProductStyles':
          recommendedProductStyles.map((s) => s.name).toList(),
      'concerns': concerns,
    };
  }

  factory MultiLogoCompatibility.fromJson(Map<String, dynamic> json) {
    return MultiLogoCompatibility(
      logoStyles:
          (json['logoStyles'] as List)
              .map(
                (s) => LogoStyle.values.firstWhere(
                  (style) => style.name == s,
                  orElse: () => LogoStyle.unknown,
                ),
              )
              .toList(),
      areCompatible: json['areCompatible'],
      compatibilityScore: json['compatibilityScore'].toDouble(),
      explanation: json['explanation'],
      recommendedProductStyles:
          (json['recommendedProductStyles'] as List)
              .map(
                (s) => ProductStyle.values.firstWhere(
                  (style) => style.name == s,
                  orElse: () => ProductStyle.casual,
                ),
              )
              .toList(),
      concerns: List<String>.from(json['concerns']),
    );
  }
}

/// Style detection confidence
class StyleDetectionResult {
  final LogoStyle primaryStyle;
  final double confidence;
  final Map<LogoStyle, double> styleScores;
  final List<String> detectedFeatures;

  const StyleDetectionResult({
    required this.primaryStyle,
    required this.confidence,
    required this.styleScores,
    required this.detectedFeatures,
  });

  Map<String, dynamic> toJson() {
    return {
      'primaryStyle': primaryStyle.name,
      'confidence': confidence,
      'styleScores': styleScores.map((k, v) => MapEntry(k.name, v)),
      'detectedFeatures': detectedFeatures,
    };
  }

  factory StyleDetectionResult.fromJson(Map<String, dynamic> json) {
    return StyleDetectionResult(
      primaryStyle: LogoStyle.values.firstWhere(
        (s) => s.name == json['primaryStyle'],
        orElse: () => LogoStyle.unknown,
      ),
      confidence: json['confidence'].toDouble(),
      styleScores: (json['styleScores'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(
          LogoStyle.values.firstWhere(
            (s) => s.name == k,
            orElse: () => LogoStyle.unknown,
          ),
          v.toDouble(),
        ),
      ),
      detectedFeatures: List<String>.from(json['detectedFeatures']),
    );
  }
}
