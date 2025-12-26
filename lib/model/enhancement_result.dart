import 'dart:typed_data';

/// Result of a design enhancement operation
class EnhancementResult {
  final Uint8List enhancedImageData;
  final EnhancementType type;
  final Map<String, dynamic> parameters;
  final QualityImprovement improvement;
  final Uint8List? originalImageData;
  final DateTime timestamp;
  final String? cacheKey;

  const EnhancementResult({
    required this.enhancedImageData,
    required this.type,
    required this.parameters,
    required this.improvement,
    this.originalImageData,
    required this.timestamp,
    this.cacheKey,
  });

  /// Create a successful enhancement result
  factory EnhancementResult.success({
    required Uint8List enhancedImageData,
    required EnhancementType type,
    required Map<String, dynamic> parameters,
    required QualityImprovement improvement,
    Uint8List? originalImageData,
    String? cacheKey,
  }) {
    return EnhancementResult(
      enhancedImageData: enhancedImageData,
      type: type,
      parameters: parameters,
      improvement: improvement,
      originalImageData: originalImageData,
      timestamp: DateTime.now(),
      cacheKey: cacheKey,
    );
  }

  /// Convert to JSON for caching (without image data)
  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'parameters': parameters,
      'improvement': improvement.toJson(),
      'timestamp': timestamp.toIso8601String(),
      'cacheKey': cacheKey,
    };
  }
}

/// Types of enhancements available
enum EnhancementType {
  upscale,
  contrastEnhancement,
  backgroundRemoval,
  noiseReduction,
  sharpening,
  colorCorrection,
}

/// Describes the quality improvement from an enhancement
class QualityImprovement {
  final double beforeScore;
  final double afterScore;
  final double improvementPercentage;
  final List<String> improvements;
  final Map<String, double> metricChanges;

  const QualityImprovement({
    required this.beforeScore,
    required this.afterScore,
    required this.improvementPercentage,
    required this.improvements,
    required this.metricChanges,
  });

  Map<String, dynamic> toJson() {
    return {
      'beforeScore': beforeScore,
      'afterScore': afterScore,
      'improvementPercentage': improvementPercentage,
      'improvements': improvements,
      'metricChanges': metricChanges,
    };
  }

  factory QualityImprovement.fromJson(Map<String, dynamic> json) {
    return QualityImprovement(
      beforeScore: json['beforeScore'].toDouble(),
      afterScore: json['afterScore'].toDouble(),
      improvementPercentage: json['improvementPercentage'].toDouble(),
      improvements: List<String>.from(json['improvements']),
      metricChanges: Map<String, double>.from(
        (json['metricChanges'] as Map).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      ),
    );
  }
}

/// Options for enhancement operations
class EnhancementOptions {
  final EnhancementType type;
  final int? targetResolution;
  final double? contrastIntensity;
  final double? sharpeningIntensity;
  final bool preserveTransparency;
  final bool generateComparison;

  const EnhancementOptions({
    required this.type,
    this.targetResolution,
    this.contrastIntensity,
    this.sharpeningIntensity,
    this.preserveTransparency = true,
    this.generateComparison = true,
  });

  /// Create upscale options
  factory EnhancementOptions.upscale({
    int targetResolution = 2048,
    bool preserveTransparency = true,
  }) {
    return EnhancementOptions(
      type: EnhancementType.upscale,
      targetResolution: targetResolution,
      preserveTransparency: preserveTransparency,
    );
  }

  /// Create contrast enhancement options
  factory EnhancementOptions.contrast({
    double intensity = 1.2,
    bool preserveTransparency = true,
  }) {
    return EnhancementOptions(
      type: EnhancementType.contrastEnhancement,
      contrastIntensity: intensity,
      preserveTransparency: preserveTransparency,
    );
  }

  /// Create background removal options
  factory EnhancementOptions.removeBackground() {
    return const EnhancementOptions(
      type: EnhancementType.backgroundRemoval,
      preserveTransparency: true,
    );
  }

  /// Create sharpening options
  factory EnhancementOptions.sharpen({
    double intensity = 1.5,
    bool preserveTransparency = true,
  }) {
    return EnhancementOptions(
      type: EnhancementType.sharpening,
      sharpeningIntensity: intensity,
      preserveTransparency: preserveTransparency,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'targetResolution': targetResolution,
      'contrastIntensity': contrastIntensity,
      'sharpeningIntensity': sharpeningIntensity,
      'preserveTransparency': preserveTransparency,
      'generateComparison': generateComparison,
    };
  }
}

/// Suggested enhancement based on logo analysis
class EnhancementSuggestion {
  final EnhancementType type;
  final String title;
  final String description;
  final String expectedBenefit;
  final double confidenceScore;
  final EnhancementOptions recommendedOptions;

  const EnhancementSuggestion({
    required this.type,
    required this.title,
    required this.description,
    required this.expectedBenefit,
    required this.confidenceScore,
    required this.recommendedOptions,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'title': title,
      'description': description,
      'expectedBenefit': expectedBenefit,
      'confidenceScore': confidenceScore,
      'recommendedOptions': recommendedOptions.toJson(),
    };
  }
}

/// Before/after comparison data
class EnhancementComparison {
  final Uint8List originalImage;
  final Uint8List enhancedImage;
  final EnhancementType enhancementType;
  final QualityImprovement improvement;
  final DateTime timestamp;

  const EnhancementComparison({
    required this.originalImage,
    required this.enhancedImage,
    required this.enhancementType,
    required this.improvement,
    required this.timestamp,
  });
}

/// Progress tracking for enhancement operations
class EnhancementProgress {
  final EnhancementType type;
  final double progress; // 0.0 to 1.0
  final String currentStep;
  final bool isComplete;
  final String? error;

  const EnhancementProgress({
    required this.type,
    required this.progress,
    required this.currentStep,
    this.isComplete = false,
    this.error,
  });

  factory EnhancementProgress.started(EnhancementType type) {
    return EnhancementProgress(
      type: type,
      progress: 0.0,
      currentStep: 'Starting enhancement...',
    );
  }

  factory EnhancementProgress.processing(
    EnhancementType type,
    double progress,
    String step,
  ) {
    return EnhancementProgress(
      type: type,
      progress: progress,
      currentStep: step,
    );
  }

  factory EnhancementProgress.complete(EnhancementType type) {
    return EnhancementProgress(
      type: type,
      progress: 1.0,
      currentStep: 'Enhancement complete',
      isComplete: true,
    );
  }

  factory EnhancementProgress.error(EnhancementType type, String error) {
    return EnhancementProgress(
      type: type,
      progress: 0.0,
      currentStep: 'Enhancement failed',
      error: error,
    );
  }
}
