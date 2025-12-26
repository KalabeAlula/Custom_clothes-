import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;
import '../config.dart';
import '../model/enhancement_result.dart';
import '../utils/logger.dart';

/// Service for caching enhanced images locally with compression and optimization
class EnhancementCacheService {
  static EnhancementCacheService? _instance;
  Directory? _cacheDirectory;
  final Map<String, EnhancementCacheEntry> _memoryCache = {};
  final int _maxMemoryCacheSize;
  final int _maxDiskCacheSizeMB;

  EnhancementCacheService._internal({
    int maxMemoryCacheSize = 10,
    int maxDiskCacheSizeMB = 100,
  }) : _maxMemoryCacheSize = maxMemoryCacheSize,
       _maxDiskCacheSizeMB = maxDiskCacheSizeMB;

  factory EnhancementCacheService({
    int maxMemoryCacheSize = 10,
    int maxDiskCacheSizeMB = 100,
  }) {
    _instance ??= EnhancementCacheService._internal(
      maxMemoryCacheSize: maxMemoryCacheSize,
      maxDiskCacheSizeMB: maxDiskCacheSizeMB,
    );
    return _instance!;
  }

  /// Initialize the cache service
  Future<void> initialize() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      _cacheDirectory = Directory('${appDir.path}/enhancement_cache');

      if (!await _cacheDirectory!.exists()) {
        await _cacheDirectory!.create(recursive: true);
      }

      // Clean expired entries on startup
      await _cleanExpiredEntries();

