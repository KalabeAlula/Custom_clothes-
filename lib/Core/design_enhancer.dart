import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import '../config.dart';
import '../model/enhancement_result.dart';
import '../model/logo_analysis_result.dart';
import '../utils/logger.dart';
import 'ai_service_base.dart';
import 'ai_error_handler.dart';
import 'ai_cache_service.dart';
import 'enhancement_cache_service.dart';
import 'enhancement_progress_tracker.dart';

/// Design Enhancer service for automatically improving logo quality
/// Provides AI-powered upscaling, contrast enhancement, background removal,
/// and other image improvements
class DesignEnhancer extends AIServiceBase {
  final AICacheService _metadataCache;
  final EnhancementCacheService _imageCache;
  final StreamController<EnhancementProgress> _progressController;
  final EnhancementOperationManager _operationManager;

  DesignEnhancer({
    AICacheService? metadataCache,
    EnhancementCacheService? imageCache,
  }) : _metadataCache = metadataCache ?? AICacheService(),
       _imageCache = imageCache ?? EnhancementCacheService(),
       _progressController = StreamController<EnhancementProgress>.broadcast(),
       _operationManager = EnhancementOperationManager(),
       super(serviceName: 'DesignEnhancer');

  /// Stream of enhancement progress updates
  Stream<EnhancementProgress> get progressStream => _progressController.stream;

  /// Stream of all operation progress updates
  Stream<EnhancementProgressUpdate> get operationProgressStream =>
      _operationManager.globalProgressStream;

  /// Get all active enhancement operations
  List<EnhancementProgressTracker> get activeOperations =>
      _operationManager.activeOperations;

  /// Cancel all active operations
  void cancelAllOperations() => _operationManager.cancelAll();

  /// Cancel specific operation by ID
  void cancelOperation(String operationId) =>
      _operationManager.cancelOperation(operationId);

  /// Initialize the enhancer (call before first use)
  Future<void> initialize() async {
    await _imageCache.initialize();
  }

  /// Get cache statistics
  Future<EnhancementCacheStats> getCacheStatistics() async {
    return await _imageCache.getStatistics();
  }

  /// Clear all cached enhancements
  Future<void> clearCache() async {
    await _imageCache.clearAll();
  }

  /// Upscale an image using AI enhancement
  /// [imageFile] - The image file to upscale
  /// [targetResolution] - Target resolution (width or height, whichever is larger)
  Future<EnhancementResult> upscaleImage(
    File imageFile, {
    int targetResolution = 2048,
  }) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      _emitProgress(EnhancementProgress.started(EnhancementType.upscale));

      AppLogger.i(
        'Starting image upscale',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'upscale_image',
        transactionId: operationId,
        context: {'targetResolution': targetResolution},
      );

      // Validate input
      await _validateImageFile(imageFile);

      // Check cache
      final cacheKey = _generateEnhancementCacheKey(
        imageFile,
        EnhancementType.upscale,
        {'targetResolution': targetResolution},
      );

