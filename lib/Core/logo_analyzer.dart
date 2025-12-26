import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../utils/logger.dart';
import '../model/logo_analysis_result.dart';
import 'ai_service_base.dart';
import 'ai_error_handler.dart';

/// Analyzes uploaded logos for quality, characteristics, and style
class LogoAnalyzer extends AIServiceBase {
  LogoAnalyzer() : super(serviceName: 'LogoAnalyzer');

  /// Analyze an image file and return comprehensive analysis results
  Future<LogoAnalysisResult> analyzeImage(File imageFile) async {
    final analysisId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      AppLogger.i(
        'Starting logo analysis',
        category: LogCategory.general,
        component: 'LogoAnalyzer',
        operation: 'analyze_image',
        transactionId: analysisId,
        context: {'filePath': imageFile.path},
      );

      // Check cache first
      final cacheKey = generateCacheKey('analyze_image', {
        'fileSize': await imageFile.length(),
        'fileName': imageFile.path.split('/').last,
      });

      final cached = await getCachedResponse<LogoAnalysisResult>(cacheKey);
      if (cached != null) {
        AppLogger.i(
          'Using cached analysis result',
          category: LogCategory.general,
          component: 'LogoAnalyzer',
          operation: 'analyze_image',
          transactionId: analysisId,
        );
        return cached;
      }

      // Validate file
      await _validateImageFile(imageFile);

      // Load and decode image
      final imageBytes = await imageFile.readAsBytes();
      final decodedImage = img.decodeImage(imageBytes);

      if (decodedImage == null) {
        throw AIServiceError.invalidInput(
          'LogoAnalyzer',
          'analyze_image',
          'Unable to decode image file',
        );
      }

      // Perform parallel analysis
      final futures = await Future.wait([
        _assessImageQuality(decodedImage, imageBytes),
        _extractDominantColors(decodedImage),
        _detectTransparency(decodedImage),
        _analyzeImageProperties(decodedImage, imageFile),
      ]);

      final qualityAssessment = futures[0] as QualityAssessment;
      final dominantColors = futures[1] as List<Color>;
      final hasTransparency = futures[2] as bool;
      final imageProperties = futures[3] as ImageProperties;

      // Generate quality issues and suggestions
      final issues = _identifyQualityIssues(qualityAssessment, imageProperties);
      final suggestions = _generateImprovementSuggestions(
        issues,
        hasTransparency,
      );

      // Calculate overall quality score
      final qualityScore = _calculateQualityScore(qualityAssessment);

      final result = LogoAnalysisResult(
        qualityScore: qualityScore,
        style: LogoStyle.unknown, // Will be implemented in style detection
        dominantColors: dominantColors,
        properties: imageProperties,
        issues: issues,
        suggestions: suggestions,
        hasTransparency: hasTransparency,
        qualityAssessment: qualityAssessment,
      );

      // Cache the result
      await cacheResponse(cacheKey, result);

      AppLogger.i(
        'Logo analysis completed',
        category: LogCategory.general,
        component: 'LogoAnalyzer',
        operation: 'analyze_image',
        transactionId: analysisId,
        context: {
          'qualityScore': qualityScore.overall,
          'dominantColors': dominantColors.length,
          'issues': issues.length,
          'suggestions': suggestions.length,
        },
      );

      return result;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'LogoAnalyzer',
        'analyze_image',
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Assess the overall quality of an image
  Future<QualityAssessment> _assessImageQuality(
    img.Image image,
    Uint8List imageBytes,
  ) async {
    // Resolution assessment
    final resolution = _assessResolution(image);

    // Contrast assessment
    final contrast = _assessContrast(image);

    // Clarity assessment (sharpness)
    final clarity = _assessClarity(image);

    // Color balance assessment
    final colorBalance = _assessColorBalance(image);

    return QualityAssessment(
      resolution: resolution,
      contrast: contrast,
      clarity: clarity,
      colorBalance: colorBalance,
    );
  }

  /// Assess image resolution quality
  double _assessResolution(img.Image image) {
    final width = image.width;
    final height = image.height;
    final totalPixels = width * height;

    // Quality thresholds
    if (totalPixels >= 1000000) {
      return 10.0; // 1MP+ excellent
    }
    if (totalPixels >= 500000) {
      return 8.5; // 500K+ very good
    }
    if (totalPixels >= 250000) {
      return 7.0; // 250K+ good
    }
    if (totalPixels >= 100000) {
      return 5.5; // 100K+ fair
    }
    if (totalPixels >= 50000) {
      return 4.0; // 50K+ poor
    }
    return 2.0; // Below 50K very poor
  }

  /// Assess image contrast
  double _assessContrast(img.Image image) {
    final histogram = List.filled(256, 0);

    // Build luminance histogram
    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();

        // Calculate luminance
        final luminance = (0.299 * r + 0.587 * g + 0.114 * b).round();
        histogram[luminance.clamp(0, 255)]++;
      }
    }

