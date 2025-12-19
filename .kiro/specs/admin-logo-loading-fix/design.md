# Design Document: Admin Logo Loading Fix

## Overview

This design addresses the issue where custom logos are not loading correctly in the admin paid orders view. The fix involves improving the logo finalization process with better error handling, URL validation, fallback mechanisms, and diagnostic logging.

## Architecture

The fix touches several components in the logo processing pipeline:

```
┌─────────────────────────────────────────────────────────────────────┐
│                    Logo Processing Pipeline                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  ┌──────────────────┐    ┌──────────────────┐    ┌───────────────┐  │
│  │  CheckoutSuccess │───▶│ LogoPayment      │───▶│ LogoStorage   │  │
│  │  Page            │    │ Processor        │    │ Service       │  │
│  └──────────────────┘    └──────────────────┘    └───────────────┘  │
│           │                      │                      │            │
│           │                      │                      │            │
│           ▼                      ▼                      ▼            │
│  ┌──────────────────┐    ┌──────────────────┐    ┌───────────────┐  │
│  │  CustomLogoView  │◀───│ URL Validator    │◀───│ Supabase      │  │
│  │  (Database)      │    │ (NEW)            │    │ Storage       │  │
│  └──────────────────┘    └──────────────────┘    └───────────────┘  │
│                                                                      │
│  ┌──────────────────────────────────────────────────────────────┐   │
│  │                    Enhanced Logging                           │   │
│  │  - Operation start/end with context                          │   │
│  │  - Error details with stack traces                           │   │
│  │  - Storage paths and URLs                                    │   │
│  └──────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

## Components and Interfaces

### 1. Enhanced LogoStorageService

Add URL validation and fallback logic:

```dart
class LogoStorageService {
  // Existing methods...

  /// Validates that a URL is accessible
  Future<bool> validateUrl(String url) async {
    try {
      final response = await http.head(Uri.parse(url));
      return response.statusCode == 200;
    } catch (e) {
      AppLogger.warning('URL validation failed', data: {'url': url, 'error': e.toString()});
      return false;
    }
  }

  /// Attempts to resolve a logo URL, checking both temp and final buckets
  Future<String?> resolveLogoUrl(String fileName, String userId, String? orderId) async {
    // Try final bucket first
    final finalUrl = _supabase.storage.from(_finalBucket).getPublicUrl('logos/${userId}_${orderId}_$fileName');
    if (await validateUrl(finalUrl)) return finalUrl;

    // Fallback to temp bucket
    final tempUrl = _supabase.storage.from(_temporaryBucket).getPublicUrl(fileName);
    if (await validateUrl(tempUrl)) return tempUrl;

    return null;
  }
}
```

### 2. Enhanced LogoPaymentProcessor

Add retry logic and better error handling:

```dart
class LogoPaymentProcessor {
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 1);

  Future<CustomLogo?> processLogoAfterPayment({
    required String txRef,
    required String logoId,
    required String userId,
    required String orderId,
    required String paymentMethod,
  }) async {
    AppLogger.info('Logo finalization started', data: {
      'logoId': logoId,
      'userId': userId,
      'orderId': orderId,
      'operation': 'logo_finalization',
    });

    try {
      // ... existing logic with enhanced error handling

      // Validate URL before marking complete
      final isValid = await _logoStorageService.validateUrl(publicUrl);
      if (!isValid) {
        AppLogger.warning('Finalized URL not accessible, using fallback');
        // Use fallback logic
      }

      AppLogger.info('Logo finalization completed', data: {
        'logoId': logoId,
        'orderId': orderId,
        'publicUrl': publicUrl,
        'operation': 'logo_finalization',
        'status': 'success',
      });

      return finalizedLogo;
    } catch (e, stackTrace) {
      AppLogger.error('Logo finalization failed', data: {
        'logoId': logoId,
        'orderId': orderId,
        'operation': 'logo_finalization',
        'status': 'failed',
        'error': e.toString(),
      });
      return null;
    }
  }

  Future<CustomLogo?> _updateDatabaseWithRetry(/* params */) async {
    for (int attempt = 1; attempt <= _maxRetries; attempt++) {
      try {
        return await _customLogoView.finalizeLogoAfterPayment(/* params */);
      } catch (e) {
        if (attempt == _maxRetries) rethrow;
        await Future.delayed(_retryDelay * attempt);
      }
    }
    return null;
  }
}
```

### 3. Enhanced CustomLogoView

Add methods for handling orphaned logos and URL resolution:

```dart
class CustomLogoView {
  // Existing methods...

  /// Gets logo for order, with fallback to user's most recent logo if order_id is null
  Future<CustomLogo?> getLogoForOrderWithFallback(String orderId, String userId) async {
    // Try by order_id first
    var logo = await getLogoForOrder(orderId);
    if (logo != null) return logo;

    // Fallback: find user's most recent paid logo without order_id
    final orphanedLogos = await _supabase
        .from('custom_logos')
        .select()
        .eq('user_id', userId)
        .eq('is_paid', true)
        .isFilter('order_id', null)
        .order('created_at', ascending: false)
        .limit(1);

    if (orphanedLogos.isNotEmpty) {
      return CustomLogo.fromJson(orphanedLogos.first);
    }
    return null;
  }