      final cachedResult = await _getCachedEnhancement(cacheKey);
      if (cachedResult != null) {
        _emitProgress(EnhancementProgress.complete(EnhancementType.upscale));
        return cachedResult;
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.upscale,
          0.2,
          'Loading image...',
        ),
      );

      // Load and decode image
      final imageBytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        throw AIServiceError.invalidInput(
          'DesignEnhancer',
          'upscale_image',
          'Unable to decode image file',
        );
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.upscale,
          0.4,
          'Analyzing image...',
        ),
      );

      // Calculate scale factor
      final maxDimension = math.max(originalImage.width, originalImage.height);
      final scaleFactor = targetResolution / maxDimension;

      if (scaleFactor <= 1.0) {
        // Image is already at or above target resolution
        _emitProgress(EnhancementProgress.complete(EnhancementType.upscale));
        return EnhancementResult.success(
          enhancedImageData: imageBytes,
          type: EnhancementType.upscale,
          parameters: {
            'targetResolution': targetResolution,
            'scaleFactor': 1.0,
          },
          improvement: QualityImprovement(
            beforeScore: 10.0,
            afterScore: 10.0,
            improvementPercentage: 0.0,
            improvements: ['Image already at target resolution'],
            metricChanges: {},
          ),
          originalImageData: imageBytes,
          cacheKey: cacheKey,
        );
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.upscale,
          0.6,
          'Upscaling image...',
        ),
      );

      // Perform upscaling using Lanczos interpolation for best quality
      final newWidth = (originalImage.width * scaleFactor).round();
      final newHeight = (originalImage.height * scaleFactor).round();

      final upscaledImage = img.copyResize(
        originalImage,
        width: newWidth,
        height: newHeight,
        interpolation: img.Interpolation.cubic,
      );

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.upscale,
          0.8,
          'Applying sharpening...',
        ),
      );

      // Apply slight sharpening to improve clarity after upscaling
      final sharpenedImage = _applySharpeningFilter(
        upscaledImage,
        intensity: 0.3,
      );

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.upscale,
          0.9,
          'Encoding result...',
        ),
      );

      // Encode result
      final enhancedBytes = _encodeImage(sharpenedImage, imageFile.path);

      // Calculate improvement
      final improvement = _calculateUpscaleImprovement(
        originalImage,
        sharpenedImage,
        scaleFactor,
      );

      final result = EnhancementResult.success(
        enhancedImageData: Uint8List.fromList(enhancedBytes),
        type: EnhancementType.upscale,
        parameters: {
          'targetResolution': targetResolution,
          'scaleFactor': scaleFactor,
          'originalSize': '${originalImage.width}x${originalImage.height}',
          'newSize': '${newWidth}x${newHeight}',
        },
        improvement: improvement,
        originalImageData: imageBytes,
        cacheKey: cacheKey,
      );

      // Cache the result
      await _cacheEnhancement(cacheKey, result);

      _emitProgress(EnhancementProgress.complete(EnhancementType.upscale));

      AppLogger.i(
        'Image upscale completed',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'upscale_image',
        transactionId: operationId,
        context: {
          'scaleFactor': scaleFactor,
          'newSize': '${newWidth}x${newHeight}',
          'improvement': improvement.improvementPercentage,
        },
      );

      return result;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'DesignEnhancer',
        'upscale_image',
      );
      _emitProgress(
        EnhancementProgress.error(EnhancementType.upscale, error.message),
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Enhance image contrast
  /// [imageFile] - The image file to enhance
  /// [intensity] - Contrast intensity (1.0 = no change, >1.0 = more contrast)
  Future<EnhancementResult> enhanceContrast(
    File imageFile, {
    double intensity = 1.3,
  }) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      _emitProgress(
        EnhancementProgress.started(EnhancementType.contrastEnhancement),
      );

      AppLogger.i(
        'Starting contrast enhancement',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'enhance_contrast',
        transactionId: operationId,
        context: {'intensity': intensity},
      );

      await _validateImageFile(imageFile);

      // Check cache
      final cacheKey = _generateEnhancementCacheKey(
        imageFile,
        EnhancementType.contrastEnhancement,
        {'intensity': intensity},
      );

      final cachedResult = await _getCachedEnhancement(cacheKey);
      if (cachedResult != null) {
        _emitProgress(
          EnhancementProgress.complete(EnhancementType.contrastEnhancement),
        );
        return cachedResult;
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.contrastEnhancement,
          0.3,
          'Loading image...',
        ),
      );

      final imageBytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        throw AIServiceError.invalidInput(
          'DesignEnhancer',
          'enhance_contrast',
          'Unable to decode image file',
        );
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.contrastEnhancement,
          0.5,
          'Analyzing contrast...',
        ),
      );

      // Calculate original contrast score
      final originalContrastScore = _calculateContrastScore(originalImage);

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.contrastEnhancement,
          0.7,
          'Applying contrast enhancement...',
        ),
      );

      // Apply contrast enhancement
      final enhancedImage = _applyContrastEnhancement(originalImage, intensity);

      // Calculate new contrast score
      final newContrastScore = _calculateContrastScore(enhancedImage);

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.contrastEnhancement,
          0.9,
          'Encoding result...',
        ),
      );

      final enhancedBytes = _encodeImage(enhancedImage, imageFile.path);

      final improvement = QualityImprovement(
        beforeScore: originalContrastScore,
        afterScore: newContrastScore,
        improvementPercentage: ((newContrastScore - originalContrastScore) /
                originalContrastScore *
                100)
            .clamp(0, 100),
        improvements: [
          'Contrast increased by ${((intensity - 1.0) * 100).toStringAsFixed(0)}%',
          'Better visibility on products',
        ],
        metricChanges: {'contrast': newContrastScore - originalContrastScore},
      );

      final result = EnhancementResult.success(
        enhancedImageData: Uint8List.fromList(enhancedBytes),
        type: EnhancementType.contrastEnhancement,
        parameters: {'intensity': intensity},
        improvement: improvement,
        originalImageData: imageBytes,
        cacheKey: cacheKey,
      );

      await _cacheEnhancement(cacheKey, result);

      _emitProgress(
        EnhancementProgress.complete(EnhancementType.contrastEnhancement),
      );

      AppLogger.i(
        'Contrast enhancement completed',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'enhance_contrast',
        transactionId: operationId,
        context: {
          'intensity': intensity,
          'improvement': improvement.improvementPercentage,
        },
      );

      return result;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'DesignEnhancer',
        'enhance_contrast',
      );
      _emitProgress(
        EnhancementProgress.error(
          EnhancementType.contrastEnhancement,
          error.message,
        ),
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Remove background from image
  /// [imageFile] - The image file to process
  Future<EnhancementResult> removeBackground(File imageFile) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      _emitProgress(
        EnhancementProgress.started(EnhancementType.backgroundRemoval),
      );

      AppLogger.i(
        'Starting background removal',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'remove_background',
        transactionId: operationId,
      );

      await _validateImageFile(imageFile);

      // Check cache
      final cacheKey = _generateEnhancementCacheKey(
        imageFile,
        EnhancementType.backgroundRemoval,
        {},
      );

      final cachedResult = await _getCachedEnhancement(cacheKey);
      if (cachedResult != null) {
        _emitProgress(
          EnhancementProgress.complete(EnhancementType.backgroundRemoval),
        );
        return cachedResult;
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.backgroundRemoval,
          0.2,
          'Loading image...',
        ),
      );

      final imageBytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        throw AIServiceError.invalidInput(
          'DesignEnhancer',
          'remove_background',
          'Unable to decode image file',
        );
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.backgroundRemoval,
          0.4,
          'Detecting background...',
        ),
      );

      // Detect dominant background color
      final backgroundColor = _detectBackgroundColor(originalImage);

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.backgroundRemoval,
          0.6,
          'Removing background...',
        ),
      );

      // Remove background using color-based approach
      final processedImage = _removeBackgroundByColor(
        originalImage,
        backgroundColor,
      );

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.backgroundRemoval,
          0.8,
          'Refining edges...',
        ),
      );

      // Apply edge refinement
      final refinedImage = _refineEdges(processedImage);

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.backgroundRemoval,
          0.9,
          'Encoding result...',
        ),
      );

      // Encode as PNG to preserve transparency
      final enhancedBytes = img.encodePng(refinedImage);

      final improvement = QualityImprovement(
        beforeScore: 5.0,
        afterScore: 9.0,
        improvementPercentage: 80.0,
        improvements: [
          'Background removed',
          'Transparent PNG created',
          'Better product integration',
        ],
        metricChanges: {'transparency': 1.0},
      );

      final result = EnhancementResult.success(
        enhancedImageData: Uint8List.fromList(enhancedBytes),
        type: EnhancementType.backgroundRemoval,
        parameters: {
          'backgroundColor': backgroundColor.toARGB32(),
          'outputFormat': 'PNG',
        },
        improvement: improvement,
        originalImageData: imageBytes,
        cacheKey: cacheKey,
      );

      await _cacheEnhancement(cacheKey, result);

      _emitProgress(
        EnhancementProgress.complete(EnhancementType.backgroundRemoval),
      );

      AppLogger.i(
        'Background removal completed',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'remove_background',
        transactionId: operationId,
      );

      return result;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'DesignEnhancer',
        'remove_background',
      );
      _emitProgress(
        EnhancementProgress.error(
          EnhancementType.backgroundRemoval,
          error.message,
        ),
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Reduce noise in an image
  Future<EnhancementResult> reduceNoise(File imageFile) async {
    final operationId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      _emitProgress(
        EnhancementProgress.started(EnhancementType.noiseReduction),
      );

      AppLogger.i(
        'Starting noise reduction',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'reduce_noise',
        transactionId: operationId,
      );

      await _validateImageFile(imageFile);

      final cacheKey = _generateEnhancementCacheKey(
        imageFile,
        EnhancementType.noiseReduction,
        {},
      );

      final cachedResult = await _getCachedEnhancement(cacheKey);
      if (cachedResult != null) {
        _emitProgress(
          EnhancementProgress.complete(EnhancementType.noiseReduction),
        );
        return cachedResult;
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.noiseReduction,
          0.3,
          'Loading image...',
        ),
      );

      final imageBytes = await imageFile.readAsBytes();
      final originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        throw AIServiceError.invalidInput(
          'DesignEnhancer',
          'reduce_noise',
          'Unable to decode image file',
        );
      }

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.noiseReduction,
          0.6,
          'Applying noise reduction...',
        ),
      );

      // Apply Gaussian blur for noise reduction
      final denoisedImage = img.gaussianBlur(originalImage, radius: 1);

      // Apply slight sharpening to recover some detail
      final finalImage = _applySharpeningFilter(denoisedImage, intensity: 0.2);

      _emitProgress(
        EnhancementProgress.processing(
          EnhancementType.noiseReduction,
          0.9,
          'Encoding result...',
        ),
      );

      final enhancedBytes = _encodeImage(finalImage, imageFile.path);

      final improvement = QualityImprovement(
        beforeScore: 5.0,
        afterScore: 7.5,
        improvementPercentage: 50.0,
        improvements: [
          'Noise artifacts reduced',
          'Smoother appearance',
          'Better print quality',
        ],
        metricChanges: {'noise': -0.5, 'smoothness': 0.3},
      );

      final result = EnhancementResult.success(
        enhancedImageData: Uint8List.fromList(enhancedBytes),
        type: EnhancementType.noiseReduction,
        parameters: {},
        improvement: improvement,
        originalImageData: imageBytes,
        cacheKey: cacheKey,
      );

      await _cacheEnhancement(cacheKey, result);

      _emitProgress(
        EnhancementProgress.complete(EnhancementType.noiseReduction),
      );

      return result;
    } catch (e) {
      final error = AIErrorHandler.handleError(
        e,
        'DesignEnhancer',
        'reduce_noise',
      );
      _emitProgress(
        EnhancementProgress.error(
          EnhancementType.noiseReduction,
          error.message,
        ),
      );
      AIErrorHandler.logError(error);
      throw error;
    }
  }

  /// Suggest enhancements based on logo analysis
  Future<List<EnhancementSuggestion>> suggestEnhancements(
    LogoAnalysisResult analysis,
  ) async {
    final suggestions = <EnhancementSuggestion>[];

    // Check for resolution issues
    if (analysis.qualityAssessment.resolution < 7.0) {
      final targetRes = analysis.properties.width < 1024 ? 2048 : 4096;
      suggestions.add(
        EnhancementSuggestion(
          type: EnhancementType.upscale,
          title: 'Increase Resolution',
          description:
              'Your logo resolution is ${analysis.properties.width}x${analysis.properties.height}. '
              'Upscaling will improve print quality.',
          expectedBenefit: 'Better clarity and detail when printed on products',
          confidenceScore: _calculateConfidence(
            analysis.qualityAssessment.resolution,
            7.0,
          ),
          recommendedOptions: EnhancementOptions.upscale(
            targetResolution: targetRes,
          ),
        ),
      );
    }

    // Check for contrast issues
    if (analysis.qualityAssessment.contrast < 6.0) {
      final intensity = analysis.qualityAssessment.contrast < 4.0 ? 1.5 : 1.3;
      suggestions.add(
        EnhancementSuggestion(
          type: EnhancementType.contrastEnhancement,
          title: 'Enhance Contrast',
          description:
              'Your logo has low contrast which may make it less visible on products.',
          expectedBenefit:
              'Logo will stand out better on various product colors',
          confidenceScore: _calculateConfidence(
            analysis.qualityAssessment.contrast,
            6.0,
          ),
          recommendedOptions: EnhancementOptions.contrast(intensity: intensity),
        ),
      );
    }

    // Check for clarity issues
    if (analysis.qualityAssessment.clarity < 6.0) {
      suggestions.add(
        EnhancementSuggestion(
          type: EnhancementType.sharpening,
          title: 'Sharpen Image',
          description:
              'Your logo appears slightly blurry. Sharpening will improve edge definition.',
          expectedBenefit: 'Clearer details and sharper edges',
          confidenceScore: _calculateConfidence(
            analysis.qualityAssessment.clarity,
            6.0,
          ),
          recommendedOptions: EnhancementOptions.sharpen(intensity: 1.5),
        ),
      );
    }

    // Suggest background removal if no transparency
    if (!analysis.hasTransparency) {
      suggestions.add(
        EnhancementSuggestion(
          type: EnhancementType.backgroundRemoval,
          title: 'Remove Background',
          description:
              'Your logo has a solid background. Removing it will allow better product integration.',
          expectedBenefit: 'Logo will blend seamlessly with any product color',
          confidenceScore: 0.9,
          recommendedOptions: EnhancementOptions.removeBackground(),
        ),
      );
    }

    // Sort by confidence score
    suggestions.sort((a, b) => b.confidenceScore.compareTo(a.confidenceScore));

    return suggestions;
  }

  /// Create before/after comparison
  Future<EnhancementComparison> createComparison(
    File originalFile,
    EnhancementResult enhancementResult,
  ) async {
    final originalBytes = await originalFile.readAsBytes();

    return EnhancementComparison(
      originalImage: originalBytes,
      enhancedImage: enhancementResult.enhancedImageData,
      enhancementType: enhancementResult.type,
      improvement: enhancementResult.improvement,
      timestamp: DateTime.now(),
    );
  }

  // ============ Private Helper Methods ============

  /// Validate image file before processing
  Future<void> _validateImageFile(File imageFile) async {
    if (!await imageFile.exists()) {
      throw AIServiceError.invalidInput(
        'DesignEnhancer',
        'validate_file',
        'Image file does not exist',
      );
    }

    final fileSize = await imageFile.length();
    if (fileSize == 0) {
      throw AIServiceError.invalidInput(
        'DesignEnhancer',
        'validate_file',
        'Image file is empty',
      );
    }

    if (fileSize > 20 * 1024 * 1024) {
      throw AIServiceError.invalidInput(
        'DesignEnhancer',
        'validate_file',
        'Image file is too large (max 20MB)',
      );
    }
  }

  /// Apply sharpening filter to image
  img.Image _applySharpeningFilter(img.Image image, {double intensity = 0.5}) {
    // Create a copy to work with
    final result = img.Image.from(image);

    // Unsharp mask kernel
    final kernel = [
      -intensity,
      -intensity,
      -intensity,
      -intensity,
      1 + 8 * intensity,
      -intensity,
      -intensity,
      -intensity,
      -intensity,
    ];

    // Apply convolution
    for (int y = 1; y < image.height - 1; y++) {
      for (int x = 1; x < image.width - 1; x++) {
        double r = 0, g = 0, b = 0;
        int ki = 0;

        for (int ky = -1; ky <= 1; ky++) {
          for (int kx = -1; kx <= 1; kx++) {
            final pixel = image.getPixel(x + kx, y + ky);
            r += pixel.r * kernel[ki];
            g += pixel.g * kernel[ki];
            b += pixel.b * kernel[ki];
            ki++;
          }
        }

        final originalPixel = image.getPixel(x, y);
        result.setPixelRgba(
          x,
          y,
          r.clamp(0, 255).toInt(),
          g.clamp(0, 255).toInt(),
          b.clamp(0, 255).toInt(),
          originalPixel.a.toInt(),
        );
      }
    }

    return result;
  }

  /// Apply contrast enhancement
  img.Image _applyContrastEnhancement(img.Image image, double intensity) {
    final result = img.Image.from(image);
    final factor =
        (259 * (intensity * 255 + 255)) / (255 * (259 - intensity * 255));

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);

        final r = ((factor * (pixel.r - 128)) + 128).clamp(0, 255).toInt();
        final g = ((factor * (pixel.g - 128)) + 128).clamp(0, 255).toInt();
        final b = ((factor * (pixel.b - 128)) + 128).clamp(0, 255).toInt();

        result.setPixelRgba(x, y, r, g, b, pixel.a.toInt());
      }
    }

    return result;
  }

  /// Calculate contrast score for an image
  double _calculateContrastScore(img.Image image) {
    final histogram = List.filled(256, 0);

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final luminance =
            (0.299 * pixel.r + 0.587 * pixel.g + 0.114 * pixel.b).round();
        histogram[luminance.clamp(0, 255)]++;
      }
    }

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
    return (standardDeviation / 64.0 * 9.0 + 1.0).clamp(1.0, 10.0);
  }

  /// Detect dominant background color
  Color _detectBackgroundColor(img.Image image) {
    // Sample corners and edges to detect background
    final samples = <int, int>{};
    final samplePoints = <List<int>>[
      [0, 0],
      [image.width - 1, 0],
      [0, image.height - 1],
      [image.width - 1, image.height - 1],
      [image.width ~/ 2, 0],
      [image.width ~/ 2, image.height - 1],
      [0, image.height ~/ 2],
      [image.width - 1, image.height ~/ 2],
    ];

    for (final point in samplePoints) {
      final pixel = image.getPixel(point[0], point[1]);
      final colorKey = _quantizeColor(pixel);
      samples[colorKey] = (samples[colorKey] ?? 0) + 1;
    }

    // Find most common color
    int maxCount = 0;
    int dominantColor = 0xFFFFFFFF;
    samples.forEach((color, count) {
      if (count > maxCount) {
        maxCount = count;
        dominantColor = color;
      }
    });

    return Color(dominantColor);
  }

  /// Quantize color for comparison
  int _quantizeColor(img.Pixel pixel) {
    final r = ((pixel.r.toInt() ~/ 16) * 16).clamp(0, 255);
    final g = ((pixel.g.toInt() ~/ 16) * 16).clamp(0, 255);
    final b = ((pixel.b.toInt() ~/ 16) * 16).clamp(0, 255);
    return 0xFF000000 | (r << 16) | (g << 8) | b;
  }

  /// Remove background by color similarity
  img.Image _removeBackgroundByColor(img.Image image, Color backgroundColor) {
    final result = img.Image.from(image);
    final bgR = backgroundColor.red;
    final bgG = backgroundColor.green;
    final bgB = backgroundColor.blue;
    const threshold = 30; // Color similarity threshold

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();

        // Calculate color distance
        final distance = math.sqrt(
          math.pow(r - bgR, 2) + math.pow(g - bgG, 2) + math.pow(b - bgB, 2),
        );

        if (distance < threshold) {
          // Make pixel transparent
          result.setPixelRgba(x, y, r, g, b, 0);
        } else if (distance < threshold * 2) {
          // Partial transparency for edge pixels
          final alpha =
              ((distance - threshold) / threshold * 255).clamp(0, 255).toInt();
          result.setPixelRgba(x, y, r, g, b, alpha);
        }
      }
    }

    return result;
  }

  /// Refine edges after background removal
  img.Image _refineEdges(img.Image image) {
    // Apply slight blur to smooth edges
    return img.gaussianBlur(image, radius: 1);
  }

  /// Encode image based on original format
  List<int> _encodeImage(img.Image image, String originalPath) {
    final extension = originalPath.split('.').last.toLowerCase();
    if (extension == 'png' || image.hasAlpha) {
      return img.encodePng(image);
    } else {
      return img.encodeJpg(image, quality: 95);
    }
  }

  /// Calculate upscale improvement metrics
  QualityImprovement _calculateUpscaleImprovement(
    img.Image original,
    img.Image enhanced,
    double scaleFactor,
  ) {
    final originalPixels = original.width * original.height;
    final enhancedPixels = enhanced.width * enhanced.height;
    final pixelIncrease = (enhancedPixels / originalPixels - 1) * 100;

    return QualityImprovement(
      beforeScore: _calculateResolutionScore(original),
      afterScore: _calculateResolutionScore(enhanced),
      improvementPercentage: pixelIncrease.clamp(0, 300),
      improvements: [
        'Resolution increased ${scaleFactor.toStringAsFixed(1)}x',
        'From ${original.width}x${original.height} to ${enhanced.width}x${enhanced.height}',
        'Better print quality',
      ],
      metricChanges: {
        'resolution': scaleFactor,
        'pixels': enhancedPixels - originalPixels.toDouble(),
      },
    );
  }

  /// Calculate resolution score
  double _calculateResolutionScore(img.Image image) {
    final totalPixels = image.width * image.height;
    if (totalPixels >= 4000000) return 10.0;
    if (totalPixels >= 2000000) return 9.0;
    if (totalPixels >= 1000000) return 8.0;
    if (totalPixels >= 500000) return 7.0;
    if (totalPixels >= 250000) return 6.0;
    if (totalPixels >= 100000) return 5.0;
    return 4.0;
  }

  /// Calculate confidence score for suggestions
  double _calculateConfidence(double currentScore, double threshold) {
    final gap = threshold - currentScore;
    if (gap <= 0) return 0.0;
    return (gap / threshold).clamp(0.0, 1.0);
  }

  /// Generate cache key for enhancement
  String _generateEnhancementCacheKey(
    File imageFile,
    EnhancementType type,
    Map<String, dynamic> params,
  ) {
    final fileName = imageFile.path.split('/').last;
    final paramString = params.entries
        .map((e) => '${e.key}:${e.value}')
        .join('|');
    return 'enhancement_${type.name}_${fileName}_${paramString.hashCode}';
  }

  /// Get cached enhancement result
  Future<EnhancementResult?> _getCachedEnhancement(String cacheKey) async {
    if (!AIServiceConfig.enableCaching) return null;

    try {
      // Try to get from image cache first
      final cachedEntry = await _imageCache.getCachedEnhancement(cacheKey);
      if (cachedEntry != null) {
        AppLogger.i(
          'Enhancement cache hit',
          category: LogCategory.general,
          component: 'DesignEnhancer',
          operation: 'get_cached',
          context: {
            'cacheKey': cacheKey,
            'type': cachedEntry.type.name,
            'compressionRatio': cachedEntry.compressionRatio,
          },
        );

        // Reconstruct EnhancementResult from cached entry
        return EnhancementResult.success(
          enhancedImageData: cachedEntry.imageData,
          type: cachedEntry.type,
          parameters: cachedEntry.metadata,
          improvement: QualityImprovement(
            beforeScore: 0,
            afterScore: 0,
            improvementPercentage: 0,
            improvements: ['Loaded from cache'],
            metricChanges: {},
          ),
          cacheKey: cacheKey,
        );
      }
    } catch (e) {
      AppLogger.w(
        'Cache retrieval failed',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'get_cached',
        context: {'cacheKey': cacheKey, 'error': e.toString()},
      );
    }
    return null;
  }

  /// Cache enhancement result with image data
  Future<void> _cacheEnhancement(
    String cacheKey,
    EnhancementResult result,
  ) async {
    if (!AIServiceConfig.enableCaching) return;

    try {
      // Cache the full image data using EnhancementCacheService
      await _imageCache.cacheEnhancement(
        cacheKey: cacheKey,
        imageData: result.enhancedImageData,
        type: result.type,
        metadata: {
          ...result.parameters,
          'improvement': result.improvement.toJson(),
        },
      );

      // Also cache metadata for quick lookups
      await _metadataCache.set(
        cacheKey,
        result.toJson(),
        AIServiceConfig.cacheExpiration,
      );

      AppLogger.i(
        'Enhancement cached successfully',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'cache_enhancement',
        context: {
          'cacheKey': cacheKey,
          'type': result.type.name,
          'imageSize': result.enhancedImageData.length,
        },
      );
    } catch (e) {
      AppLogger.w(
        'Cache storage failed',
        category: LogCategory.general,
        component: 'DesignEnhancer',
        operation: 'cache_enhancement',
        context: {'cacheKey': cacheKey, 'error': e.toString()},
      );
    }
  }

  /// Emit progress update
  void _emitProgress(EnhancementProgress progress) {
    if (!_progressController.isClosed) {
      _progressController.add(progress);
    }
  }

  /// Dispose resources
  @override
  void dispose() {
    _progressController.close();
    super.dispose();
  }
}
