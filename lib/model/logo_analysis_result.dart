import 'package:flutter/material.dart';

/// Result of logo analysis containing all assessment data
class LogoAnalysisResult {
  final QualityScore qualityScore;
  final LogoStyle style;
  final List<Color> dominantColors;
  final ImageProperties properties;
  final List<QualityIssue> issues;
  final List<Improvement> suggestions;
  final bool hasTransparency;
  final QualityAssessment qualityAssessment;

  const LogoAnalysisResult({
    required this.qualityScore,
    required this.style,
    required this.dominantColors,
    required this.properties,
    required this.issues,
    required this.suggestions,
    required this.hasTransparency,
    required this.qualityAssessment,
  });

  /// Convert to JSON for caching
  Map<String, dynamic> toJson() {
    return {
      'qualityScore': qualityScore.toJson(),
      'style': style.name,
      'dominantColors': dominantColors.map((c) => c.toARGB32()).toList(),
      'properties': properties.toJson(),
      'issues': issues.map((i) => i.toJson()).toList(),
      'suggestions': suggestions.map((s) => s.toJson()).toList(),
      'hasTransparency': hasTransparency,
      'qualityAssessment': qualityAssessment.toJson(),
    };
  }

  /// Create from JSON for caching
  factory LogoAnalysisResult.fromJson(Map<String, dynamic> json) {
    return LogoAnalysisResult(
      qualityScore: QualityScore.fromJson(json['qualityScore']),
      style: LogoStyle.values.firstWhere(
        (s) => s.name == json['style'],
        orElse: () => LogoStyle.unknown,
      ),
      dominantColors:
          (json['dominantColors'] as List).map((c) => Color(c as int)).toList(),
      properties: ImageProperties.fromJson(json['properties']),
      issues:
          (json['issues'] as List)
              .map((i) => QualityIssue.fromJson(i))
              .toList(),
      suggestions:
          (json['suggestions'] as List)
              .map((s) => Improvement.fromJson(s))
              .toList(),
      hasTransparency: json['hasTransparency'],
      qualityAssessment: QualityAssessment.fromJson(json['qualityAssessment']),
    );
  }
}

/// Logo style classification
enum LogoStyle {
  minimalist,
  vintage,
  corporate,
  artistic,
  geometric,
  handwritten,
  modern,
  classic,
  unknown,
}

/// Quality score breakdown
class QualityScore {
  final double overall; // 1-10
  final double resolution;
  final double contrast;
  final double clarity;
  final double colorBalance;
  final List<String> strengths;
  final List<String> weaknesses;

  const QualityScore({
    required this.overall,
    required this.resolution,
    required this.contrast,
    required this.clarity,
    required this.colorBalance,
    required this.strengths,
    required this.weaknesses,
  });

  Map<String, dynamic> toJson() {
    return {
      'overall': overall,
      'resolution': resolution,
      'contrast': contrast,
      'clarity': clarity,
      'colorBalance': colorBalance,
      'strengths': strengths,
      'weaknesses': weaknesses,
    };
  }

  factory QualityScore.fromJson(Map<String, dynamic> json) {
    return QualityScore(
      overall: json['overall'].toDouble(),
      resolution: json['resolution'].toDouble(),
      contrast: json['contrast'].toDouble(),
      clarity: json['clarity'].toDouble(),
      colorBalance: json['colorBalance'].toDouble(),
      strengths: List<String>.from(json['strengths']),
      weaknesses: List<String>.from(json['weaknesses']),
    );
  }
}

/// Detailed quality assessment metrics
class QualityAssessment {
  final double resolution;
  final double contrast;
  final double clarity;
  final double colorBalance;

  const QualityAssessment({
    required this.resolution,
    required this.contrast,
    required this.clarity,
    required this.colorBalance,
  });

  Map<String, dynamic> toJson() {
    return {
      'resolution': resolution,
      'contrast': contrast,
      'clarity': clarity,
      'colorBalance': colorBalance,
    };
  }

  factory QualityAssessment.fromJson(Map<String, dynamic> json) {
    return QualityAssessment(
      resolution: json['resolution'].toDouble(),
      contrast: json['contrast'].toDouble(),
      clarity: json['clarity'].toDouble(),
      colorBalance: json['colorBalance'].toDouble(),
    );
  }
}

/// Image properties and metadata
class ImageProperties {
  final int width;
  final int height;
  final int fileSize;
  final ImageFormat format;
  final String fileName;
  final double aspectRatio;
  final double megapixels;

  const ImageProperties({
    required this.width,
    required this.height,
    required this.fileSize,
    required this.format,
    required this.fileName,
    required this.aspectRatio,
    required this.megapixels,
  });

  Map<String, dynamic> toJson() {
    return {
      'width': width,
      'height': height,
      'fileSize': fileSize,
      'format': format.name,
      'fileName': fileName,
      'aspectRatio': aspectRatio,
      'megapixels': megapixels,
    };
  }

  factory ImageProperties.fromJson(Map<String, dynamic> json) {
    return ImageProperties(
      width: json['width'],
      height: json['height'],
      fileSize: json['fileSize'],
      format: ImageFormat.values.firstWhere(
        (f) => f.name == json['format'],
        orElse: () => ImageFormat.unknown,
      ),
      fileName: json['fileName'],
      aspectRatio: json['aspectRatio'].toDouble(),
      megapixels: json['megapixels'].toDouble(),
    );
  }
}

/// Supported image formats
enum ImageFormat { png, jpeg, gif, bmp, webp, unknown }

/// Quality issue identification
class QualityIssue {
  final QualityIssueType type;
  final IssueSeverity severity;
  final String description;
  final String impact;

  const QualityIssue({
    required this.type,
    required this.severity,
    required this.description,
    required this.impact,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'severity': severity.name,
      'description': description,
      'impact': impact,
    };
  }

  factory QualityIssue.fromJson(Map<String, dynamic> json) {
    return QualityIssue(
      type: QualityIssueType.values.firstWhere((t) => t.name == json['type']),
      severity: IssueSeverity.values.firstWhere(
        (s) => s.name == json['severity'],
      ),
      description: json['description'],
      impact: json['impact'],
    );
  }
}

/// Types of quality issues
enum QualityIssueType {
  lowResolution,
  lowContrast,
  blurry,
  suboptimalFormat,
  colorImbalance,
  noiseArtifacts,
}

/// Severity levels for issues
enum IssueSeverity { low, medium, high }

/// Improvement suggestions
class Improvement {
  final ImprovementType type;
  final String title;
  final String description;
  final String expectedImprovement;
  final ImprovementDifficulty difficulty;

  const Improvement({
    required this.type,
    required this.title,
    required this.description,
    required this.expectedImprovement,
    required this.difficulty,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'title': title,
      'description': description,
      'expectedImprovement': expectedImprovement,
      'difficulty': difficulty.name,
    };
  }

  factory Improvement.fromJson(Map<String, dynamic> json) {
    return Improvement(
      type: ImprovementType.values.firstWhere((t) => t.name == json['type']),
      title: json['title'],
      description: json['description'],
      expectedImprovement: json['expectedImprovement'],
      difficulty: ImprovementDifficulty.values.firstWhere(
        (d) => d.name == json['difficulty'],
      ),
    );
  }
}

/// Types of improvements
enum ImprovementType {
  upscale,
  enhanceContrast,
  sharpen,
  convertFormat,
  optimizeTransparency,
  removeBackground,
  reduceNoise,
}

/// Difficulty levels for improvements
enum ImprovementDifficulty { easy, medium, hard }
