# Design Document: OAuth Loading Screen

## Overview

This feature enhances the Google OAuth sign-in flow by displaying a loading screen immediately when OAuth callback parameters are detected. This prevents users from seeing a black screen and hides sensitive access tokens from the browser URL bar during authentication processing.

The solution modifies the existing OAuth callback handling in `main.dart` to ensure the loading screen is displayed before any OAuth processing begins, and initiates URL cleanup as early as possible to minimize token exposure.

## Architecture

```mermaid
sequenceDiagram
    participant User
    participant Browser
    participant MyApp
    participant OAuthProcessor
    participant UrlCleaner
    participant Supabase

    User->>Browser: Complete Google Sign-In
    Browser->>MyApp: Redirect with OAuth params
    MyApp->>MyApp: Detect OAuth callback (shouldProcessOnStart)
    MyApp->>MyApp: Set _isProcessingOAuth = true
    MyApp->>MyApp: Render Loading Screen
    MyApp->>UrlCleaner: Clean URL (remove tokens)
    MyApp->>OAuthProcessor: processCallback()
    OAuthProcessor->>Supabase: Exchange code/token
    Supabase-->>OAuthProcessor: Session established
    OAuthProcessor-->>MyApp: Success/Failure
    MyApp->>MyApp: Set _isProcessingOAuth = false
    MyApp->>MyApp: Navigate to Landing Page
```

## Components and Interfaces

### 1. Enhanced MyApp Widget (`lib/main.dart`)

The `_MyAppState` class will be enhanced to:

- Detect OAuth callbacks synchronously in `initState` before first build
- Set loading state immediately upon OAuth detection
- Initiate URL cleanup early in the process
- Handle OAuth processing errors gracefully

```dart
class _MyAppState extends ConsumerState<MyApp> {
  bool _isProcessingOAuth = false;
  String? _oauthError;

  @override
  void initState() {
    super.initState();
    // Synchronously check for OAuth callback before first build
    if (OAuthCallbackProcessor.shouldProcessOnStart()) {
      _isProcessingOAuth = true;
      // Schedule async processing after first frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleOAuthCallback();
      });
    }
  }
  // ...
}
```

### 2. OAuth Loading Screen Widget

A dedicated widget for the OAuth loading screen that provides:

- Centered spinner with branding colors
- "Signing you in..." message
- Error state display when OAuth fails

```dart
class OAuthLoadingScreen extends StatelessWidget {
  final String? errorMessage;

  Widget build(BuildContext context) {
    // Returns loading UI or error UI based on errorMessage
  }
}
```

### 3. Enhanced URL Cleanup

The `UrlCleaner` class will be called earlier in the OAuth flow to minimize token exposure time.

## Data Models

### OAuthProcessingState

```dart
enum OAuthProcessingStatus {
  idle,
  detecting,
  processing,
  cleaningUrl,
  complete,
  error,
}

class OAuthProcessingState {
  final OAuthProcessingStatus status;
  final String? errorMessage;
  final DateTime? startTime;

  bool get isLoading => status == OAuthProcessingStatus.detecting ||
                        status == OAuthProcessingStatus.processing ||
                        status == OAuthProcessingStatus.cleaningUrl;
}
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: OAuth detection triggers loading state

_For any_ URL containing OAuth callback parameters (access_token, code, or refresh_token), when the application starts, the loading state SHALL be set to true before the first frame renders.
**Validates: Requirements 1.1, 1.2**

### Property 2: URL cleanup removes sensitive parameters

_For any_ URL containing OAuth parameters (access_token, refresh_token, code), after URL cleanup completes, the resulting URL SHALL NOT contain any of these sensitive parameters.
**Validates: Requirements 2.1, 2.3**

### Property 3: URL cleanup failure continues authentication

_For any_ URL cleanup operation that fails, the OAuth authentication process SHALL continue without blocking, and the error SHALL be logged.
**Validates: Requirements 2.4**

### Property 4: Loading persists during processing

_For any_ OAuth processing operation that takes longer than 0ms, the loading state SHALL remain true until processing completes or fails.
**Validates: Requirements 3.4**

### Property 5: Non-OAuth URLs don't trigger loading

_For any_ URL that does not contain OAuth callback parameters AND does not contain password reset parameters, the loading state SHALL remain false.
**Validates: Requirements 4.1, 4.2**

### Property 6: OAuth failure shows error state

_For any_ OAuth processing operation that fails, the system SHALL display an error message instead of a black screen or the loading spinner.
**Validates: Requirements 1.5**

### Property 7: Multiple callbacks handled idempotently

_For any_ sequence of OAuth callback detections, only one loading screen SHALL be displayed, and subsequent detections SHALL be ignored while processing is in progress.
**Validates: Requirements 4.5**

## Error Handling

### OAuth Processing Errors

- Network failures during token exchange: Display retry option
- Invalid/expired tokens: Display error message with login link
- Supabase authentication errors: Log error, display user-friendly message

### URL Cleanup Errors

- Browser API failures: Log error, continue with authentication
- Permission errors: Log warning, continue with authentication

### State Management Errors

- Widget unmounted during processing: Check `mounted` before setState
- Multiple simultaneous callbacks: Use processing flag to prevent duplicates

## Testing Strategy

### Property-Based Testing

The project will use the `dart_quickcheck` package for property-based testing to verify correctness properties.

Each property-based test MUST:

- Run a minimum of 100 iterations
- Be tagged with a comment referencing the correctness property
- Use format: `**Feature: oauth-loading-screen, Property {number}: {property_text}**`

### Unit Tests

- Test OAuth parameter detection logic
- Test URL cleanup function
- Test loading state transitions
- Test error state handling

### Integration Tests

- Test complete OAuth flow with loading screen
- Test URL cleanup timing
- Test error recovery scenarios
