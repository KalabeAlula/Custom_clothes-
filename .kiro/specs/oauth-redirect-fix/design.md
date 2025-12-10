# OAuth Redirect Fix Design Document

## Overview

This design addresses the bug where Google OAuth sign-in incorrectly redirects users to the password reset page. The issue stems from ambiguous URL parameter detection logic that cannot distinguish between OAuth callback parameters and password reset parameters. The solution involves implementing more precise parameter detection and routing logic.

## Architecture

The fix will be implemented in the main application routing logic with the following components:

- **URL Parameter Analyzer**: Enhanced logic to distinguish OAuth from password reset parameters
- **Route Determiner**: Improved decision logic for initial route selection
- **Parameter Type Detector**: Utility functions to identify parameter types

## Components and Interfaces

### Enhanced Main App Routing

The `main.dart` file will be updated with improved parameter detection:

```dart
class URLParameterAnalyzer {
  static RouteType analyzeParameters();
  static bool isPasswordResetFlow();
  static bool isOAuthCallback();
  static bool hasValidResetToken();
}

enum RouteType {
  passwordReset,
  oauthCallback,
  normal
}
```

### Parameter Detection Logic

The detection will follow this priority order:

1. **Password Reset Detection**: Look for `type=recovery` parameter (Supabase standard)
2. **OAuth Callback Detection**: Identify OAuth parameters without reset indicators
3. **Default Routing**: Fall back to landing page for normal navigation

## Data Models

### URL Parameter Types

```dart
class URLParameters {
  final String? type;           // 'recovery' for password reset
  final String? accessToken;   // Present in both OAuth and reset
  final String? code;          // Present in both OAuth and reset
  final String? fragment;      // URL fragment content
  final Map<String, String> queryParams;
  final Map<String, String> fragmentParams;
}
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

Property 1: OAuth callbacks avoid password reset redirect
_For any_ URL containing OAuth callback parameters without `type=recovery`, the system should not redirect to the password reset page
**Validates: Requirements 1.2, 1.3, 1.4**

Property 2: Password reset type parameter triggers correct redirect
_For any_ URL containing `type=recovery` parameter, the system should redirect to the password reset page regardless of other parameters present
**Validates: Requirements 2.2, 2.4**

Property 3: OAuth parameter classification
_For any_ URL containing OAuth parameters (`access_token`, `code`) without `type=recovery`, the system should classify them as OAuth callbacks and route to landing page
**Validates: Requirements 3.2**

Property 4: Password reset priority over OAuth
_For any_ URL containing both OAuth parameters and `type=recovery`, the system should prioritize password reset flow and redirect to reset password page
**Validates: Requirements 2.4, 3.3**

Property 5: Default routing for normal URLs
_For any_ URL without special OAuth or password reset parameters, the system should default to the landing page route
**Validates: Requirements 3.4, 3.5**

Property 6: Password reset token validation
_For any_ URL with password reset specific parameters and `type=recovery`, the system should redirect to password reset page for proper token validation
**Validates: Requirements 2.1, 2.3, 2.5**

## Error Handling

The system will handle various error scenarios:

- **Malformed URLs**: Gracefully default to landing page
- **Invalid tokens**: Allow password reset page to handle validation
- **Missing parameters**: Default to normal routing behavior
- **Conflicting parameters**: Use priority-based resolution

## Testing Strategy

### Unit Testing

Unit tests will cover:

- URL parameter parsing functions
- Route determination logic
- Edge cases with malformed URLs
- Parameter type classification

### Property-Based Testing

Property-based tests will use **fast-check** (JavaScript/TypeScript) library to verify:

- URL parameter detection across various input formats
- Route determination consistency
- Error handling robustness

Each property-based test will run a minimum of 100 iterations to ensure comprehensive coverage. Tests will be tagged with comments referencing the specific correctness property from this design document using the format: **Feature: oauth-redirect-fix, Property {number}: {property_text}**

### Integration Testing

Integration tests will verify:

- End-to-end OAuth flow routing
- Password reset flow routing
- Browser navigation behavior

## Implementation Details

### URL Parameter Analysis

The enhanced parameter detection will:

1. Parse both query parameters and URL fragments
2. Check for `type=recovery` as the primary password reset indicator
3. Identify OAuth-specific parameter patterns
4. Apply priority-based routing decisions

### Route Determination Algorithm

```dart
String determineInitialRoute() {
  final params = parseURLParameters();

  // Priority 1: Password reset flow
  if (params.type == 'recovery') {
    return '/reset-password';
  }

  // Priority 2: OAuth callback (no type=recovery)
  if (isOAuthCallback(params)) {
    return '/'; // Landing page
  }

  // Priority 3: Explicit reset-password path
  if (Uri.base.path.contains('/reset-password')) {
    return '/reset-password';
  }

  // Default: Landing page
  return '/';
}
```

### Backward Compatibility

The fix will maintain backward compatibility with:

- Existing password reset email links
- Current OAuth configuration
- Manual navigation to reset password page
