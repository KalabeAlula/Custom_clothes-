import 'package:flutter/material.dart';
import '../model/product.dart';
import '../model/placement_result.dart';
import '../utils/logger.dart';
import 'ai_service_base.dart';
import 'ai_error_handler.dart';

/// Engine for recommending optimal logo placement on products
///
/// Analyzes product dimensions, surfaces, and constraints to suggest
/// the best placement positions for logos.
class PlacementEngine extends AIServiceBase {
  PlacementEngine() : super(serviceName: 'PlacementEngine');

  /// Generate placement suggestions for a product-logo combination
  Future<PlacementResult> generatePlacements(
    Product product,
    LogoData logo,
  ) async {
    final analysisId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Starting placement analysis',
        category: LogCategory.general,
        component: 'PlacementEngine',
        operation: 'generate_placements',
        transactionId: analysisId,
        context: {
          'productId': product.id,
          'productName': product.name,
          'logoId': logo.logoId,
        },
      );

      // Check cache first
      final cacheKey = generateCacheKey('generate_placements', {
        'productId': product.id,
        'productCategory': product.category ?? 'unknown',
        'logoWidth': logo.width,
        'logoHeight': logo.height,
      });

      final cached = await getCachedResponse<PlacementResult>(cacheKey);
      if (cached != null) {
        AppLogger.i(
          'Using cached placement result',
          category: LogCategory.general,
          component: 'PlacementEngine',
          operation: 'generate_placements',
          transactionId: analysisId,
        );
        return cached;
      }

      // Analyze product dimensions
      final productDimensions = _analyzeProductDimensions(product);

      // Detect placement areas for this product type
      final availableAreas = _detectPlacementAreas(productDimensions);

      // Identify product constraints
      final constraints = _identifyConstraints(productDimensions);

      // Generate placement suggestions
      final suggestions = _generateSuggestions(
        productDimensions,
        availableAreas,
        constraints,
        logo,
      );

      final result = PlacementResult(
        suggestions: suggestions,
        productDimensions: productDimensions,
        availableAreas: availableAreas,
        constraints: constraints,
        analyzedAt: DateTime.now(),
      );

      // Cache the result
      await cacheResponse(cacheKey, result);

      AppLogger.i(
        'Placement analysis completed',
        category: LogCategory.general,
        component: 'PlacementEngine',
        operation: 'generate_placements',
        transactionId: analysisId,
        context: {
          'suggestionsCount': suggestions.length,
          'areasCount': availableAreas.length,
          'constraintsCount': constraints.length,
        },
      );

      return result;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'PlacementEngine',
        'generate_placements',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Analyze product dimensions based on product data
  ProductDimensions _analyzeProductDimensions(Product product) {
    final productType = _detectProductType(product);
    final dimensions = _getDefaultDimensions(productType);

    return ProductDimensions(
      width: dimensions.width,
      height: dimensions.height,
      productType: productType,
      size: product.sizes.isNotEmpty ? product.sizes.first : null,
    );
  }

  /// Detect product type from product data
  ProductType _detectProductType(Product product) {
    final name = product.name.toLowerCase();
    final category = (product.category ?? '').toLowerCase();
    final description = product.description.toLowerCase();

    // Check name, category, and description for product type keywords
    final searchText = '$name $category $description';

    if (searchText.contains('hoodie') || searchText.contains('hoody')) {
      return ProductType.hoodie;
    }
    if (searchText.contains('sweater') || searchText.contains('sweatshirt')) {
      return ProductType.sweater;
    }
    if (searchText.contains('polo')) {
      return ProductType.polo;
    }
    if (searchText.contains('tank') || searchText.contains('sleeveless')) {
      return ProductType.tankTop;
    }
    if (searchText.contains('long sleeve') ||
        searchText.contains('longsleeve')) {
      return ProductType.longSleeve;
    }
    if (searchText.contains('jacket') || searchText.contains('coat')) {
      return ProductType.jacket;
    }
    if (searchText.contains('cap') || searchText.contains('hat')) {
      return ProductType.cap;
    }
    if (searchText.contains('mug') || searchText.contains('cup')) {
      return ProductType.mug;
    }
    if (searchText.contains('pillow') || searchText.contains('cushion')) {
      return ProductType.pillow;
    }
    if (searchText.contains('bag') || searchText.contains('tote')) {
      return ProductType.bag;
    }
    if (searchText.contains('phone') || searchText.contains('case')) {
      return ProductType.phoneCase;
    }
    if (searchText.contains('t-shirt') ||
        searchText.contains('tshirt') ||
        searchText.contains('tee') ||
        searchText.contains('shirt')) {
      return ProductType.tShirt;
    }

    return ProductType.other;
  }

  /// Get default dimensions for a product type (in relative units)
  Size _getDefaultDimensions(ProductType productType) {
    switch (productType) {
      case ProductType.tShirt:
        return const Size(400, 500);
      case ProductType.hoodie:
        return const Size(450, 550);
      case ProductType.sweater:
        return const Size(440, 520);
      case ProductType.polo:
        return const Size(400, 480);
      case ProductType.tankTop:
        return const Size(380, 450);
      case ProductType.longSleeve:
        return const Size(420, 520);
      case ProductType.jacket:
        return const Size(460, 560);
      case ProductType.cap:
        return const Size(200, 150);
      case ProductType.mug:
        return const Size(300, 250);
      case ProductType.pillow:
        return const Size(400, 400);
      case ProductType.bag:
        return const Size(350, 400);
      case ProductType.phoneCase:
        return const Size(150, 300);
      case ProductType.other:
        return const Size(400, 500);
    }
  }

  /// Detect available placement areas for a product type
  List<PlacementArea> _detectPlacementAreas(ProductDimensions dimensions) {
    final areas = <PlacementArea>[];
    final width = dimensions.width;
    final height = dimensions.height;

    switch (dimensions.productType) {
      case ProductType.tShirt:
      case ProductType.polo:
      case ProductType.tankTop:
        areas.addAll(_getTShirtAreas(width, height));
        break;
      case ProductType.hoodie:
      case ProductType.sweater:
      case ProductType.longSleeve:
        areas.addAll(_getHoodieAreas(width, height));
        break;
      case ProductType.jacket:
        areas.addAll(_getJacketAreas(width, height));
        break;
      case ProductType.cap:
        areas.addAll(_getCapAreas(width, height));
        break;
      case ProductType.mug:
        areas.addAll(_getMugAreas(width, height));
        break;
      case ProductType.pillow:
        areas.addAll(_getPillowAreas(width, height));
        break;
      case ProductType.bag:
        areas.addAll(_getBagAreas(width, height));
        break;
      case ProductType.phoneCase:
        areas.addAll(_getPhoneCaseAreas(width, height));
        break;
      case ProductType.other:
        areas.addAll(_getGenericAreas(width, height));
        break;
    }

    return areas;
  }

