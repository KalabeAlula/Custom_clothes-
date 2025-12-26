import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../utils/logger.dart';
import 'ai_cache_service.dart';

/// Base class for all AI services providing common functionality
abstract class AIServiceBase {
  final http.Client _httpClient;
  final AICacheService _cacheService;
  final String serviceName;

  AIServiceBase({
    required this.serviceName,
    http.Client? httpClient,
    AICacheService? cacheService,
  }) : _httpClient = httpClient ?? http.Client(),
       _cacheService = cacheService ?? AICacheService();

  /// Make an authenticated HTTP request to an AI service
  Future<AIServiceResponse<T>> makeRequest<T>({
    required String endpoint,
    required String method,
    Map<String, String>? headers,
    dynamic body,
    Duration? timeout,
    T Function(Map<String, dynamic>)? parser,
  }) async {
    final requestTimeout = timeout ?? AIServiceConfig.requestTimeout;
    final requestId = DateTime.now().millisecondsSinceEpoch.toString();

    try {
      // Check rate limiting
      if (!await _checkRateLimit()) {
        return AIServiceResponse<T>(
          success: false,
          error: 'Rate limit exceeded for $serviceName',
          timestamp: DateTime.now(),
        );
      }

      // Log request
      if (AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'AI Service Request',
          category: LogCategory.network,
          component: serviceName,
          operation: 'api_request',
          transactionId: requestId,
          context: {'endpoint': endpoint, 'method': method},
        );
      }

      // Prepare request
      final uri = Uri.parse(endpoint);
      final requestHeaders = {
        'Content-Type': 'application/json',
        'User-Agent': 'CustomWareClothes/1.0',
        ...?headers,
      };

      http.Response response;
      switch (method.toUpperCase()) {
        case 'GET':
          response = await _httpClient
              .get(uri, headers: requestHeaders)
              .timeout(requestTimeout);
          break;
        case 'POST':
          response = await _httpClient
              .post(uri, headers: requestHeaders, body: jsonEncode(body))
              .timeout(requestTimeout);
          break;
        case 'PUT':
          response = await _httpClient
              .put(uri, headers: requestHeaders, body: jsonEncode(body))
              .timeout(requestTimeout);
          break;
        default:
          throw UnsupportedError('HTTP method $method not supported');
      }

      // Log response
      if (AIServiceConfig.enableDetailedLogging) {
        AppLogger.i(
          'AI Service Response',
          category: LogCategory.network,
          component: serviceName,
          operation: 'api_response',
          transactionId: requestId,
          context: {
            'statusCode': response.statusCode,
            'responseLength': response.body.length,
          },
        );
      }

      // Handle response
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final parsedData = parser != null ? parser(responseData) : null;

        return AIServiceResponse<T>(
          data: parsedData,
          success: true,
          timestamp: DateTime.now(),
          metadata: {
            'statusCode': response.statusCode,
            'requestId': requestId,
            'service': serviceName,
          },
        );
      } else {
        return AIServiceResponse<T>(
          success: false,
          error: 'HTTP ${response.statusCode}: ${response.body}',
          timestamp: DateTime.now(),
          metadata: {
            'statusCode': response.statusCode,
            'requestId': requestId,
            'service': serviceName,
          },
        );
      }
    } on TimeoutException {
      AppLogger.e(
        'AI Service Timeout',
        category: LogCategory.network,
        component: serviceName,
        operation: 'api_timeout',
        transactionId: requestId,
        context: {'endpoint': endpoint, 'timeout': requestTimeout.inSeconds},
      );

      return AIServiceResponse<T>(
        success: false,
        error: 'Request timeout after ${requestTimeout.inSeconds} seconds',
        timestamp: DateTime.now(),
      );
    } on SocketException catch (e) {
      AppLogger.e(
        'AI Service Network Error',
        category: LogCategory.network,
        component: serviceName,
        operation: 'network_error',
        transactionId: requestId,
        context: {'endpoint': endpoint, 'error': e.message},
      );

      return AIServiceResponse<T>(
        success: false,
        error: 'Network error: ${e.message}',
        timestamp: DateTime.now(),
      );
    } catch (e) {
      AppLogger.e(
        'AI Service Unexpected Error',
        category: LogCategory.general,
        component: serviceName,
        operation: 'unexpected_error',
        transactionId: requestId,
        context: {'endpoint': endpoint, 'error': e.toString()},
      );

      return AIServiceResponse<T>(
        success: false,
        error: 'Unexpected error: ${e.toString()}',
        timestamp: DateTime.now(),
      );
    }
  }

  /// Check if we're within rate limits for this service
  Future<bool> _checkRateLimit() async {
    if (!AIServiceConfig.rateLimits.containsKey(serviceName)) {
      return true; // No rate limit configured
    }

    final limit = AIServiceConfig.rateLimits[serviceName]!;
    final cacheKey = '${AIServiceConfig.cacheKeyPrefix}rate_limit_$serviceName';

    final cached = await _cacheService.get(cacheKey);
    if (cached == null) {
      // First request in this time window
      await _cacheService.set(cacheKey, {'count': 1}, Duration(minutes: 1));
      return true;
    }

    final data = cached as Map<String, dynamic>;
    final count = data['count'] as int;

    if (count >= limit) {
      return false; // Rate limit exceeded
    }

    // Increment counter
    await _cacheService.set(cacheKey, {
      'count': count + 1,
    }, Duration(minutes: 1));
    return true;
  }

  /// Get cached response if available
  Future<T?> getCachedResponse<T>(String cacheKey) async {
    if (!AIServiceConfig.enableCaching) return null;

    try {
      final cached = await _cacheService.get(cacheKey);
      return cached as T?;
    } catch (e) {
      AppLogger.w(
        'Cache retrieval failed',
        category: LogCategory.general,
        component: serviceName,
        operation: 'cache_get',
        context: {'cacheKey': cacheKey, 'error': e.toString()},
      );
      return null;
    }
  }

  /// Cache a response
  Future<void> cacheResponse<T>(String cacheKey, T data) async {
    if (!AIServiceConfig.enableCaching) return;

    try {
      await _cacheService.set(cacheKey, data, AIServiceConfig.cacheExpiration);
    } catch (e) {
      AppLogger.w(
        'Cache storage failed',
        category: LogCategory.general,
        component: serviceName,
        operation: 'cache_set',
        context: {'cacheKey': cacheKey, 'error': e.toString()},
      );
    }
  }

  /// Generate a cache key for a request
  String generateCacheKey(String operation, Map<String, dynamic> parameters) {
    final paramString = parameters.entries
        .map((e) => '${e.key}:${e.value}')
        .join('|');
    return '${AIServiceConfig.cacheKeyPrefix}${serviceName}_${operation}_${paramString.hashCode}';
  }

  /// Dispose resources
  void dispose() {
    _httpClient.close();
  }
}

/// Standard response wrapper for all AI services
class AIServiceResponse<T> {
  final T? data;
  final bool success;
  final String? error;
  final Map<String, dynamic>? metadata;
  final DateTime timestamp;

  const AIServiceResponse({
    this.data,
    required this.success,
    this.error,
    this.metadata,
    required this.timestamp,
  });

  /// Create a successful response
  factory AIServiceResponse.success(T data, {Map<String, dynamic>? metadata}) {
    return AIServiceResponse<T>(
      data: data,
      success: true,
      metadata: metadata,
      timestamp: DateTime.now(),
    );
  }

  /// Create an error response
  factory AIServiceResponse.error(
    String error, {
    Map<String, dynamic>? metadata,
  }) {
    return AIServiceResponse<T>(
      success: false,
      error: error,
      metadata: metadata,
      timestamp: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'AIServiceResponse{success: $success, error: $error, hasData: ${data != null}}';
  }
}
