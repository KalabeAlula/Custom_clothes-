import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';
import '../utils/logger.dart';

/// Service for caching AI responses to improve performance and reduce API calls
class AICacheService {
  static AICacheService? _instance;
  SharedPreferences? _prefs;

  AICacheService._internal();

  factory AICacheService() {
    _instance ??= AICacheService._internal();
    return _instance!;
  }

  /// Initialize the cache service
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      await _cleanExpiredEntries();

      if (AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'AI Cache Service initialized',
          category: LogCategory.general,
          component: 'AICacheService',
          operation: 'initialize',
          context: {
            'maxCacheSize': AIServiceConfig.maxCacheSize,
            'cacheExpiration': AIServiceConfig.cacheExpiration.inHours,
          },
        );
      }
    } catch (e) {
      AppLogger.e(
        'Failed to initialize AI Cache Service',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'initialize',
        context: {'error': e.toString()},
      );
    }
  }

  /// Get a cached value
  Future<dynamic> get(String key) async {
    if (_prefs == null) await initialize();

    try {
      final cacheKey = _buildCacheKey(key);
      final cachedData = _prefs!.getString(cacheKey);

      if (cachedData == null) {
        return null;
      }

      final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
      final expirationTime = DateTime.parse(cacheEntry['expiration'] as String);

      // Check if expired
      if (DateTime.now().isAfter(expirationTime)) {
        await _prefs!.remove(cacheKey);
        return null;
      }

      if (AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'Cache hit',
          category: LogCategory.general,
          component: 'AICacheService',
          operation: 'cache_get',
          context: {'key': key, 'expiration': expirationTime.toIso8601String()},
        );
      }

      return cacheEntry['data'];
    } catch (e) {
      AppLogger.w(
        'Cache retrieval failed',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'cache_get',
        context: {'key': key, 'error': e.toString()},
      );
      return null;
    }
  }

  /// Set a cached value with expiration
  Future<void> set(String key, dynamic data, Duration expiration) async {
    if (_prefs == null) await initialize();

    try {
      // Check cache size and clean if necessary
      await _enforceMaxCacheSize();

      final cacheKey = _buildCacheKey(key);
      final expirationTime = DateTime.now().add(expiration);

      final cacheEntry = {
        'data': data,
        'expiration': expirationTime.toIso8601String(),
        'created': DateTime.now().toIso8601String(),
      };

      await _prefs!.setString(cacheKey, jsonEncode(cacheEntry));

      if (AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'Cache set',
          category: LogCategory.general,
          component: 'AICacheService',
          operation: 'cache_set',
          context: {
            'key': key,
            'expiration': expirationTime.toIso8601String(),
            'dataSize': jsonEncode(data).length,
          },
        );
      }
    } catch (e) {
      AppLogger.w(
        'Cache storage failed',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'cache_set',
        context: {'key': key, 'error': e.toString()},
      );
    }
  }

  /// Remove a specific cache entry
  Future<void> remove(String key) async {
    if (_prefs == null) await initialize();

    try {
      final cacheKey = _buildCacheKey(key);
      await _prefs!.remove(cacheKey);

      if (AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'Cache entry removed',
          category: LogCategory.general,
          component: 'AICacheService',
          operation: 'cache_remove',
          context: {'key': key},
        );
      }
    } catch (e) {
      AppLogger.w(
        'Cache removal failed',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'cache_remove',
        context: {'key': key, 'error': e.toString()},
      );
    }
  }

  /// Clear all AI cache entries
  Future<void> clearAll() async {
    if (_prefs == null) await initialize();

    try {
      final keys = _prefs!.getKeys();
      final aiCacheKeys = keys.where(
        (key) => key.startsWith(AIServiceConfig.cacheKeyPrefix),
      );

      for (final key in aiCacheKeys) {
        await _prefs!.remove(key);
      }

      AppLogger.i(
        'AI cache cleared',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'cache_clear',
        context: {'entriesRemoved': aiCacheKeys.length},
      );
    } catch (e) {
      AppLogger.e(
        'Failed to clear AI cache',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'cache_clear',
        context: {'error': e.toString()},
      );
    }
  }

  /// Get cache statistics
  Future<CacheStatistics> getStatistics() async {
    if (_prefs == null) await initialize();

    try {
      final keys = _prefs!.getKeys();
      final aiCacheKeys = keys.where(
        (key) => key.startsWith(AIServiceConfig.cacheKeyPrefix),
      );

      int totalSize = 0;
      int expiredCount = 0;
      final now = DateTime.now();

      for (final key in aiCacheKeys) {
        final cachedData = _prefs!.getString(key);
        if (cachedData != null) {
          totalSize += cachedData.length;

          try {
            final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
            final expirationTime = DateTime.parse(
              cacheEntry['expiration'] as String,
            );
            if (now.isAfter(expirationTime)) {
              expiredCount++;
            }
          } catch (e) {
            // Invalid cache entry, count as expired
            expiredCount++;
          }
        }
      }

      return CacheStatistics(
        totalEntries: aiCacheKeys.length,
        expiredEntries: expiredCount,
        totalSizeBytes: totalSize,
        maxCacheSize: AIServiceConfig.maxCacheSize,
      );
    } catch (e) {
      AppLogger.e(
        'Failed to get cache statistics',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'get_statistics',
        context: {'error': e.toString()},
      );
      return CacheStatistics(
        totalEntries: 0,
        expiredEntries: 0,
        totalSizeBytes: 0,
        maxCacheSize: AIServiceConfig.maxCacheSize,
      );
    }
  }

  /// Build the full cache key with prefix
  String _buildCacheKey(String key) {
    return '${AIServiceConfig.cacheKeyPrefix}$key';
  }

  /// Clean expired cache entries
  Future<void> _cleanExpiredEntries() async {
    if (_prefs == null) return;

    try {
      final keys = _prefs!.getKeys();
      final aiCacheKeys = keys.where(
        (key) => key.startsWith(AIServiceConfig.cacheKeyPrefix),
      );
      final now = DateTime.now();
      int removedCount = 0;

      for (final key in aiCacheKeys) {
        final cachedData = _prefs!.getString(key);
        if (cachedData != null) {
          try {
            final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
            final expirationTime = DateTime.parse(
              cacheEntry['expiration'] as String,
            );

            if (now.isAfter(expirationTime)) {
              await _prefs!.remove(key);
              removedCount++;
            }
          } catch (e) {
            // Invalid cache entry, remove it
            await _prefs!.remove(key);
            removedCount++;
          }
        }
      }

      if (removedCount > 0 && AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'Expired cache entries cleaned',
          category: LogCategory.general,
          component: 'AICacheService',
          operation: 'clean_expired',
          context: {'removedCount': removedCount},
        );
      }
    } catch (e) {
      AppLogger.w(
        'Failed to clean expired cache entries',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'clean_expired',
        context: {'error': e.toString()},
      );
    }
  }

  /// Enforce maximum cache size by removing oldest entries
  Future<void> _enforceMaxCacheSize() async {
    if (_prefs == null) return;

    try {
      final keys = _prefs!.getKeys();
      final aiCacheKeys =
          keys
              .where((key) => key.startsWith(AIServiceConfig.cacheKeyPrefix))
              .toList();

      if (aiCacheKeys.length < AIServiceConfig.maxCacheSize) {
        return; // Within limits
      }

      // Get creation times and sort by oldest first
      final keyTimes = <String, DateTime>{};
      for (final key in aiCacheKeys) {
        final cachedData = _prefs!.getString(key);
        if (cachedData != null) {
          try {
            final cacheEntry = jsonDecode(cachedData) as Map<String, dynamic>;
            final createdTime = DateTime.parse(cacheEntry['created'] as String);
            keyTimes[key] = createdTime;
          } catch (e) {
            // Invalid entry, mark for removal
            keyTimes[key] = DateTime.fromMillisecondsSinceEpoch(0);
          }
        }
      }

      // Sort by creation time (oldest first)
      final sortedKeys =
          keyTimes.entries.toList()..sort((a, b) => a.value.compareTo(b.value));

      // Remove oldest entries to get within limit
      final entriesToRemove =
          sortedKeys.length - AIServiceConfig.maxCacheSize + 1;
      for (int i = 0; i < entriesToRemove; i++) {
        await _prefs!.remove(sortedKeys[i].key);
      }

      if (AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'Cache size enforced',
          category: LogCategory.general,
          component: 'AICacheService',
          operation: 'enforce_size',
          context: {
            'removedEntries': entriesToRemove,
            'currentSize': sortedKeys.length - entriesToRemove,
            'maxSize': AIServiceConfig.maxCacheSize,
          },
        );
      }
    } catch (e) {
      AppLogger.w(
        'Failed to enforce cache size limit',
        category: LogCategory.general,
        component: 'AICacheService',
        operation: 'enforce_size',
        context: {'error': e.toString()},
      );
    }
  }
}

/// Cache statistics data class
class CacheStatistics {
  final int totalEntries;
  final int expiredEntries;
  final int totalSizeBytes;
  final int maxCacheSize;

  const CacheStatistics({
    required this.totalEntries,
    required this.expiredEntries,
    required this.totalSizeBytes,
    required this.maxCacheSize,
  });

  int get activeEntries => totalEntries - expiredEntries;
  double get cacheUtilization =>
      maxCacheSize > 0 ? activeEntries / maxCacheSize : 0.0;

  @override
  String toString() {
    return 'CacheStatistics{total: $totalEntries, active: $activeEntries, expired: $expiredEntries, size: ${totalSizeBytes}B, utilization: ${(cacheUtilization * 100).toStringAsFixed(1)}%}';
  }
}