  /// Get placement areas for t-shirt type products
  List<PlacementArea> _getTShirtAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'front_center',
        name: 'Front Center',
        bounds: Rect.fromLTWH(
          width * 0.15,
          height * 0.15,
          width * 0.7,
          height * 0.4,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'front_left_chest',
        name: 'Left Chest',
        bounds: Rect.fromLTWH(
          width * 0.55,
          height * 0.12,
          width * 0.25,
          height * 0.15,
        ),
        constraints: [],
        type: PlacementType.frontLeft,
        priority: 0.9,
      ),
      PlacementArea(
        areaId: 'front_right_chest',
        name: 'Right Chest',
        bounds: Rect.fromLTWH(
          width * 0.2,
          height * 0.12,
          width * 0.25,
          height * 0.15,
        ),
        constraints: [],
        type: PlacementType.frontRight,
        priority: 0.85,
      ),
      PlacementArea(
        areaId: 'back_center',
        name: 'Back Center',
        bounds: Rect.fromLTWH(
          width * 0.1,
          height * 0.1,
          width * 0.8,
          height * 0.5,
        ),
        constraints: [],
        type: PlacementType.backCenter,
        priority: 0.8,
      ),
      PlacementArea(
        areaId: 'full_front',
        name: 'Full Front',
        bounds: Rect.fromLTWH(
          width * 0.1,
          height * 0.1,
          width * 0.8,
          height * 0.6,
        ),
        constraints: [],
        type: PlacementType.fullFront,
        priority: 0.7,
      ),
    ];
  }

  /// Get placement areas for hoodie type products
  List<PlacementArea> _getHoodieAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'front_center',
        name: 'Front Center',
        bounds: Rect.fromLTWH(
          width * 0.15,
          height * 0.2,
          width * 0.7,
          height * 0.35,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'front_left_chest',
        name: 'Left Chest',
        bounds: Rect.fromLTWH(
          width * 0.55,
          height * 0.15,
          width * 0.25,
          height * 0.12,
        ),
        constraints: [],
        type: PlacementType.frontLeft,
        priority: 0.9,
      ),
      PlacementArea(
        areaId: 'back_center',
        name: 'Back Center',
        bounds: Rect.fromLTWH(
          width * 0.1,
          height * 0.15,
          width * 0.8,
          height * 0.45,
        ),
        constraints: [],
        type: PlacementType.backCenter,
        priority: 0.85,
      ),
      PlacementArea(
        areaId: 'sleeve_left',
        name: 'Left Sleeve',
        bounds: Rect.fromLTWH(
          width * 0.0,
          height * 0.2,
          width * 0.15,
          height * 0.25,
        ),
        constraints: [],
        type: PlacementType.sleeve,
        priority: 0.6,
      ),
      PlacementArea(
        areaId: 'sleeve_right',
        name: 'Right Sleeve',
        bounds: Rect.fromLTWH(
          width * 0.85,
          height * 0.2,
          width * 0.15,
          height * 0.25,
        ),
        constraints: [],
        type: PlacementType.sleeve,
        priority: 0.6,
      ),
    ];
  }

  /// Get placement areas for jacket type products
  List<PlacementArea> _getJacketAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'front_left_chest',
        name: 'Left Chest',
        bounds: Rect.fromLTWH(
          width * 0.55,
          height * 0.12,
          width * 0.25,
          height * 0.12,
        ),
        constraints: [],
        type: PlacementType.frontLeft,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'back_center',
        name: 'Back Center',
        bounds: Rect.fromLTWH(
          width * 0.1,
          height * 0.1,
          width * 0.8,
          height * 0.5,
        ),
        constraints: [],
        type: PlacementType.backCenter,
        priority: 0.95,
      ),
      PlacementArea(
        areaId: 'sleeve_left',
        name: 'Left Sleeve',
        bounds: Rect.fromLTWH(
          width * 0.0,
          height * 0.15,
          width * 0.12,
          height * 0.3,
        ),
        constraints: [],
        type: PlacementType.sleeve,
        priority: 0.7,
      ),
      PlacementArea(
        areaId: 'sleeve_right',
        name: 'Right Sleeve',
        bounds: Rect.fromLTWH(
          width * 0.88,
          height * 0.15,
          width * 0.12,
          height * 0.3,
        ),
        constraints: [],
        type: PlacementType.sleeve,
        priority: 0.7,
      ),
    ];
  }

  /// Get placement areas for cap products
  List<PlacementArea> _getCapAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'front_center',
        name: 'Front Panel',
        bounds: Rect.fromLTWH(
          width * 0.2,
          height * 0.2,
          width * 0.6,
          height * 0.5,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'side_left',
        name: 'Left Side',
        bounds: Rect.fromLTWH(
          width * 0.05,
          height * 0.25,
          width * 0.2,
          height * 0.4,
        ),
        constraints: [],
        type: PlacementType.frontLeft,
        priority: 0.7,
      ),
      PlacementArea(
        areaId: 'side_right',
        name: 'Right Side',
        bounds: Rect.fromLTWH(
          width * 0.75,
          height * 0.25,
          width * 0.2,
          height * 0.4,
        ),
        constraints: [],
        type: PlacementType.frontRight,
        priority: 0.7,
      ),
    ];
  }

  /// Get placement areas for mug products
  List<PlacementArea> _getMugAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'wrap_center',
        name: 'Center Wrap',
        bounds: Rect.fromLTWH(
          width * 0.1,
          height * 0.15,
          width * 0.8,
          height * 0.7,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'front_small',
        name: 'Front Small',
        bounds: Rect.fromLTWH(
          width * 0.25,
          height * 0.25,
          width * 0.5,
          height * 0.5,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 0.8,
      ),
    ];
  }

  /// Get placement areas for pillow products
  List<PlacementArea> _getPillowAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'center',
        name: 'Center',
        bounds: Rect.fromLTWH(
          width * 0.15,
          height * 0.15,
          width * 0.7,
          height * 0.7,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'full_cover',
        name: 'Full Cover',
        bounds: Rect.fromLTWH(
          width * 0.05,
          height * 0.05,
          width * 0.9,
          height * 0.9,
        ),
        constraints: [],
        type: PlacementType.fullFront,
        priority: 0.85,
      ),
    ];
  }

  /// Get placement areas for bag products
  List<PlacementArea> _getBagAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'front_center',
        name: 'Front Center',
        bounds: Rect.fromLTWH(
          width * 0.15,
          height * 0.2,
          width * 0.7,
          height * 0.5,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'front_small',
        name: 'Front Small',
        bounds: Rect.fromLTWH(
          width * 0.25,
          height * 0.3,
          width * 0.5,
          height * 0.3,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 0.8,
      ),
    ];
  }

  /// Get placement areas for phone case products
  List<PlacementArea> _getPhoneCaseAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'back_center',
        name: 'Back Center',
        bounds: Rect.fromLTWH(
          width * 0.1,
          height * 0.15,
          width * 0.8,
          height * 0.5,
        ),
        constraints: [],
        type: PlacementType.backCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'back_small',
        name: 'Back Small',
        bounds: Rect.fromLTWH(
          width * 0.2,
          height * 0.25,
          width * 0.6,
          height * 0.35,
        ),
        constraints: [],
        type: PlacementType.backCenter,
        priority: 0.85,
      ),
    ];
  }

  /// Get generic placement areas for unknown product types
  List<PlacementArea> _getGenericAreas(double width, double height) {
    return [
      PlacementArea(
        areaId: 'center',
        name: 'Center',
        bounds: Rect.fromLTWH(
          width * 0.15,
          height * 0.15,
          width * 0.7,
          height * 0.5,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 1.0,
      ),
      PlacementArea(
        areaId: 'top_center',
        name: 'Top Center',
        bounds: Rect.fromLTWH(
          width * 0.25,
          height * 0.1,
          width * 0.5,
          height * 0.25,
        ),
        constraints: [],
        type: PlacementType.frontCenter,
        priority: 0.8,
      ),
    ];
  }

  /// Identify product constraints based on product type
  List<ProductConstraint> _identifyConstraints(ProductDimensions dimensions) {
    final constraints = <ProductConstraint>[];
    final width = dimensions.width;
    final height = dimensions.height;

    switch (dimensions.productType) {
      case ProductType.tShirt:
        constraints.addAll(_getTShirtConstraints(width, height));
        break;
      case ProductType.polo:
        constraints.addAll(_getTShirtConstraints(width, height));
        constraints.addAll(_getPoloConstraints(width, height));
        break;
      case ProductType.hoodie:
      case ProductType.sweater:
        constraints.addAll(_getHoodieConstraints(width, height));
        break;
      case ProductType.jacket:
        constraints.addAll(_getJacketConstraints(width, height));
        break;
      default:
        // No specific constraints for other product types
        break;
    }

    return constraints;
  }

  /// Get constraints for t-shirt type products
  List<ProductConstraint> _getTShirtConstraints(double width, double height) {
    return [
      ProductConstraint(
        constraintId: 'collar_area',
        name: 'Collar Area',
        description: 'Avoid placing logo too close to the collar',
        type: ConstraintType.collar,
        affectedArea: Rect.fromLTWH(width * 0.3, 0, width * 0.4, height * 0.08),
      ),
      ProductConstraint(
        constraintId: 'shoulder_seam_left',
        name: 'Left Shoulder Seam',
        description: 'Seam line on left shoulder',
        type: ConstraintType.seam,
        affectedArea: Rect.fromLTWH(
          0,
          height * 0.05,
          width * 0.2,
          height * 0.02,
        ),
      ),
      ProductConstraint(
        constraintId: 'shoulder_seam_right',
        name: 'Right Shoulder Seam',
        description: 'Seam line on right shoulder',
        type: ConstraintType.seam,
        affectedArea: Rect.fromLTWH(
          width * 0.8,
          height * 0.05,
          width * 0.2,
          height * 0.02,
        ),
      ),
      ProductConstraint(
        constraintId: 'hem_area',
        name: 'Hem Area',
        description: 'Bottom hem of the shirt',
        type: ConstraintType.seam,
        affectedArea: Rect.fromLTWH(0, height * 0.95, width, height * 0.05),
      ),
    ];
  }

  /// Get constraints for hoodie type products
  List<ProductConstraint> _getHoodieConstraints(double width, double height) {
    return [
      ProductConstraint(
        constraintId: 'hood_area',
        name: 'Hood Area',
        description: 'Hood attachment area',
        type: ConstraintType.collar,
        affectedArea: Rect.fromLTWH(width * 0.25, 0, width * 0.5, height * 0.1),
      ),
      ProductConstraint(
        constraintId: 'kangaroo_pocket',
        name: 'Kangaroo Pocket',
        description: 'Front pocket area',
        type: ConstraintType.pocket,
        affectedArea: Rect.fromLTWH(
          width * 0.2,
          height * 0.55,
          width * 0.6,
          height * 0.2,
        ),
      ),
      ProductConstraint(
        constraintId: 'drawstring_area',
        name: 'Drawstring Area',
        description: 'Hood drawstring area',
        type: ConstraintType.info,
        affectedArea: Rect.fromLTWH(
          width * 0.35,
          height * 0.08,
          width * 0.3,
          height * 0.08,
        ),
      ),
    ];
  }

  /// Get constraints for jacket type products
  List<ProductConstraint> _getJacketConstraints(double width, double height) {
    return [
      ProductConstraint(
        constraintId: 'zipper_area',
        name: 'Zipper Area',
        description: 'Front zipper line',
        type: ConstraintType.zipper,
        affectedArea: Rect.fromLTWH(
          width * 0.48,
          height * 0.1,
          width * 0.04,
          height * 0.7,
        ),
      ),
      ProductConstraint(
        constraintId: 'collar_area',
        name: 'Collar Area',
        description: 'Jacket collar',
        type: ConstraintType.collar,
        affectedArea: Rect.fromLTWH(width * 0.3, 0, width * 0.4, height * 0.1),
      ),
      ProductConstraint(
        constraintId: 'pocket_left',
        name: 'Left Pocket',
        description: 'Left side pocket',
        type: ConstraintType.pocket,
        affectedArea: Rect.fromLTWH(
          width * 0.55,
          height * 0.45,
          width * 0.25,
          height * 0.15,
        ),
      ),
      ProductConstraint(
        constraintId: 'pocket_right',
        name: 'Right Pocket',
        description: 'Right side pocket',
        type: ConstraintType.pocket,
        affectedArea: Rect.fromLTWH(
          width * 0.2,
          height * 0.45,
          width * 0.25,
          height * 0.15,
        ),
      ),
    ];
  }

  /// Get constraints for polo type products
  List<ProductConstraint> _getPoloConstraints(double width, double height) {
    return [
      ProductConstraint(
        constraintId: 'collar_area',
        name: 'Polo Collar',
        description: 'Polo shirt collar area',
        type: ConstraintType.collar,
        affectedArea: Rect.fromLTWH(width * 0.3, 0, width * 0.4, height * 0.12),
      ),
      ProductConstraint(
        constraintId: 'button_placket',
        name: 'Button Placket',
        description: 'Front button area',
        type: ConstraintType.button,
        affectedArea: Rect.fromLTWH(
          width * 0.45,
          height * 0.08,
          width * 0.1,
          height * 0.2,
        ),
      ),
    ];
  }

  /// Generate placement suggestions based on areas, constraints, and logo
  List<PlacementSuggestion> _generateSuggestions(
    ProductDimensions dimensions,
    List<PlacementArea> areas,
    List<ProductConstraint> constraints,
    LogoData logo,
  ) {
    final suggestions = <PlacementSuggestion>[];

    for (final area in areas) {
      // Calculate optimal size for this area
      final optimalSize = calculateOptimalSize(area, logo);

      // Calculate position (centered in area)
      final position = Offset(
        area.bounds.left + (area.bounds.width - optimalSize.width) / 2,
        area.bounds.top + (area.bounds.height - optimalSize.height) / 2,
      );

      // Check for constraint violations
      final placementRect = Rect.fromLTWH(
        position.dx,
        position.dy,
        optimalSize.width,
        optimalSize.height,
      );
      final violatedConstraints = _checkConstraintViolations(
        placementRect,
        constraints,
      );

      // Calculate confidence score
      final confidenceScore = _calculateConfidenceScore(
        area,
        optimalSize,
        logo,
        violatedConstraints,
      );

      // Generate reasoning
      final reasoning = _generateReasoning(
        area,
        optimalSize,
        violatedConstraints,
        dimensions.productType,
      );

      suggestions.add(
        PlacementSuggestion(
          area: area,
          position: position,
          recommendedSize: optimalSize,
          confidenceScore: confidenceScore,
          reasoning: reasoning,
          constraints: violatedConstraints,
          rank: 0, // Will be set after sorting
        ),
      );
    }

    // Sort by confidence score and assign ranks
    suggestions.sort((a, b) => b.confidenceScore.compareTo(a.confidenceScore));
    for (int i = 0; i < suggestions.length; i++) {
      suggestions[i] = suggestions[i].copyWith(rank: i + 1);
    }

    return suggestions;
  }

  /// Calculate optimal logo size for a placement area
  Size calculateOptimalSize(PlacementArea area, LogoData logo) {
    final logoAspectRatio = logo.aspectRatio;
    final maxSize = area.calculateMaxLogoSize(logoAspectRatio);

    // Apply a scaling factor to leave some padding (80% of max)
    const scaleFactor = 0.8;
    return Size(maxSize.width * scaleFactor, maxSize.height * scaleFactor);
  }

  /// Check for constraint violations with a placement
  List<ProductConstraint> _checkConstraintViolations(
    Rect placementRect,
    List<ProductConstraint> constraints,
  ) {
    final violations = <ProductConstraint>[];

    for (final constraint in constraints) {
      if (constraint.affectedArea != null) {
        if (placementRect.overlaps(constraint.affectedArea!)) {
          // Determine severity based on overlap amount
          final intersection = placementRect.intersect(
            constraint.affectedArea!,
          );
          final overlapArea = intersection.width * intersection.height;
          final placementArea = placementRect.width * placementRect.height;
          final overlapRatio = overlapArea / placementArea;

          if (overlapRatio > 0.3) {
            // Significant overlap - violation
            violations.add(
              ProductConstraint(
                constraintId: constraint.constraintId,
                name: constraint.name,
                description: constraint.description,
                type: ConstraintType.violation,
                affectedArea: constraint.affectedArea,
              ),
            );
          } else if (overlapRatio > 0.1) {
            // Minor overlap - warning
            violations.add(
              ProductConstraint(
                constraintId: constraint.constraintId,
                name: constraint.name,
                description: constraint.description,
                type: ConstraintType.warning,
                affectedArea: constraint.affectedArea,
              ),
            );
          }
        }
      }
    }

    return violations;
  }

  /// Calculate confidence score for a placement suggestion
  double _calculateConfidenceScore(
    PlacementArea area,
    Size logoSize,
    LogoData logo,
    List<ProductConstraint> violations,
  ) {
    double score = area.priority;

    // Penalize for constraint violations
    for (final violation in violations) {
      if (violation.type == ConstraintType.violation) {
        score -= 0.3;
      } else if (violation.type == ConstraintType.warning) {
        score -= 0.1;
      }
    }

    // Bonus for good size fit
    final areaSize = area.size;
    final sizeRatio =
        (logoSize.width * logoSize.height) / (areaSize.width * areaSize.height);
    if (sizeRatio >= 0.3 && sizeRatio <= 0.7) {
      score += 0.1; // Good size fit bonus
    }

    // Bonus for centered placements
    if (area.type == PlacementType.frontCenter ||
        area.type == PlacementType.backCenter) {
      score += 0.05;
    }

    return score.clamp(0.0, 1.0);
  }

  /// Generate reasoning text for a placement suggestion
  String _generateReasoning(
    PlacementArea area,
    Size logoSize,
    List<ProductConstraint> violations,
    ProductType productType,
  ) {
    final reasons = <String>[];

    // Area-specific reasoning
    switch (area.type) {
      case PlacementType.frontCenter:
        reasons.add('Front center placement provides maximum visibility');
        break;
      case PlacementType.frontLeft:
      case PlacementType.frontRight:
        reasons.add('Chest placement is classic and professional');
        break;
      case PlacementType.backCenter:
        reasons.add('Back placement allows for larger logo display');
        break;
      case PlacementType.sleeve:
        reasons.add('Sleeve placement adds subtle branding');
        break;
      case PlacementType.fullFront:
      case PlacementType.fullBack:
        reasons.add('Full coverage creates bold visual impact');
        break;
      default:
        reasons.add('This area provides good logo visibility');
    }

    // Size reasoning
    final areaSize = area.size;
    final sizeRatio =
        (logoSize.width * logoSize.height) / (areaSize.width * areaSize.height);
    if (sizeRatio < 0.3) {
      reasons.add('Logo size is conservative for this area');
    } else if (sizeRatio > 0.7) {
      reasons.add('Logo fills most of the available space');
    } else {
      reasons.add('Logo size is well-balanced for this area');
    }

    // Constraint warnings
    if (violations.isNotEmpty) {
      final warningCount =
          violations.where((v) => v.type == ConstraintType.warning).length;
      final violationCount =
          violations.where((v) => v.type == ConstraintType.violation).length;

      if (violationCount > 0) {
        reasons.add('Note: Placement overlaps with ${violations.first.name}');
      } else if (warningCount > 0) {
        reasons.add('Minor overlap with ${violations.first.name}');
      }
    }

    return reasons.join('. ');
  }

  /// Optimize a placement for a specific area
  PlacementSuggestion optimizePlacement(
    Product product,
    LogoData logo,
    PlacementArea area,
  ) {
    final dimensions = _analyzeProductDimensions(product);
    final constraints = _identifyConstraints(dimensions);

    // Calculate optimal size
    final optimalSize = calculateOptimalSize(area, logo);

    // Find best position within the area (avoiding constraints)
    final position = _findOptimalPosition(area, optimalSize, constraints);

    // Check for violations at the optimized position
    final placementRect = Rect.fromLTWH(
      position.dx,
      position.dy,
      optimalSize.width,
      optimalSize.height,
    );
    final violations = _checkConstraintViolations(placementRect, constraints);

    // Calculate confidence
    final confidence = _calculateConfidenceScore(
      area,
      optimalSize,
      logo,
      violations,
    );

    // Generate reasoning
    final reasoning = _generateReasoning(
      area,
      optimalSize,
      violations,
      dimensions.productType,
    );

    return PlacementSuggestion(
      area: area,
      position: position,
      recommendedSize: optimalSize,
      confidenceScore: confidence,
      reasoning: reasoning,
      constraints: violations,
      rank: 1,
    );
  }

  /// Find optimal position within an area, avoiding constraints
  Offset _findOptimalPosition(
    PlacementArea area,
    Size logoSize,
    List<ProductConstraint> constraints,
  ) {
    // Start with centered position
    var bestPosition = Offset(
      area.bounds.left + (area.bounds.width - logoSize.width) / 2,
      area.bounds.top + (area.bounds.height - logoSize.height) / 2,
    );

    // Check if centered position has violations
    var placementRect = Rect.fromLTWH(
      bestPosition.dx,
      bestPosition.dy,
      logoSize.width,
      logoSize.height,
    );
    var violations = _checkConstraintViolations(placementRect, constraints);

    if (violations.isEmpty) {
      return bestPosition;
    }

    // Try alternative positions to avoid constraints
    final offsets = [
      const Offset(0, -20), // Move up
      const Offset(0, 20), // Move down
      const Offset(-20, 0), // Move left
      const Offset(20, 0), // Move right
      const Offset(-20, -20), // Move up-left
      const Offset(20, -20), // Move up-right
      const Offset(-20, 20), // Move down-left
      const Offset(20, 20), // Move down-right
    ];

    for (final offset in offsets) {
      final testPosition = bestPosition + offset;

      // Ensure position stays within area bounds
      if (testPosition.dx < area.bounds.left ||
          testPosition.dy < area.bounds.top ||
          testPosition.dx + logoSize.width > area.bounds.right ||
          testPosition.dy + logoSize.height > area.bounds.bottom) {
        continue;
      }

      placementRect = Rect.fromLTWH(
        testPosition.dx,
        testPosition.dy,
        logoSize.width,
        logoSize.height,
      );
      final testViolations = _checkConstraintViolations(
        placementRect,
        constraints,
      );

      if (testViolations.length < violations.length) {
        bestPosition = testPosition;
        violations = testViolations;

        if (violations.isEmpty) {
          break;
        }
      }
    }

    return bestPosition;
  }

  /// Validate a placement suggestion
  bool validatePlacement(Product product, PlacementSuggestion placement) {
    final dimensions = _analyzeProductDimensions(product);
    final constraints = _identifyConstraints(dimensions);

    // Check if placement is within product bounds
    if (placement.position.dx < 0 ||
        placement.position.dy < 0 ||
        placement.position.dx + placement.recommendedSize.width >
            dimensions.width ||
        placement.position.dy + placement.recommendedSize.height >
            dimensions.height) {
      return false;
    }

    // Check for blocking constraint violations
    final placementRect = Rect.fromLTWH(
      placement.position.dx,
      placement.position.dy,
      placement.recommendedSize.width,
      placement.recommendedSize.height,
    );
    final violations = _checkConstraintViolations(placementRect, constraints);

    // Return false if there are any blocking violations
    return !violations.any((v) => v.type == ConstraintType.violation);
  }

  /// Calculate optimal placement based on logo size and product type
  /// Returns the best placement suggestion with automatic size adjustment
  PlacementSuggestion calculateOptimalPlacement(
    Product product,
    LogoData logo, {
    PlacementType? preferredType,
    double? maxSizeRatio,
  }) {
    final dimensions = _analyzeProductDimensions(product);
    final areas = _detectPlacementAreas(dimensions);
    final constraints = _identifyConstraints(dimensions);

    // Filter areas by preferred type if specified
    var candidateAreas = areas;
    if (preferredType != null) {
      candidateAreas = areas.where((a) => a.type == preferredType).toList();
      if (candidateAreas.isEmpty) {
        candidateAreas = areas; // Fall back to all areas
      }
    }

    PlacementSuggestion? bestSuggestion;
    double bestScore = -1;

    for (final area in candidateAreas) {
      // Calculate size with optional max ratio constraint
      var optimalSize = calculateOptimalSize(area, logo);

      if (maxSizeRatio != null) {
        final maxWidth = area.bounds.width * maxSizeRatio;
        final maxHeight = area.bounds.height * maxSizeRatio;

        if (optimalSize.width > maxWidth || optimalSize.height > maxHeight) {
          // Scale down to fit within max ratio
          final scaleX = maxWidth / optimalSize.width;
          final scaleY = maxHeight / optimalSize.height;
          final scale = scaleX < scaleY ? scaleX : scaleY;
          optimalSize = Size(
            optimalSize.width * scale,
            optimalSize.height * scale,
          );
        }
      }

      // Find optimal position
      final position = _findOptimalPosition(area, optimalSize, constraints);

      // Check violations
      final placementRect = Rect.fromLTWH(
        position.dx,
        position.dy,
        optimalSize.width,
        optimalSize.height,
      );
      final violations = _checkConstraintViolations(placementRect, constraints);

      // Calculate score
      final score = _calculateConfidenceScore(
        area,
        optimalSize,
        logo,
        violations,
      );

      if (score > bestScore) {
        bestScore = score;
        bestSuggestion = PlacementSuggestion(
          area: area,
          position: position,
          recommendedSize: optimalSize,
          confidenceScore: score,
          reasoning: _generateReasoning(
            area,
            optimalSize,
            violations,
            dimensions.productType,
          ),
          constraints: violations,
          rank: 1,
        );
      }
    }

    return bestSuggestion ?? _createDefaultSuggestion(dimensions, logo);
  }

  /// Create a default suggestion when no optimal placement is found
  PlacementSuggestion _createDefaultSuggestion(
    ProductDimensions dimensions,
    LogoData logo,
  ) {
    final defaultArea = PlacementArea(
      areaId: 'default_center',
      name: 'Center',
      bounds: Rect.fromLTWH(
        dimensions.width * 0.2,
        dimensions.height * 0.2,
        dimensions.width * 0.6,
        dimensions.height * 0.4,
      ),
      constraints: [],
      type: PlacementType.frontCenter,
      priority: 0.5,
    );

    final size = calculateOptimalSize(defaultArea, logo);
    final position = Offset(
      defaultArea.bounds.left + (defaultArea.bounds.width - size.width) / 2,
      defaultArea.bounds.top + (defaultArea.bounds.height - size.height) / 2,
    );

    return PlacementSuggestion(
      area: defaultArea,
      position: position,
      recommendedSize: size,
      confidenceScore: 0.5,
      reasoning: 'Default center placement',
      constraints: [],
      rank: 1,
    );
  }

  /// Get ranked placement suggestions with automatic size adjustments
  /// Returns suggestions sorted by confidence score
  Future<List<PlacementSuggestion>> getRankedSuggestions(
    Product product,
    LogoData logo, {
    int maxSuggestions = 5,
    double minConfidence = 0.3,
  }) async {
    final result = await generatePlacements(product, logo);

    // Filter by minimum confidence and limit count
    return result.suggestions
        .where((s) => s.confidenceScore >= minConfidence)
        .take(maxSuggestions)
        .toList();
  }

  /// Adjust logo size for a specific placement area
  /// Returns the adjusted size that fits optimally in the area
  Size adjustLogoSizeForArea(
    PlacementArea area,
    LogoData logo, {
    double paddingRatio = 0.1,
    double minSizeRatio = 0.2,
    double maxSizeRatio = 0.9,
  }) {
    final logoAspectRatio = logo.aspectRatio;
    final areaWidth = area.bounds.width;
    final areaHeight = area.bounds.height;

    // Calculate available space with padding
    final availableWidth = areaWidth * (1 - 2 * paddingRatio);
    final availableHeight = areaHeight * (1 - 2 * paddingRatio);

    // Calculate size that fits within available space
    Size fittedSize;
    if (logoAspectRatio > availableWidth / availableHeight) {
      // Logo is wider - constrain by width
      fittedSize = Size(availableWidth, availableWidth / logoAspectRatio);
    } else {
      // Logo is taller - constrain by height
      fittedSize = Size(availableHeight * logoAspectRatio, availableHeight);
    }

    // Apply min/max constraints
    final minWidth = areaWidth * minSizeRatio;
    final minHeight = areaHeight * minSizeRatio;
    final maxWidth = areaWidth * maxSizeRatio;
    final maxHeight = areaHeight * maxSizeRatio;

    return Size(
      fittedSize.width.clamp(minWidth, maxWidth),
      fittedSize.height.clamp(minHeight, maxHeight),
    );
  }

  /// Get placement suggestions for a specific product type
  /// Useful for filtering suggestions by product category
  Future<List<PlacementSuggestion>> getSuggestionsForProductType(
    ProductType productType,
    LogoData logo, {
    String? size,
  }) async {
    // Create a mock product for the product type
    final dimensions = ProductDimensions(
      width: _getDefaultDimensions(productType).width,
      height: _getDefaultDimensions(productType).height,
      productType: productType,
      size: size,
    );

    final areas = _detectPlacementAreas(dimensions);
    final constraints = _identifyConstraints(dimensions);

    final suggestions = _generateSuggestions(
      dimensions,
      areas,
      constraints,
      logo,
    );

    return suggestions;
  }

  // ============================================================
  // PLACEMENT SUGGESTION ALGORITHM (Task 5.2)
  // Requirements: 2.2, 2.3, 2.4
  // ============================================================

  /// Calculate optimal placement based on logo size and product type
  /// This is the main entry point for the placement suggestion algorithm
  ///
  /// Requirements:
  /// - 2.2: Suggest optimal placement positions based on logo size and product type
  /// - 2.3: Rank suggestions by visual appeal and practicality
  /// - 2.4: Automatically adjust logo size to fit recommended areas
  Future<PlacementResult> calculateOptimalPlacements(
    Product product,
    LogoData logo, {
    PlacementPreferences? preferences,
  }) async {
    final analysisId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Calculating optimal placements',
        category: LogCategory.general,
        component: 'PlacementEngine',
        operation: 'calculate_optimal_placements',
        transactionId: analysisId,
        context: {
          'productId': product.id,
          'logoId': logo.logoId,
          'logoWidth': logo.width,
          'logoHeight': logo.height,
        },
      );

      // Analyze product
      final dimensions = _analyzeProductDimensions(product);
      final areas = _detectPlacementAreas(dimensions);
      final constraints = _identifyConstraints(dimensions);

      // Generate and rank suggestions using the algorithm
      final suggestions = _calculateRankedSuggestions(
        dimensions,
        areas,
        constraints,
        logo,
        preferences,
      );

      final result = PlacementResult(
        suggestions: suggestions,
        productDimensions: dimensions,
        availableAreas: areas,
        constraints: constraints,
        analyzedAt: DateTime.now(),
      );

      AppLogger.i(
        'Optimal placements calculated',
        category: LogCategory.general,
        component: 'PlacementEngine',
        operation: 'calculate_optimal_placements',
        transactionId: analysisId,
        context: {
          'suggestionsCount': suggestions.length,
          'topSuggestionConfidence':
              suggestions.isNotEmpty ? suggestions.first.confidenceScore : 0,
        },
      );

      return result;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'PlacementEngine',
        'calculate_optimal_placements',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Calculate ranked suggestions using the placement algorithm
  /// Implements Requirements 2.2, 2.3, 2.4
  List<PlacementSuggestion> _calculateRankedSuggestions(
    ProductDimensions dimensions,
    List<PlacementArea> areas,
    List<ProductConstraint> constraints,
    LogoData logo,
    PlacementPreferences? preferences,
  ) {
    final suggestions = <PlacementSuggestion>[];

    for (final area in areas) {
      // Calculate automatic size adjustment (Requirement 2.4)
      final adjustedSize = _calculateAutoAdjustedSize(
        area,
        logo,
        dimensions.productType,
        preferences,
      );

      // Find optimal position within the area
      final position = _calculateOptimalPosition(
        area,
        adjustedSize,
        constraints,
        preferences,
      );

      // Check constraint violations
      final placementRect = Rect.fromLTWH(
        position.dx,
        position.dy,
        adjustedSize.width,
        adjustedSize.height,
      );
      final violations = _checkConstraintViolations(placementRect, constraints);

      // Calculate comprehensive ranking score (Requirement 2.3)
      final rankingScore = _calculateRankingScore(
        area: area,
        logoSize: adjustedSize,
        logo: logo,
        violations: violations,
        productType: dimensions.productType,
        preferences: preferences,
      );

      // Generate detailed reasoning
      final reasoning = _generateDetailedReasoning(
        area: area,
        logoSize: adjustedSize,
        violations: violations,
        productType: dimensions.productType,
        rankingScore: rankingScore,
      );

      suggestions.add(
        PlacementSuggestion(
          area: area,
          position: position,
          recommendedSize: adjustedSize,
          confidenceScore: rankingScore.overallScore,
          reasoning: reasoning,
          constraints: violations,
          rank: 0, // Will be assigned after sorting
        ),
      );
    }

    // Sort by overall score (Requirement 2.3)
    suggestions.sort((a, b) => b.confidenceScore.compareTo(a.confidenceScore));

    // Assign ranks
    for (int i = 0; i < suggestions.length; i++) {
      suggestions[i] = suggestions[i].copyWith(rank: i + 1);
    }

    return suggestions;
  }

  /// Calculate automatically adjusted size for a logo in an area
  /// Implements Requirement 2.4
  Size _calculateAutoAdjustedSize(
    PlacementArea area,
    LogoData logo,
    ProductType productType,
    PlacementPreferences? preferences,
  ) {
    final logoAspectRatio = logo.aspectRatio;

    // Get size constraints based on product type
    final sizeConstraints = _getSizeConstraintsForProductType(productType);

    // Apply preferences if provided
    final minRatio = preferences?.minSizeRatio ?? sizeConstraints.minRatio;
    final maxRatio = preferences?.maxSizeRatio ?? sizeConstraints.maxRatio;
    final targetRatio =
        preferences?.targetSizeRatio ?? sizeConstraints.targetRatio;

    // Calculate the maximum size that fits while maintaining aspect ratio
    final maxFittingSize = area.calculateMaxLogoSize(logoAspectRatio);

    // Calculate target size based on area and target ratio
    final targetWidth = area.bounds.width * targetRatio;
    final targetHeight = area.bounds.height * targetRatio;

    Size targetSize;
    if (logoAspectRatio > 1) {
      // Wide logo - constrain by width
      targetSize = Size(targetWidth, targetWidth / logoAspectRatio);
    } else {
      // Tall or square logo - constrain by height
      targetSize = Size(targetHeight * logoAspectRatio, targetHeight);
    }

    // Ensure size is within min/max bounds
    final minWidth = area.bounds.width * minRatio;
    final minHeight = area.bounds.height * minRatio;
    final maxWidth = area.bounds.width * maxRatio;
    final maxHeight = area.bounds.height * maxRatio;

    // Clamp to bounds while maintaining aspect ratio
    double finalWidth = targetSize.width.clamp(minWidth, maxWidth);
    double finalHeight = finalWidth / logoAspectRatio;

    // If height exceeds bounds, recalculate based on height
    if (finalHeight > maxHeight) {
      finalHeight = maxHeight;
      finalWidth = finalHeight * logoAspectRatio;
    } else if (finalHeight < minHeight) {
      finalHeight = minHeight;
      finalWidth = finalHeight * logoAspectRatio;
    }

    // Ensure we don't exceed the maximum fitting size
    if (finalWidth > maxFittingSize.width) {
      finalWidth = maxFittingSize.width;
      finalHeight = finalWidth / logoAspectRatio;
    }
    if (finalHeight > maxFittingSize.height) {
      finalHeight = maxFittingSize.height;
      finalWidth = finalHeight * logoAspectRatio;
    }

    return Size(finalWidth, finalHeight);
  }

  /// Get size constraints based on product type
  _SizeConstraints _getSizeConstraintsForProductType(ProductType productType) {
    switch (productType) {
      case ProductType.tShirt:
      case ProductType.polo:
        return const _SizeConstraints(
          minRatio: 0.15,
          maxRatio: 0.75,
          targetRatio: 0.5,
        );
      case ProductType.hoodie:
      case ProductType.sweater:
        return const _SizeConstraints(
          minRatio: 0.15,
          maxRatio: 0.7,
          targetRatio: 0.45,
        );
      case ProductType.jacket:
        return const _SizeConstraints(
          minRatio: 0.1,
          maxRatio: 0.6,
          targetRatio: 0.4,
        );
      case ProductType.cap:
        return const _SizeConstraints(
          minRatio: 0.3,
          maxRatio: 0.8,
          targetRatio: 0.6,
        );
      case ProductType.mug:
        return const _SizeConstraints(
          minRatio: 0.25,
          maxRatio: 0.85,
          targetRatio: 0.6,
        );
      case ProductType.pillow:
        return const _SizeConstraints(
          minRatio: 0.2,
          maxRatio: 0.9,
          targetRatio: 0.65,
        );
      case ProductType.bag:
        return const _SizeConstraints(
          minRatio: 0.2,
          maxRatio: 0.75,
          targetRatio: 0.5,
        );
      case ProductType.phoneCase:
        return const _SizeConstraints(
          minRatio: 0.2,
          maxRatio: 0.7,
          targetRatio: 0.5,
        );
      default:
        return const _SizeConstraints(
          minRatio: 0.15,
          maxRatio: 0.75,
          targetRatio: 0.5,
        );
    }
  }

  /// Calculate optimal position within an area considering constraints
  Offset _calculateOptimalPosition(
    PlacementArea area,
    Size logoSize,
    List<ProductConstraint> constraints,
    PlacementPreferences? preferences,
  ) {
    // Start with centered position (default)
    var position = Offset(
      area.bounds.left + (area.bounds.width - logoSize.width) / 2,
      area.bounds.top + (area.bounds.height - logoSize.height) / 2,
    );

    // Apply position preference if specified
    if (preferences?.positionBias != null) {
      position = _applyPositionBias(
        position,
        area,
        logoSize,
        preferences!.positionBias!,
      );
    }

    // Optimize position to avoid constraints
    position = _optimizePositionForConstraints(
      position,
      area,
      logoSize,
      constraints,
    );

    return position;
  }

  /// Apply position bias based on user preference
  Offset _applyPositionBias(
    Offset basePosition,
    PlacementArea area,
    Size logoSize,
    PositionBias bias,
  ) {
    final maxOffsetX = (area.bounds.width - logoSize.width) / 2;
    final maxOffsetY = (area.bounds.height - logoSize.height) / 2;

    double offsetX = 0;
    double offsetY = 0;

    switch (bias) {
      case PositionBias.top:
        offsetY = -maxOffsetY * 0.5;
        break;
      case PositionBias.bottom:
        offsetY = maxOffsetY * 0.5;
        break;
      case PositionBias.left:
        offsetX = -maxOffsetX * 0.5;
        break;
      case PositionBias.right:
        offsetX = maxOffsetX * 0.5;
        break;
      case PositionBias.topLeft:
        offsetX = -maxOffsetX * 0.5;
        offsetY = -maxOffsetY * 0.5;
        break;
      case PositionBias.topRight:
        offsetX = maxOffsetX * 0.5;
        offsetY = -maxOffsetY * 0.5;
        break;
      case PositionBias.bottomLeft:
        offsetX = -maxOffsetX * 0.5;
        offsetY = maxOffsetY * 0.5;
        break;
      case PositionBias.bottomRight:
        offsetX = maxOffsetX * 0.5;
        offsetY = maxOffsetY * 0.5;
        break;
      case PositionBias.center:
        // No offset needed
        break;
    }

    return Offset(basePosition.dx + offsetX, basePosition.dy + offsetY);
  }

  /// Optimize position to minimize constraint violations
  Offset _optimizePositionForConstraints(
    Offset startPosition,
    PlacementArea area,
    Size logoSize,
    List<ProductConstraint> constraints,
  ) {
    var bestPosition = startPosition;
    var placementRect = Rect.fromLTWH(
      bestPosition.dx,
      bestPosition.dy,
      logoSize.width,
      logoSize.height,
    );
    var bestViolationScore = _calculateViolationScore(
      placementRect,
      constraints,
    );

    if (bestViolationScore == 0) {
      return bestPosition; // No violations, return original position
    }

    // Grid search for better position
    const searchSteps = 5;
    final stepX = (area.bounds.width - logoSize.width) / (searchSteps * 2);
    final stepY = (area.bounds.height - logoSize.height) / (searchSteps * 2);

    for (int i = -searchSteps; i <= searchSteps; i++) {
      for (int j = -searchSteps; j <= searchSteps; j++) {
        final testPosition = Offset(
          startPosition.dx + i * stepX,
          startPosition.dy + j * stepY,
        );

        // Check bounds
        if (testPosition.dx < area.bounds.left ||
            testPosition.dy < area.bounds.top ||
            testPosition.dx + logoSize.width > area.bounds.right ||
            testPosition.dy + logoSize.height > area.bounds.bottom) {
          continue;
        }

        placementRect = Rect.fromLTWH(
          testPosition.dx,
          testPosition.dy,
          logoSize.width,
          logoSize.height,
        );
        final violationScore = _calculateViolationScore(
          placementRect,
          constraints,
        );

        if (violationScore < bestViolationScore) {
          bestViolationScore = violationScore;
          bestPosition = testPosition;

          if (violationScore == 0) {
            return bestPosition; // Found position with no violations
          }
        }
      }
    }

    return bestPosition;
  }

  /// Calculate a violation score for a placement
  double _calculateViolationScore(
    Rect placementRect,
    List<ProductConstraint> constraints,
  ) {
    double score = 0;

    for (final constraint in constraints) {
      if (constraint.affectedArea != null &&
          placementRect.overlaps(constraint.affectedArea!)) {
        final intersection = placementRect.intersect(constraint.affectedArea!);
        final overlapArea = intersection.width * intersection.height;
        final placementArea = placementRect.width * placementRect.height;
        final overlapRatio = overlapArea / placementArea;

        // Weight by constraint type
        switch (constraint.type) {
          case ConstraintType.violation:
            score += overlapRatio * 10;
            break;
          case ConstraintType.seam:
          case ConstraintType.zipper:
            score += overlapRatio * 5;
            break;
          case ConstraintType.pocket:
          case ConstraintType.button:
            score += overlapRatio * 3;
            break;
          case ConstraintType.collar:
            score += overlapRatio * 4;
            break;
          case ConstraintType.warning:
            score += overlapRatio * 2;
            break;
          default:
            score += overlapRatio;
        }
      }
    }

    return score;
  }

  /// Calculate comprehensive ranking score for a placement
  /// Implements Requirement 2.3
  _RankingScore _calculateRankingScore({
    required PlacementArea area,
    required Size logoSize,
    required LogoData logo,
    required List<ProductConstraint> violations,
    required ProductType productType,
    PlacementPreferences? preferences,
  }) {
    // Visual appeal score (0-1)
    final visualAppealScore = _calculateVisualAppealScore(
      area,
      logoSize,
      productType,
    );

    // Practicality score (0-1)
    final practicalityScore = _calculatePracticalityScore(
      area,
      logoSize,
      violations,
      productType,
    );

    // Size fit score (0-1)
    final sizeFitScore = _calculateSizeFitScore(area, logoSize, logo);

    // Preference match score (0-1)
    final preferenceScore = _calculatePreferenceScore(area, preferences);

    // Calculate weighted overall score
    const visualWeight = 0.3;
    const practicalityWeight = 0.35;
    const sizeFitWeight = 0.2;
    const preferenceWeight = 0.15;

    final overallScore = (visualAppealScore * visualWeight +
            practicalityScore * practicalityWeight +
            sizeFitScore * sizeFitWeight +
            preferenceScore * preferenceWeight)
        .clamp(0.0, 1.0);

    return _RankingScore(
      overallScore: overallScore,
      visualAppealScore: visualAppealScore,
      practicalityScore: practicalityScore,
      sizeFitScore: sizeFitScore,
      preferenceScore: preferenceScore,
    );
  }

  /// Calculate visual appeal score based on placement aesthetics
  double _calculateVisualAppealScore(
    PlacementArea area,
    Size logoSize,
    ProductType productType,
  ) {
    double score = area.priority;

    // Bonus for centered placements
    if (area.type == PlacementType.frontCenter ||
        area.type == PlacementType.backCenter) {
      score += 0.1;
    }

    // Bonus for traditional placement areas based on product type
    if (_isTraditionalPlacement(area.type, productType)) {
      score += 0.15;
    }

    // Penalty for edge placements
    if (area.type == PlacementType.sleeve || area.type == PlacementType.hem) {
      score -= 0.1;
    }

    return score.clamp(0.0, 1.0);
  }

  /// Check if a placement type is traditional for a product type
  bool _isTraditionalPlacement(PlacementType placement, ProductType product) {
    switch (product) {
      case ProductType.tShirt:
      case ProductType.polo:
        return placement == PlacementType.frontCenter ||
            placement == PlacementType.frontLeft;
      case ProductType.hoodie:
      case ProductType.sweater:
        return placement == PlacementType.frontCenter ||
            placement == PlacementType.backCenter;
      case ProductType.jacket:
        return placement == PlacementType.frontLeft ||
            placement == PlacementType.backCenter;
      case ProductType.cap:
        return placement == PlacementType.frontCenter;
      default:
        return placement == PlacementType.frontCenter;
    }
  }

  /// Calculate practicality score based on constraints and usability
  double _calculatePracticalityScore(
    PlacementArea area,
    Size logoSize,
    List<ProductConstraint> violations,
    ProductType productType,
  ) {
    double score = 1.0;

    // Penalize for constraint violations
    for (final violation in violations) {
      switch (violation.type) {
        case ConstraintType.violation:
          score -= 0.4;
          break;
        case ConstraintType.warning:
          score -= 0.15;
          break;
        case ConstraintType.seam:
        case ConstraintType.zipper:
          score -= 0.2;
          break;
        case ConstraintType.pocket:
        case ConstraintType.button:
          score -= 0.15;
          break;
        default:
          score -= 0.05;
      }
    }

    // Bonus for areas that are easy to print/embroider
    if (area.type == PlacementType.frontCenter ||
        area.type == PlacementType.backCenter) {
      score += 0.1;
    }

    return score.clamp(0.0, 1.0);
  }

  /// Calculate size fit score based on logo-to-area ratio
  double _calculateSizeFitScore(
    PlacementArea area,
    Size logoSize,
    LogoData logo,
  ) {
    final areaSize = area.size;
    final sizeRatio =
        (logoSize.width * logoSize.height) / (areaSize.width * areaSize.height);

    // Optimal ratio is between 0.3 and 0.6
    if (sizeRatio >= 0.3 && sizeRatio <= 0.6) {
      return 1.0;
    } else if (sizeRatio >= 0.2 && sizeRatio <= 0.7) {
      return 0.8;
    } else if (sizeRatio >= 0.1 && sizeRatio <= 0.8) {
      return 0.6;
    } else {
      return 0.4;
    }
  }

  /// Calculate preference match score
  double _calculatePreferenceScore(
    PlacementArea area,
    PlacementPreferences? preferences,
  ) {
    if (preferences == null) {
      return 0.5; // Neutral score when no preferences
    }

    double score = 0.5;

    // Check preferred placement types
    if (preferences.preferredTypes != null &&
        preferences.preferredTypes!.contains(area.type)) {
      score += 0.4;
    }

    // Check excluded placement types
    if (preferences.excludedTypes != null &&
        preferences.excludedTypes!.contains(area.type)) {
      score -= 0.5;
    }

    return score.clamp(0.0, 1.0);
  }

  /// Generate detailed reasoning for a placement suggestion
  String _generateDetailedReasoning({
    required PlacementArea area,
    required Size logoSize,
    required List<ProductConstraint> violations,
    required ProductType productType,
    required _RankingScore rankingScore,
  }) {
    final reasons = <String>[];

    // Visual appeal reasoning
    if (rankingScore.visualAppealScore >= 0.8) {
      reasons.add('Excellent visual placement');
    } else if (rankingScore.visualAppealScore >= 0.6) {
      reasons.add('Good visual balance');
    }

    // Area-specific reasoning
    switch (area.type) {
      case PlacementType.frontCenter:
        reasons.add('Front center provides maximum visibility');
        break;
      case PlacementType.frontLeft:
      case PlacementType.frontRight:
        reasons.add('Chest placement is professional and classic');
        break;
      case PlacementType.backCenter:
        reasons.add('Back placement allows for larger logo display');
        break;
      case PlacementType.sleeve:
        reasons.add('Sleeve placement adds subtle branding');
        break;
      case PlacementType.fullFront:
      case PlacementType.fullBack:
        reasons.add('Full coverage creates bold visual impact');
        break;
      default:
        reasons.add('This area provides good logo visibility');
    }

    // Size fit reasoning
    if (rankingScore.sizeFitScore >= 0.8) {
      reasons.add('Logo size is well-balanced for this area');
    } else if (rankingScore.sizeFitScore < 0.6) {
      reasons.add('Consider adjusting logo size for better fit');
    }

    // Constraint warnings
    if (violations.isNotEmpty) {
      final violationNames = violations.map((v) => v.name).take(2).join(', ');
      if (violations.any((v) => v.type == ConstraintType.violation)) {
        reasons.add('Warning: Overlaps with $violationNames');
      } else {
        reasons.add('Minor overlap with $violationNames');
      }
    }

    // Practicality note
    if (rankingScore.practicalityScore >= 0.8) {
      reasons.add('Easy to print/embroider');
    }

    return reasons.join('. ');
  }
}

/// Size constraints for automatic size adjustment
class _SizeConstraints {
  final double minRatio;
  final double maxRatio;
  final double targetRatio;

  const _SizeConstraints({
    required this.minRatio,
    required this.maxRatio,
    required this.targetRatio,
  });
}

/// Ranking score breakdown for placement suggestions
class _RankingScore {
  final double overallScore;
  final double visualAppealScore;
  final double practicalityScore;
  final double sizeFitScore;
  final double preferenceScore;

  const _RankingScore({
    required this.overallScore,
    required this.visualAppealScore,
    required this.practicalityScore,
    required this.sizeFitScore,
    required this.preferenceScore,
  });
}