  /// Associates an orphaned logo with an order
  Future<CustomLogo?> associateLogoWithOrder(String logoId, String orderId) async {
    try {
      final response = await _supabase
          .from('custom_logos')
          .update({'order_id': orderId})
          .eq('id', logoId)
          .select()
          .single();
      return CustomLogo.fromJson(response);
    } catch (e) {
      AppLogger.error('Failed to associate logo with order', data: {
        'logoId': logoId,
        'orderId': orderId,
        'error': e.toString(),
      });
      return null;
    }
  }
}
```

### 4. Enhanced PaidOrderCard Logo Display

Add URL validation and error handling in the UI:

```dart
Widget _buildLogoDetails(BuildContext context) {
  final logo = paidOrder.logo!;

  return FutureBuilder<bool>(
    future: _validateLogoUrl(logo.publicUrl),
    builder: (context, snapshot) {
      final isValid = snapshot.data ?? false;

      if (!isValid && snapshot.connectionState == ConnectionState.done) {
        return _buildLogoErrorState(logo);
      }

      return Row(
        children: [
          // Logo thumbnail with error handling
          GestureDetector(
            onTap: onLogoTap,
            child: Container(
              width: 80,
              height: 80,
              child: Image.network(
                logo.publicUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildLogoErrorPlaceholder();
                },
              ),
            ),
          ),
          // ... rest of logo details
        ],
      );
    },
  );
}

Widget _buildLogoErrorState(CustomLogo logo) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.red[50],
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.red[300]!),
    ),
    child: Row(
      children: [
        Icon(Icons.error_outline, color: Colors.red[500]),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Logo unavailable', style: TextStyle(color: Colors.red[700])),
              Text('File: ${logo.fileName}', style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    ),
  );
}
```

## Data Models

No new models required. Existing `CustomLogo` model is sufficient.

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: Logo Finalization Logging Completeness

_For any_ logo finalization operation (start, complete, or fail), the logging output SHALL include: logo ID, user ID, order ID, operation type, and status (with error details if failed).

**Validates: Requirements 1.1, 4.1, 4.2, 4.3, 4.4**

### Property 2: Storage Fallback Behavior

_For any_ logo where the primary storage URL is inaccessible, the system SHALL attempt to resolve the URL from alternative storage locations (temp bucket if final bucket fails, or vice versa).

**Validates: Requirements 1.2, 2.3**

### Property 3: Database Retry Behavior

_For any_ database update failure during logo finalization, the system SHALL retry the operation at least once before marking the finalization as failed.

**Validates: Requirements 1.3**

### Property 4: URL Validation Before Finalization Complete

_For any_ logo finalization marked as successful, the public_url SHALL have been validated as accessible (HTTP 200 response).

**Validates: Requirements 1.4**

### Property 5: URL Validation and Error Display

_For any_ logo displayed in the admin panel with an invalid or inaccessible URL, the UI SHALL display a clear error indicator instead of a broken image.

**Validates: Requirements 2.1, 2.2**

### Property 6: Order ID Association Integrity

_For any_ logo finalization operation, the resulting database record SHALL have the correct order_id set, and queries for logos by order_id SHALL handle null or mismatched values gracefully without throwing exceptions.

**Validates: Requirements 3.1, 3.2**

## Error Handling

| Error Scenario           | Handling Strategy                                |
| ------------------------ | ------------------------------------------------ |
| Storage transfer fails   | Use existing temp URL as fallback, log warning   |
| Database update fails    | Retry up to 3 times with exponential backoff     |
| URL validation fails     | Log warning, attempt alternative bucket          |
| Logo not found for order | Return null gracefully, check for orphaned logos |
| Network timeout          | Use cached URL if available, show loading state  |

## Testing Strategy

### Unit Tests

- Test URL validation logic with valid and invalid URLs
- Test retry logic with simulated failures
- Test fallback URL resolution
- Test logging output format and content

### Property-Based Tests

Using Flutter's test framework with property-based testing patterns:

1. **Logging completeness test**: Generate random finalization scenarios, verify all required fields are logged
2. **Fallback behavior test**: Generate random URL accessibility scenarios, verify fallback logic is triggered
3. **Retry behavior test**: Generate random failure scenarios, verify retry attempts
4. **URL validation test**: Generate random URLs, verify validation before completion
5. **Error display test**: Generate random invalid URL scenarios, verify error UI is shown
6. **Order ID integrity test**: Generate random finalization scenarios, verify order_id is correctly set

### Integration Tests

- Test full logo finalization flow with Supabase
- Test admin panel logo display with various logo states
- Test error recovery scenarios
