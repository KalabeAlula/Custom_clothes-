import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Different image quality levels for different purposes
enum ImageQuality {
  thumbnail(60, 300), // Thumbnails in admin lists
  medium(75, 800), // Product tiles
  high(85, 1200); // Product detail pages

  final int jpegQuality;
  final int targetWidth;

  const ImageQuality(this.jpegQuality, this.targetWidth);
}

class ImageOptimizationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Resize an image to target dimensions before uploading
  Future<Uint8List> optimizeImage(
    Uint8List imageBytes, {
    int targetWidth = 1080,
    int quality = 80,
  }) async {
    try {
      // Decode the image bytes
      img.Image? originalImage = img.decodeImage(imageBytes);

      if (originalImage == null) {
        throw Exception('Failed to decode image');
      }

      // Check if resizing is needed
      if (originalImage.width <= targetWidth) {
        // Still optimize the quality even if no resize needed
        return Uint8List.fromList(
          img.encodeJpg(originalImage, quality: quality),
        );
      }

      // Calculate target height to maintain aspect ratio
      int targetHeight =
          (originalImage.height * targetWidth / originalImage.width).round();

      // Resize the image
      img.Image resizedImage = img.copyResize(
        originalImage,
        width: targetWidth,
        height: targetHeight,
        interpolation: img.Interpolation.linear,
      );

      // Encode the resized image
      Uint8List optimizedBytes = Uint8List.fromList(
        img.encodeJpg(resizedImage, quality: quality),
      );

      print(
        'Image optimized: ${imageBytes.length} bytes -> ${optimizedBytes.length} bytes',
      );
      return optimizedBytes;
    } catch (e) {
      print('Error optimizing image: $e');
      return imageBytes; // Return original image if optimization fails
    }
  }

  /// Upload an optimized image to Supabase storage
  Future<String> uploadOptimizedImage(
    Uint8List imageBytes,
    String fileName,
    String bucket, {
    int targetWidth = 1080,
    int quality = 80,
  }) async {
    try {
      // Optimize the image
      final optimizedBytes = await optimizeImage(
        imageBytes,
        targetWidth: targetWidth,
        quality: quality,
      );

      // Upload to Supabase
      await _supabase.storage
          .from(bucket)
          .uploadBinary(
            fileName,
            optimizedBytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      // Return the public URL
      final publicUrl = _supabase.storage.from(bucket).getPublicUrl(fileName);

      return publicUrl;
    } catch (e) {
      print('Error uploading optimized image: $e');
      rethrow;
    }
  }

  /// Upload multiple variants of an image at different sizes/qualities for responsive design
  /// Returns the main image URL
  Future<String> uploadMultipleVariants(
    Uint8List imageBytes,
    String baseFileName,
    String bucket,
  ) async {
    try {
      // Create different variants of the image
      final img.Image? originalImage = img.decodeImage(imageBytes);
      if (originalImage == null) throw Exception('Failed to decode image');

      final String extension = '.jpg';
      final baseName = baseFileName.replaceAll(extension, '');

      // Main variant - used for main product display
      final String mainFileName = '$baseName$extension';
      final mainImageUrl = await uploadOptimizedImage(
        imageBytes,
        mainFileName,
        bucket,
        targetWidth: ImageQuality.high.targetWidth,
        quality: ImageQuality.high.jpegQuality,
      );

      // Thumbnail variant - used in admin lists and search results
      final String thumbnailFileName = '${baseName}_thumb$extension';
      await uploadOptimizedImage(
        imageBytes,
        thumbnailFileName,
        bucket,
        targetWidth: ImageQuality.thumbnail.targetWidth,
        quality: ImageQuality.thumbnail.jpegQuality,
      );

      // Medium variant - used in product tiles
      final String mediumFileName = '${baseName}_medium$extension';
      await uploadOptimizedImage(
        imageBytes,
        mediumFileName,
        bucket,
        targetWidth: ImageQuality.medium.targetWidth,
        quality: ImageQuality.medium.jpegQuality,
      );

      print('Uploaded 3 image variants for $baseName');

      // Return the URL of the main image
      return mainImageUrl;
    } catch (e) {
      print('Error uploading image variants: $e');
      rethrow;
    }
  }

  /// Get URL for a specific variant of an image
  String getVariantUrl(String originalUrl, String variant) {
    if (originalUrl.isEmpty) return originalUrl;

    final String extension = '.jpg';
    final fileName = originalUrl.split('/').last;
    final baseName = fileName.replaceAll(extension, '');
    final bucket = 'product-images';

    String variantFileName;
    switch (variant) {
      case 'thumb':
        variantFileName = '${baseName}_thumb$extension';
        break;
      case 'medium':
        variantFileName = '${baseName}_medium$extension';
        break;
      default:
        return originalUrl; // Return original if variant not recognized
    }

    return _supabase.storage.from(bucket).getPublicUrl(variantFileName);
  }

  // Get a Widget for displaying a Supabase image with optimization
  Widget getOptimizedNetworkImage({
    required String imageUrl,
    required double width,
    required double height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
    BuildContext? context,
  }) {
    // Check for infinite dimensions
    final bool hasInfiniteDimensions = width.isInfinite || height.isInfinite;

    // If dimensions are infinite, use CachedNetworkImage without memCache dimensions
    if (hasInfiniteDimensions) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        width: width.isFinite ? width : null,
        height: height.isFinite ? height : null,
        fit: fit,
        placeholder:
            (context, url) =>
                placeholder ?? const Center(child: CircularProgressIndicator()),
        errorWidget:
            (context, url, error) => errorWidget ?? const Icon(Icons.error),
      );
    }

    // Calculate cache width and height based on device pixel ratio
    final pixelRatio =
        context != null ? MediaQuery.of(context).devicePixelRatio : 3.0;
    final cacheWidth = (width * pixelRatio).round();
    final cacheHeight = (height * pixelRatio).round();

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: cacheWidth,
      memCacheHeight: cacheHeight,
      placeholder:
          (context, url) =>
              placeholder ?? const Center(child: CircularProgressIndicator()),
      errorWidget:
          (context, url, error) => errorWidget ?? const Icon(Icons.error),
    );
  }

  /// Get a responsive product image that automatically uses the appropriate variant
  /// based on the screen size
  Widget getResponsiveProductImage(
    String imageUrl, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    BuildContext? context,
  }) {
    if (context == null) {
      return getOptimizedNetworkImage(
        imageUrl: imageUrl,
        width: width ?? 300,
        height: height ?? 300,
        fit: fit,
      );
    }

    // Determine which image variant to use based on screen size
    final screenWidth = MediaQuery.of(context).size.width;
    String variantUrl;

    if (screenWidth < 600) {
      // Mobile screens - use medium quality
      variantUrl = getVariantUrl(imageUrl, 'medium');
    } else if (width != null && width < 400) {
      // Smaller containers even on larger screens - use medium quality
      variantUrl = getVariantUrl(imageUrl, 'medium');
    } else {
      // Large screens and large containers - use original high quality
      variantUrl = imageUrl;
    }

    return getOptimizedNetworkImage(
      imageUrl: variantUrl,
      width: width ?? 300,
      height: height ?? 300,
      fit: fit,
      context: context,
    );
  }
}
