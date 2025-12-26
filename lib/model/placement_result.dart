import 'package:flutter/material.dart';

/// Result of placement analysis containing all placement suggestions
class PlacementResult {
  final List<PlacementSuggestion> suggestions;
  final ProductDimensions productDimensions;
  final List<PlacementArea> availableAreas;
  final List<ProductConstraint> constraints;
  final DateTime analyzedAt;

  const PlacementResult({
    required this.suggestions,
    required this.productDimensions,
    required this.availableAreas,
    required this.constraints,
    required this.analyzedAt,
  });

  /// Get the top-ranked suggestion
  PlacementSuggestion? get topSuggestion =>
      suggestions.isNotEmpty ? suggestions.first : null;

  /// Get suggestions filtered by minimum confidence score
  List<PlacementSuggestion> getSuggestionsAboveConfidence(
    double minConfidence,
  ) {
    return suggestions
        .where((s) => s.confidenceScore >= minConfidence)
        .toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'suggestions': suggestions.map((s) => s.toJson()).toList(),
      'productDimensions': productDimensions.toJson(),
      'availableAreas': availableAreas.map((a) => a.toJson()).toList(),
      'constraints': constraints.map((c) => c.toJson()).toList(),
      'analyzedAt': analyzedAt.toIso8601String(),
    };
  }

  factory PlacementResult.fromJson(Map<String, dynamic> json) {
    return PlacementResult(
      suggestions:
          (json['suggestions'] as List)
              .map((s) => PlacementSuggestion.fromJson(s))
              .toList(),
      productDimensions: ProductDimensions.fromJson(json['productDimensions']),
      availableAreas:
          (json['availableAreas'] as List)
              .map((a) => PlacementArea.fromJson(a))
              .toList(),
      constraints:
          (json['constraints'] as List)
              .map((c) => ProductConstraint.fromJson(c))
              .toList(),
      analyzedAt: DateTime.parse(json['analyzedAt']),
    );
  }
}

/// A single placement suggestion with position, size, and confidence
class PlacementSuggestion {
  final PlacementArea area;
  final Offset position;
  final Size recommendedSize;
  final double confidenceScore;
  final String reasoning;
  final List<ProductConstraint> constraints;
  final int rank;

  const PlacementSuggestion({
    required this.area,
    required this.position,
    required this.recommendedSize,
    required this.confidenceScore,
    required this.reasoning,
    required this.constraints,
    required this.rank,
  });

  /// Check if this placement has any constraint violations
  bool get hasConstraintViolations =>
      constraints.any((c) => c.type == ConstraintType.violation);

  /// Get constraint warnings (non-blocking issues)
  List<ProductConstraint> get warnings =>
      constraints.where((c) => c.type == ConstraintType.warning).toList();

  Map<String, dynamic> toJson() {
    return {
      'area': area.toJson(),
      'position': {'dx': position.dx, 'dy': position.dy},
      'recommendedSize': {
        'width': recommendedSize.width,
        'height': recommendedSize.height,
      },
      'confidenceScore': confidenceScore,
      'reasoning': reasoning,
      'constraints': constraints.map((c) => c.toJson()).toList(),
      'rank': rank,
    };
  }

  factory PlacementSuggestion.fromJson(Map<String, dynamic> json) {
    return PlacementSuggestion(
      area: PlacementArea.fromJson(json['area']),
      position: Offset(
        json['position']['dx'].toDouble(),
        json['position']['dy'].toDouble(),
      ),
      recommendedSize: Size(
        json['recommendedSize']['width'].toDouble(),
        json['recommendedSize']['height'].toDouble(),
      ),
      confidenceScore: json['confidenceScore'].toDouble(),
      reasoning: json['reasoning'],
      constraints:
          (json['constraints'] as List)
              .map((c) => ProductConstraint.fromJson(c))
              .toList(),
      rank: json['rank'],
    );
  }

  PlacementSuggestion copyWith({
    PlacementArea? area,
    Offset? position,
    Size? recommendedSize,
    double? confidenceScore,
    String? reasoning,
    List<ProductConstraint>? constraints,
    int? rank,
  }) {
    return PlacementSuggestion(
      area: area ?? this.area,
      position: position ?? this.position,
      recommendedSize: recommendedSize ?? this.recommendedSize,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      reasoning: reasoning ?? this.reasoning,
      constraints: constraints ?? this.constraints,
      rank: rank ?? this.rank,
    );
  }
}

/// Defines a placement area on a product
class PlacementArea {
  final String areaId;
  final String name;
  final Rect bounds;
  final List<ProductConstraint> constraints;
  final PlacementType type;
  final double priority; // Higher priority = more recommended