      AppLogger.i(
        'Enhancement cache initialized',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'initialize',
        context: {
          'cacheDir': _cacheDirectory!.path,
          'maxMemoryCache': _maxMemoryCacheSize,
          'maxDiskCacheMB': _maxDiskCacheSizeMB,
        },
      );
    } catch (e) {
      AppLogger.e(
        'Failed to initialize enhancement cache',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'initialize',
        context: {'error': e.toString()},
      );
    }
  }

  /// Cache an enhanced image with metadata
  Future<void> cacheEnhancement({
    required String cacheKey,
    required Uint8List imageData,
    required EnhancementType type,
    required Map<String, dynamic> metadata,
    Duration? expiration,
  }) async {
    try {
      await _ensureInitialized();

      final effectiveExpiration = expiration ?? AIServiceConfig.cacheExpiration;
      final expirationTime = DateTime.now().add(effectiveExpiration);

      // Compress image if needed
      final compressedData = await _compressImageIfNeeded(imageData, type);

      // Store in memory cache
      _addToMemoryCache(
        cacheKey,
        EnhancementCacheEntry(
          imageData: compressedData,
          type: type,
          metadata: metadata,
          expirationTime: expirationTime,
          createdAt: DateTime.now(),
          originalSize: imageData.length,
          compressedSize: compressedData.length,
        ),
      );

      // Store on disk
      await _saveToDisk(
        cacheKey,
        compressedData,
        type,
        metadata,
        expirationTime,
      );

      AppLogger.i(
        'Enhancement cached',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'cache_enhancement',
        context: {
          'cacheKey': cacheKey,
          'type': type.name,
          'originalSize': imageData.length,
          'compressedSize': compressedData.length,
          'compressionRatio': (compressedData.length / imageData.length * 100)
              .toStringAsFixed(1),
        },
      );
    } catch (e) {
      AppLogger.w(
        'Failed to cache enhancement',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'cache_enhancement',
        context: {'cacheKey': cacheKey, 'error': e.toString()},
      );
    }
  }

  /// Retrieve cached enhancement
  Future<EnhancementCacheEntry?> getCachedEnhancement(String cacheKey) async {
    try {
      await _ensureInitialized();

      // Check memory cache first
      if (_memoryCache.containsKey(cacheKey)) {
        final entry = _memoryCache[cacheKey]!;
        if (!entry.isExpired) {
          AppLogger.i(
            'Cache hit (memory)',
            category: LogCategory.general,
            component: 'EnhancementCacheService',
            operation: 'get_cached',
            context: {'cacheKey': cacheKey},
          );
          return entry;
        } else {
          _memoryCache.remove(cacheKey);
        }
      }

      // Check disk cache
      final diskEntry = await _loadFromDisk(cacheKey);
      if (diskEntry != null && !diskEntry.isExpired) {
        // Add to memory cache for faster access
        _addToMemoryCache(cacheKey, diskEntry);

        AppLogger.i(
          'Cache hit (disk)',
          category: LogCategory.general,
          component: 'EnhancementCacheService',
          operation: 'get_cached',
          context: {'cacheKey': cacheKey},
        );
        return diskEntry;
      }

      return null;
    } catch (e) {
      AppLogger.w(
        'Failed to retrieve cached enhancement',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'get_cached',
        context: {'cacheKey': cacheKey, 'error': e.toString()},
      );
      return null;
    }
  }

  /// Remove specific cache entry
  Future<void> removeEntry(String cacheKey) async {
    try {
      await _ensureInitialized();

      _memoryCache.remove(cacheKey);

      final imageFile = File('${_cacheDirectory!.path}/$cacheKey.img');
      final metaFile = File('${_cacheDirectory!.path}/$cacheKey.meta');

      if (await imageFile.exists()) await imageFile.delete();
      if (await metaFile.exists()) await metaFile.delete();

      AppLogger.i(
        'Cache entry removed',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'remove_entry',
        context: {'cacheKey': cacheKey},
      );
    } catch (e) {
      AppLogger.w(
        'Failed to remove cache entry',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'remove_entry',
        context: {'cacheKey': cacheKey, 'error': e.toString()},
      );
    }
  }

  /// Clear all cached enhancements
  Future<void> clearAll() async {
    try {
      await _ensureInitialized();

      _memoryCache.clear();

      if (_cacheDirectory != null && await _cacheDirectory!.exists()) {
        await for (final entity in _cacheDirectory!.list()) {
          await entity.delete();
        }
      }

      AppLogger.i(
        'Enhancement cache cleared',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'clear_all',
      );
    } catch (e) {
      AppLogger.e(
        'Failed to clear enhancement cache',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'clear_all',
        context: {'error': e.toString()},
      );
    }
  }

  /// Get cache statistics
  Future<EnhancementCacheStats> getStatistics() async {
    try {
      await _ensureInitialized();

      int diskEntries = 0;
      int totalDiskSize = 0;
      int expiredEntries = 0;

      if (_cacheDirectory != null && await _cacheDirectory!.exists()) {
        await for (final entity in _cacheDirectory!.list()) {
          if (entity is File && entity.path.endsWith('.img')) {
            diskEntries++;
            totalDiskSize += await entity.length();
          }
          if (entity is File && entity.path.endsWith('.meta')) {
            try {
              final metaContent = await entity.readAsString();
              final meta = jsonDecode(metaContent) as Map<String, dynamic>;
              final expiration = DateTime.parse(
                meta['expirationTime'] as String,
              );
              if (DateTime.now().isAfter(expiration)) {
                expiredEntries++;
              }
            } catch (_) {
              expiredEntries++;
            }
          }
        }
      }

      return EnhancementCacheStats(
        memoryEntries: _memoryCache.length,
        diskEntries: diskEntries,
        totalDiskSizeBytes: totalDiskSize,
        expiredEntries: expiredEntries,
        maxMemoryEntries: _maxMemoryCacheSize,
        maxDiskSizeMB: _maxDiskCacheSizeMB,
      );
    } catch (e) {
      AppLogger.e(
        'Failed to get cache statistics',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'get_statistics',
        context: {'error': e.toString()},
      );
      return EnhancementCacheStats(
        memoryEntries: 0,
        diskEntries: 0,
        totalDiskSizeBytes: 0,
        expiredEntries: 0,
        maxMemoryEntries: _maxMemoryCacheSize,
        maxDiskSizeMB: _maxDiskCacheSizeMB,
      );
    }
  }

  // ============ Private Helper Methods ============

  Future<void> _ensureInitialized() async {
    if (_cacheDirectory == null) {
      await initialize();
    }
  }

  void _addToMemoryCache(String key, EnhancementCacheEntry entry) {
    // Enforce memory cache size limit
    while (_memoryCache.length >= _maxMemoryCacheSize) {
      // Remove oldest entry
      final oldestKey =
          _memoryCache.entries
              .reduce(
                (a, b) => a.value.createdAt.isBefore(b.value.createdAt) ? a : b,
              )
              .key;
      _memoryCache.remove(oldestKey);
    }
    _memoryCache[key] = entry;
  }

  Future<Uint8List> _compressImageIfNeeded(
    Uint8List imageData,
    EnhancementType type,
  ) async {
    // Don't compress if already small
    if (imageData.length < 100 * 1024) {
      return imageData;
    }

    try {
      final image = img.decodeImage(imageData);
      if (image == null) return imageData;

      // For background removal, keep PNG format
      if (type == EnhancementType.backgroundRemoval || image.hasAlpha) {
        // Use PNG with compression
        return Uint8List.fromList(img.encodePng(image, level: 6));
      }

      // For other types, use JPEG with quality optimization
      int quality = 90;
      if (imageData.length > 1024 * 1024) {
        quality = 85; // Larger files get more compression
      }
      if (imageData.length > 5 * 1024 * 1024) {
        quality = 80;
      }

      return Uint8List.fromList(img.encodeJpg(image, quality: quality));
    } catch (e) {
      // If compression fails, return original
      return imageData;
    }
  }

  Future<void> _saveToDisk(
    String cacheKey,
    Uint8List imageData,
    EnhancementType type,
    Map<String, dynamic> metadata,
    DateTime expirationTime,
  ) async {
    // Check disk space limit
    await _enforceDiskLimit();

    final imageFile = File('${_cacheDirectory!.path}/$cacheKey.img');
    final metaFile = File('${_cacheDirectory!.path}/$cacheKey.meta');

    // Save image data
    await imageFile.writeAsBytes(imageData);

    // Save metadata
    final metaData = {
      'type': type.name,
      'metadata': metadata,
      'expirationTime': expirationTime.toIso8601String(),
      'createdAt': DateTime.now().toIso8601String(),
      'originalSize': metadata['originalSize'] ?? imageData.length,
      'compressedSize': imageData.length,
    };
    await metaFile.writeAsString(jsonEncode(metaData));
  }

  Future<EnhancementCacheEntry?> _loadFromDisk(String cacheKey) async {
    try {
      final imageFile = File('${_cacheDirectory!.path}/$cacheKey.img');
      final metaFile = File('${_cacheDirectory!.path}/$cacheKey.meta');

      if (!await imageFile.exists() || !await metaFile.exists()) {
        return null;
      }

      final imageData = await imageFile.readAsBytes();
      final metaContent = await metaFile.readAsString();
      final meta = jsonDecode(metaContent) as Map<String, dynamic>;

      return EnhancementCacheEntry(
        imageData: imageData,
        type: EnhancementType.values.firstWhere(
          (t) => t.name == meta['type'],
          orElse: () => EnhancementType.upscale,
        ),
        metadata: Map<String, dynamic>.from(meta['metadata'] ?? {}),
        expirationTime: DateTime.parse(meta['expirationTime'] as String),
        createdAt: DateTime.parse(meta['createdAt'] as String),
        originalSize: meta['originalSize'] as int? ?? imageData.length,
        compressedSize: meta['compressedSize'] as int? ?? imageData.length,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> _cleanExpiredEntries() async {
    if (_cacheDirectory == null || !await _cacheDirectory!.exists()) return;

    final now = DateTime.now();
    final toDelete = <String>[];

    await for (final entity in _cacheDirectory!.list()) {
      if (entity is File && entity.path.endsWith('.meta')) {
        try {
          final metaContent = await entity.readAsString();
          final meta = jsonDecode(metaContent) as Map<String, dynamic>;
          final expiration = DateTime.parse(meta['expirationTime'] as String);

          if (now.isAfter(expiration)) {
            final baseName = entity.path.replaceAll('.meta', '');
            toDelete.add(baseName);
          }
        } catch (_) {
          // Invalid meta file, mark for deletion
          final baseName = entity.path.replaceAll('.meta', '');
          toDelete.add(baseName);
        }
      }
    }

    for (final baseName in toDelete) {
      try {
        final imageFile = File('$baseName.img');
        final metaFile = File('$baseName.meta');
        if (await imageFile.exists()) await imageFile.delete();
        if (await metaFile.exists()) await metaFile.delete();
      } catch (_) {}
    }

    if (toDelete.isNotEmpty) {
      AppLogger.i(
        'Cleaned expired cache entries',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'clean_expired',
        context: {'removedCount': toDelete.length},
      );
    }
  }

  Future<void> _enforceDiskLimit() async {
    if (_cacheDirectory == null || !await _cacheDirectory!.exists()) return;

    int totalSize = 0;
    final entries = <MapEntry<String, int>>[];

    await for (final entity in _cacheDirectory!.list()) {
      if (entity is File && entity.path.endsWith('.img')) {
        final size = await entity.length();
        totalSize += size;
        entries.add(MapEntry(entity.path, size));
      }
    }

    final maxBytes = _maxDiskCacheSizeMB * 1024 * 1024;
    if (totalSize <= maxBytes) return;

    // Sort by modification time (oldest first)
    entries.sort((a, b) {
      final aFile = File(a.key);
      final bFile = File(b.key);
      return aFile.lastModifiedSync().compareTo(bFile.lastModifiedSync());
    });

    // Remove oldest entries until under limit
    int removed = 0;
    for (final entry in entries) {
      if (totalSize <= maxBytes * 0.8) break; // Keep 20% buffer

      try {
        final imageFile = File(entry.key);
        final metaFile = File(entry.key.replaceAll('.img', '.meta'));

        await imageFile.delete();
        if (await metaFile.exists()) await metaFile.delete();

        totalSize -= entry.value;
        removed++;
      } catch (_) {}
    }

    if (removed > 0) {
      AppLogger.i(
        'Enforced disk cache limit',
        category: LogCategory.general,
        component: 'EnhancementCacheService',
        operation: 'enforce_disk_limit',
        context: {
          'removedCount': removed,
          'newSizeMB': totalSize / 1024 / 1024,
        },
      );
    }
  }
}

/// Cache entry for enhanced images
class EnhancementCacheEntry {
  final Uint8List imageData;
  final EnhancementType type;
  final Map<String, dynamic> metadata;
  final DateTime expirationTime;
  final DateTime createdAt;
  final int originalSize;
  final int compressedSize;

  const EnhancementCacheEntry({
    required this.imageData,
    required this.type,
    required this.metadata,
    required this.expirationTime,
    required this.createdAt,
    required this.originalSize,
    required this.compressedSize,
  });

  bool get isExpired => DateTime.now().isAfter(expirationTime);

  double get compressionRatio => compressedSize / originalSize;
}

/// Cache statistics
class EnhancementCacheStats {
  final int memoryEntries;
  final int diskEntries;
  final int totalDiskSizeBytes;
  final int expiredEntries;
  final int maxMemoryEntries;
  final int maxDiskSizeMB;

  const EnhancementCacheStats({
    required this.memoryEntries,
    required this.diskEntries,
    required this.totalDiskSizeBytes,
    required this.expiredEntries,
    required this.maxMemoryEntries,
    required this.maxDiskSizeMB,
  });

  double get diskUtilization =>
      totalDiskSizeBytes / (maxDiskSizeMB * 1024 * 1024);
  double get memoryUtilization => memoryEntries / maxMemoryEntries;
  int get activeEntries => diskEntries - expiredEntries;

  @override
  String toString() {
    return 'EnhancementCacheStats{'
        'memory: $memoryEntries/$maxMemoryEntries, '
        'disk: $diskEntries (${(totalDiskSizeBytes / 1024 / 1024).toStringAsFixed(1)}MB/$maxDiskSizeMB MB), '
        'expired: $expiredEntries}';
  }
}