    // Calculate contrast using standard deviation
    final totalPixels = image.width * image.height;
    double mean = 0;
    for (int i = 0; i < 256; i++) {
      mean += i * histogram[i] / totalPixels;
    }

    double variance = 0;
    for (int i = 0; i < 256; i++) {
      final diff = i - mean;
      variance += diff * diff * histogram[i] / totalPixels;
    }

    final standardDeviation = variance > 0 ? math.sqrt(variance) : 0;

    // Normalize to 1-10 scale (higher std dev = better contrast)
    return (standardDeviation / 64.0 * 9.0 + 1.0).clamp(1.0, 10.0);
  }

  /// Assess image clarity/sharpness
  double _assessClarity(img.Image image) {
    // Use Laplacian variance for sharpness detection
    double variance = 0;
    int count = 0;

    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        // Get surrounding pixels
        final center = image.getPixel(x, y);
        final top = image.getPixel(x, y - 1);
        final bottom = image.getPixel(x, y + 1);
        final left = image.getPixel(x - 1, y);
        final right = image.getPixel(x + 1, y);

        // Convert to grayscale
        final centerGray = _pixelToGrayscale(center);
        final topGray = _pixelToGrayscale(top);
        final bottomGray = _pixelToGrayscale(bottom);
        final leftGray = _pixelToGrayscale(left);
        final rightGray = _pixelToGrayscale(right);

        // Laplacian operator
        final laplacian =
            (4 * centerGray - topGray - bottomGray - leftGray - rightGray)
                .abs();
        variance += laplacian * laplacian;
        count++;
      }
    }

    if (count == 0) {
      return 5.0;
    }

    final meanVariance = variance / count;

    // Normalize to 1-10 scale
    return (meanVariance / 10000.0 * 9.0 + 1.0).clamp(1.0, 10.0);
  }

  /// Assess color balance
  double _assessColorBalance(img.Image image) {
    double rSum = 0, gSum = 0, bSum = 0;
    int totalPixels = 0;

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        rSum += pixel.r.toInt();
        gSum += pixel.g.toInt();
        bSum += pixel.b.toInt();
        totalPixels++;
      }
    }

    if (totalPixels == 0) {
      return 5.0;
    }

    final rAvg = rSum / totalPixels;
    final gAvg = gSum / totalPixels;
    final bAvg = bSum / totalPixels;

    // Calculate deviation from neutral gray
    final overall = (rAvg + gAvg + bAvg) / 3;
    final rDev = (rAvg - overall).abs();
    final gDev = (gAvg - overall).abs();
    final bDev = (bAvg - overall).abs();

    final maxDeviation = [rDev, gDev, bDev].reduce((a, b) => a > b ? a : b);

    // Lower deviation = better balance
    return (10.0 - (maxDeviation / 25.5)).clamp(1.0, 10.0);
  }

  /// Convert pixel to grayscale value
  int _pixelToGrayscale(img.Pixel pixel) {
    final r = pixel.r.toInt();
    final g = pixel.g.toInt();
    final b = pixel.b.toInt();
    return (0.299 * r + 0.587 * g + 0.114 * b).round();
  }

  /// Extract dominant colors from the image
  Future<List<Color>> _extractDominantColors(img.Image image) async {
    final colorCounts = <int, int>{};
    final sampleRate = _calculateSampleRate(image);

    // Sample pixels to find dominant colors
    for (int y = 0; y < image.height; y += sampleRate) {
      for (int x = 0; x < image.width; x += sampleRate) {
        final pixel = image.getPixel(x, y);
        final alpha = pixel.a.toInt();

        // Skip transparent pixels
        if (alpha < 128) {
          continue;
        }

        // Quantize color to reduce noise
        final quantized = _quantizePixel(pixel);
        colorCounts[quantized] = (colorCounts[quantized] ?? 0) + 1;
      }
    }

    // Sort by frequency and take top colors
    final sortedColors =
        colorCounts.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    final dominantColors = <Color>[];
    for (int i = 0; i < sortedColors.length && i < 5; i++) {
      final colorValue = sortedColors[i].key;
      // Extract RGB from quantized value
      final r = (colorValue >> 16) & 0xFF;
      final g = (colorValue >> 8) & 0xFF;
      final b = colorValue & 0xFF;
      dominantColors.add(Color.fromARGB(255, r, g, b));
    }

    return dominantColors;
  }

  /// Calculate appropriate sample rate based on image size
  int _calculateSampleRate(img.Image image) {
    final totalPixels = image.width * image.height;
    if (totalPixels > 1000000) {
      return 8; // Large images
    }
    if (totalPixels > 500000) {
      return 4; // Medium images
    }
    if (totalPixels > 100000) {
      return 2; // Small images
    }
    return 1; // Very small images
  }

  /// Quantize pixel color to reduce noise in color extraction
  int _quantizePixel(img.Pixel pixel) {
    final r = ((pixel.r.toInt() ~/ 32) * 32).clamp(0, 255);
    final g = ((pixel.g.toInt() ~/ 32) * 32).clamp(0, 255);
    final b = ((pixel.b.toInt() ~/ 32) * 32).clamp(0, 255);
    return (r << 16) | (g << 8) | b;
  }

  /// Detect if image has transparency
  Future<bool> _detectTransparency(img.Image image) async {
    // Check if image has alpha channel
    if (!image.hasAlpha) {
      return false;
    }

    // Sample pixels to check for transparency
    final sampleRate = _calculateSampleRate(image);

    for (int y = 0; y < image.height; y += sampleRate) {
      for (int x = 0; x < image.width; x += sampleRate) {
        final pixel = image.getPixel(x, y);
        final alpha = pixel.a.toInt();

        if (alpha < 255) {
          return true; // Found transparent pixel
        }
      }
    }

    return false;
  }

  /// Analyze basic image properties
  Future<ImageProperties> _analyzeImageProperties(
    img.Image image,
    File imageFile,
  ) async {
    final fileStats = await imageFile.stat();
    final fileName = imageFile.path.split('/').last;
    final fileExtension = fileName.split('.').last.toLowerCase();

    return ImageProperties(
      width: image.width,
      height: image.height,
      fileSize: fileStats.size,
      format: _getImageFormat(fileExtension),
      fileName: fileName,
      aspectRatio: image.width / image.height,
      megapixels: (image.width * image.height) / 1000000.0,
    );
  }

  /// Get standardized image format
  ImageFormat _getImageFormat(String extension) {
    switch (extension) {
      case 'png':
        return ImageFormat.png;
      case 'jpg':
      case 'jpeg':
        return ImageFormat.jpeg;
      case 'gif':
        return ImageFormat.gif;
      case 'bmp':
        return ImageFormat.bmp;
      case 'webp':
        return ImageFormat.webp;
      default:
        return ImageFormat.unknown;
    }
  }

  /// Validate image file before processing
  Future<void> _validateImageFile(File imageFile) async {
    if (!await imageFile.exists()) {
      throw AIServiceError.invalidInput(
        'LogoAnalyzer',
        'validate_file',
        'Image file does not exist',
      );
    }

    final fileSize = await imageFile.length();
    if (fileSize == 0) {
      throw AIServiceError.invalidInput(
        'LogoAnalyzer',
        'validate_file',
        'Image file is empty',
      );
    }

    // Check file size limit (10MB)
    if (fileSize > 10 * 1024 * 1024) {
      throw AIServiceError.invalidInput(
        'LogoAnalyzer',
        'validate_file',
        'Image file is too large (max 10MB)',
      );
    }

    // Check file extension
    final fileName = imageFile.path.split('/').last;
    final extension = fileName.split('.').last.toLowerCase();
    const supportedFormats = ['png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp'];

    if (!supportedFormats.contains(extension)) {
      throw AIServiceError.invalidInput(
        'LogoAnalyzer',
        'validate_file',
        'Unsupported image format: $extension',
      );
    }
  }

  /// Identify quality issues based on assessment
  List<QualityIssue> _identifyQualityIssues(
    QualityAssessment assessment,
    ImageProperties properties,
  ) {
    final issues = <QualityIssue>[];

    // Resolution issues
    if (assessment.resolution < 6.0) {
      issues.add(
        QualityIssue(
          type: QualityIssueType.lowResolution,
          severity:
              assessment.resolution < 4.0
                  ? IssueSeverity.high
                  : IssueSeverity.medium,
          description:
              'Image resolution is ${properties.width}x${properties.height} (${properties.megapixels.toStringAsFixed(1)}MP)',
          impact: 'May appear pixelated or blurry when printed on products',
        ),
      );
    }

    // Contrast issues
    if (assessment.contrast < 5.0) {
      issues.add(
        QualityIssue(
          type: QualityIssueType.lowContrast,
          severity:
              assessment.contrast < 3.0
                  ? IssueSeverity.high
                  : IssueSeverity.medium,
          description: 'Image has low contrast',
          impact: 'Logo may not stand out clearly on products',
        ),
      );
    }

    // Clarity issues
    if (assessment.clarity < 5.0) {
      issues.add(
        QualityIssue(
          type: QualityIssueType.blurry,
          severity:
              assessment.clarity < 3.0
                  ? IssueSeverity.high
                  : IssueSeverity.medium,
          description: 'Image appears blurry or lacks sharpness',
          impact: 'Fine details may not be visible when printed',
        ),
      );
    }

    // Color balance issues
    if (assessment.colorBalance < 5.0) {
      issues.add(
        QualityIssue(
          type: QualityIssueType.colorImbalance,
          severity:
              assessment.colorBalance < 3.0
                  ? IssueSeverity.high
                  : IssueSeverity.medium,
          description: 'Image has color imbalance',
          impact: 'Colors may appear unnatural when printed',
        ),
      );
    }

    // Format issues
    if (properties.format != ImageFormat.png &&
        properties.format != ImageFormat.jpeg) {
      issues.add(
        QualityIssue(
          type: QualityIssueType.suboptimalFormat,
          severity: IssueSeverity.low,
          description: 'Image format is ${properties.format.name}',
          impact: 'PNG or JPEG formats are recommended for best quality',
        ),
      );
    }

    return issues;
  }

  /// Generate improvement suggestions based on issues
  List<Improvement> _generateImprovementSuggestions(
    List<QualityIssue> issues,
    bool hasTransparency,
  ) {
    final suggestions = <Improvement>[];

    for (final issue in issues) {
      switch (issue.type) {
        case QualityIssueType.lowResolution:
          suggestions.add(
            const Improvement(
              type: ImprovementType.upscale,
              title: 'Increase Resolution',
              description: 'Use AI upscaling to improve image resolution',
              expectedImprovement: 'Better clarity and detail when printed',
              difficulty: ImprovementDifficulty.easy,
            ),
          );
          break;

        case QualityIssueType.lowContrast:
          suggestions.add(
            const Improvement(
              type: ImprovementType.enhanceContrast,
              title: 'Enhance Contrast',
              description: 'Adjust contrast to make the logo more prominent',
              expectedImprovement: 'Logo will stand out better on products',
              difficulty: ImprovementDifficulty.easy,
            ),
          );
          break;

        case QualityIssueType.blurry:
          suggestions.add(
            const Improvement(
              type: ImprovementType.sharpen,
              title: 'Sharpen Image',
              description: 'Apply sharpening filter to improve clarity',
              expectedImprovement: 'Clearer details and edges',
              difficulty: ImprovementDifficulty.easy,
            ),
          );
          break;

        case QualityIssueType.suboptimalFormat:
          if (hasTransparency) {
            suggestions.add(
              const Improvement(
                type: ImprovementType.convertFormat,
                title: 'Convert to PNG',
                description: 'Convert to PNG format to preserve transparency',
                expectedImprovement: 'Better transparency support',
                difficulty: ImprovementDifficulty.easy,
              ),
            );
          } else {
            suggestions.add(
              const Improvement(
                type: ImprovementType.convertFormat,
                title: 'Convert to JPEG',
                description: 'Convert to JPEG format for better compression',
                expectedImprovement: 'Smaller file size with good quality',
                difficulty: ImprovementDifficulty.easy,
              ),
            );
          }
          break;

        case QualityIssueType.colorImbalance:
          suggestions.add(
            const Improvement(
              type: ImprovementType.enhanceContrast,
              title: 'Adjust Color Balance',
              description: 'Correct color balance for more natural appearance',
              expectedImprovement: 'More accurate and vibrant colors',
              difficulty: ImprovementDifficulty.medium,
            ),
          );
          break;

        case QualityIssueType.noiseArtifacts:
          suggestions.add(
            const Improvement(
              type: ImprovementType.reduceNoise,
              title: 'Reduce Noise',
              description: 'Remove noise artifacts from the image',
              expectedImprovement: 'Cleaner, smoother appearance',
              difficulty: ImprovementDifficulty.medium,
            ),
          );
          break;
      }
    }

    // Add transparency-specific suggestions
    if (hasTransparency) {
      suggestions.add(
        const Improvement(
          type: ImprovementType.optimizeTransparency,
          title: 'Optimize Transparency',
          description:
              'Ensure transparent areas work well on different backgrounds',
          expectedImprovement: 'Better appearance on various product colors',
          difficulty: ImprovementDifficulty.medium,
        ),
      );
    }

    return suggestions;
  }

  /// Calculate overall quality score
  QualityScore _calculateQualityScore(QualityAssessment assessment) {
    final overall =
        (assessment.resolution +
            assessment.contrast +
            assessment.clarity +
            assessment.colorBalance) /
        4.0;

    final strengths = <String>[];
    final weaknesses = <String>[];

    if (assessment.resolution >= 8.0) {
      strengths.add('High resolution');
    } else if (assessment.resolution < 5.0) {
      weaknesses.add('Low resolution');
    }

    if (assessment.contrast >= 7.0) {
      strengths.add('Good contrast');
    } else if (assessment.contrast < 5.0) {
      weaknesses.add('Poor contrast');
    }

    if (assessment.clarity >= 7.0) {
      strengths.add('Sharp and clear');
    } else if (assessment.clarity < 5.0) {
      weaknesses.add('Blurry or soft');
    }

    if (assessment.colorBalance >= 7.0) {
      strengths.add('Well balanced colors');
    } else if (assessment.colorBalance < 5.0) {
      weaknesses.add('Color imbalance');
    }

    return QualityScore(
      overall: overall,
      resolution: assessment.resolution,
      contrast: assessment.contrast,
      clarity: assessment.clarity,
      colorBalance: assessment.colorBalance,
      strengths: strengths,
      weaknesses: weaknesses,
    );
  }
}