  const PlacementArea({
    required this.areaId,
    required this.name,
    required this.bounds,
    required this.constraints,
    required this.type,
    this.priority = 1.0,
  });

  /// Get the center point of this area
  Offset get center => bounds.center;

  /// Get the size of this area
  Size get size => bounds.size;

  /// Check if a logo of given size fits in this area
  bool canFitLogo(Size logoSize) {
    return logoSize.width <= bounds.width && logoSize.height <= bounds.height;
  }

  /// Calculate the maximum logo size that fits in this area while maintaining aspect ratio
  Size calculateMaxLogoSize(double logoAspectRatio) {
    final areaAspectRatio = bounds.width / bounds.height;

    if (logoAspectRatio > areaAspectRatio) {
      // Logo is wider than area - constrain by width
      return Size(bounds.width, bounds.width / logoAspectRatio);
    } else {
      // Logo is taller than area - constrain by height
      return Size(bounds.height * logoAspectRatio, bounds.height);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'areaId': areaId,
      'name': name,
      'bounds': {
        'left': bounds.left,
        'top': bounds.top,
        'right': bounds.right,
        'bottom': bounds.bottom,
      },
      'constraints': constraints.map((c) => c.toJson()).toList(),
      'type': type.name,
      'priority': priority,
    };
  }

  factory PlacementArea.fromJson(Map<String, dynamic> json) {
    return PlacementArea(
      areaId: json['areaId'],
      name: json['name'],
      bounds: Rect.fromLTRB(
        json['bounds']['left'].toDouble(),
        json['bounds']['top'].toDouble(),
        json['bounds']['right'].toDouble(),
        json['bounds']['bottom'].toDouble(),
      ),
      constraints:
          (json['constraints'] as List)
              .map((c) => ProductConstraint.fromJson(c))
              .toList(),
      type: PlacementType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => PlacementType.custom,
      ),
      priority: json['priority']?.toDouble() ?? 1.0,
    );
  }
}

/// Types of placement areas on products
enum PlacementType {
  frontCenter,
  frontLeft,
  frontRight,
  backCenter,
  backLeft,
  backRight,
  sleeve,
  pocket,
  collar,
  hem,
  fullFront,
  fullBack,
  custom,
}

/// Product dimensions for placement calculations
class ProductDimensions {
  final double width;
  final double height;
  final ProductType productType;
  final String? size; // S, M, L, XL, etc.

  const ProductDimensions({
    required this.width,
    required this.height,
    required this.productType,
    this.size,
  });

  double get aspectRatio => width / height;

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'productType': productType.name,
      'size': size,
    };
  }

  factory ProductDimensions.fromJson(Map<String, dynamic> json) {
    return ProductDimensions(
      width: json['width'].toDouble(),
      height: json['height'].toDouble(),
      productType: ProductType.values.firstWhere(
        (t) => t.name == json['productType'],
        orElse: () => ProductType.other,
      ),
      size: json['size'],
    );
  }
}

/// Types of products for placement analysis
enum ProductType {
  tShirt,
  hoodie,
  sweater,
  polo,
  tankTop,
  longSleeve,
  jacket,
  cap,
  mug,
  pillow,
  bag,
  phoneCase,
  other,
}

/// Product constraints that affect logo placement
class ProductConstraint {
  final String constraintId;
  final String name;
  final String description;
  final ConstraintType type;
  final Rect? affectedArea;

  const ProductConstraint({
    required this.constraintId,
    required this.name,
    required this.description,
    required this.type,
    this.affectedArea,
  });

  Map<String, dynamic> toJson() {
    return {
      'constraintId': constraintId,
      'name': name,
      'description': description,
      'type': type.name,
      'affectedArea':
          affectedArea != null
              ? {
                'left': affectedArea!.left,
                'top': affectedArea!.top,
                'right': affectedArea!.right,
                'bottom': affectedArea!.bottom,
              }
              : null,
    };
  }

  factory ProductConstraint.fromJson(Map<String, dynamic> json) {
    return ProductConstraint(
      constraintId: json['constraintId'],
      name: json['name'],
      description: json['description'],
      type: ConstraintType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => ConstraintType.info,
      ),
      affectedArea:
          json['affectedArea'] != null
              ? Rect.fromLTRB(
                json['affectedArea']['left'].toDouble(),
                json['affectedArea']['top'].toDouble(),
                json['affectedArea']['right'].toDouble(),
                json['affectedArea']['bottom'].toDouble(),
              )
              : null,
    );
  }
}

/// Types of constraints
enum ConstraintType {
  seam, // Seam line that should be avoided
  pocket, // Pocket area
  collar, // Collar area
  button, // Button area
  zipper, // Zipper area
  print, // Existing print area
  warning, // Non-blocking warning
  violation, // Blocking constraint violation
  info, // Informational constraint
}

/// Logo data for placement calculations
class LogoData {
  final String logoId;
  final double width;
  final double height;
  final bool hasTransparency;
  final String? publicUrl;

  const LogoData({
    required this.logoId,
    required this.width,
    required this.height,
    this.hasTransparency = false,
    this.publicUrl,
  });

  double get aspectRatio => width / height;

  Map<String, dynamic> toJson() {
    return {
      'logoId': logoId,
      'width': width,
      'height': height,
      'hasTransparency': hasTransparency,
      'publicUrl': publicUrl,
    };
  }

  factory LogoData.fromJson(Map<String, dynamic> json) {
    return LogoData(
      logoId: json['logoId'],
      width: json['width'].toDouble(),
      height: json['height'].toDouble(),
      hasTransparency: json['hasTransparency'] ?? false,
      publicUrl: json['publicUrl'],
    );
  }
}

/// User preferences for placement suggestions
/// Used to customize the placement algorithm behavior
class PlacementPreferences {
  /// Minimum size ratio (logo size / area size)
  final double? minSizeRatio;

  /// Maximum size ratio (logo size / area size)
  final double? maxSizeRatio;

  /// Target size ratio for automatic sizing
  final double? targetSizeRatio;

  /// Preferred placement types
  final List<PlacementType>? preferredTypes;

  /// Excluded placement types
  final List<PlacementType>? excludedTypes;

  /// Position bias within placement areas
  final PositionBias? positionBias;

  const PlacementPreferences({
    this.minSizeRatio,
    this.maxSizeRatio,
    this.targetSizeRatio,
    this.preferredTypes,
    this.excludedTypes,
    this.positionBias,
  });

  Map<String, dynamic> toJson() {
    return {
      'minSizeRatio': minSizeRatio,
      'maxSizeRatio': maxSizeRatio,
      'targetSizeRatio': targetSizeRatio,
      'preferredTypes': preferredTypes?.map((t) => t.name).toList(),
      'excludedTypes': excludedTypes?.map((t) => t.name).toList(),
      'positionBias': positionBias?.name,
    };
  }

  factory PlacementPreferences.fromJson(Map<String, dynamic> json) {
    return PlacementPreferences(
      minSizeRatio: json['minSizeRatio']?.toDouble(),
      maxSizeRatio: json['maxSizeRatio']?.toDouble(),
      targetSizeRatio: json['targetSizeRatio']?.toDouble(),
      preferredTypes:
          json['preferredTypes'] != null
              ? (json['preferredTypes'] as List)
                  .map(
                    (t) => PlacementType.values.firstWhere(
                      (pt) => pt.name == t,
                      orElse: () => PlacementType.custom,
                    ),
                  )
                  .toList()
              : null,
      excludedTypes:
          json['excludedTypes'] != null
              ? (json['excludedTypes'] as List)
                  .map(
                    (t) => PlacementType.values.firstWhere(
                      (pt) => pt.name == t,
                      orElse: () => PlacementType.custom,
                    ),
                  )
                  .toList()
              : null,
      positionBias:
          json['positionBias'] != null
              ? PositionBias.values.firstWhere(
                (pb) => pb.name == json['positionBias'],
                orElse: () => PositionBias.center,
              )
              : null,
    );
  }

  /// Create a copy with modified values
  PlacementPreferences copyWith({
    double? minSizeRatio,
    double? maxSizeRatio,
    double? targetSizeRatio,
    List<PlacementType>? preferredTypes,
    List<PlacementType>? excludedTypes,
    PositionBias? positionBias,
  }) {
    return PlacementPreferences(
      minSizeRatio: minSizeRatio ?? this.minSizeRatio,
      maxSizeRatio: maxSizeRatio ?? this.maxSizeRatio,
      targetSizeRatio: targetSizeRatio ?? this.targetSizeRatio,
      preferredTypes: preferredTypes ?? this.preferredTypes,
      excludedTypes: excludedTypes ?? this.excludedTypes,
      positionBias: positionBias ?? this.positionBias,
    );
  }
}

/// Position bias for logo placement within an area
enum PositionBias {
  center,
  top,
  bottom,
  left,
  right,
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
}
