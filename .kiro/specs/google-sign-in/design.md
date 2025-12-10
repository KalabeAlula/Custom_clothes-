# Google Sign-In Feature Design

## Overview

This design implements Google OAuth authentication for the Custom Ware Clothes Flutter application using Supabase's built-in OAuth provider support. The implementation adds "Sign in with Google" buttons to both the login and registration pages, handles the OAuth flow, and integrates with the existing Riverpod-based authentication system.

## Architecture

### High-Level Flow

1. User clicks "Sign in with Google" button
2. Application calls Supabase's `signInWithOAuth` method with Google provider
3. Supabase redirects to Google's OAuth consent screen
4. User authenticates with Google and grants permissions
5. Google redirects back to the application with an authorization code
6. Supabase exchanges the code for tokens and creates/updates the user session
7. Application detects the auth state change via `authStateProvider`
8. Application creates or updates the user profile in the database
9. User is redirected to the home page

### Component Integration

```
┌─────────────────┐
│  Login/Signup   │
│     Pages       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ GoogleAuthButton│
│    Widget       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ GoogleAuthNotif │ (New Riverpod Provider)
│     ier         │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Supabase Auth  │
│   OAuth Flow    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ authStateProvid │ (Existing)
│       er        │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ currentUserProv │ (Existing)
│     ider        │
└─────────────────┘
```

## Components and Interfaces

### 1. GoogleAuthButton Widget

A reusable button widget for Google Sign-In that can be used on both login and registration pages.

**Interface:**

```dart
class GoogleAuthButton extends ConsumerWidget {
  final String label; // "Sign in with Google" or "Sign up with Google"
  final VoidCallback? onSuccess;
  final VoidCallback? onError;
}
```

**Responsibilities:**

- Display Google branding and button styling
- Trigger the OAuth flow when clicked
- Show loading state during authentication
- Handle success/error callbacks

### 2. GoogleAuthNotifier (State Management)

A Riverpod StateNotifier to manage the Google authentication flow state.

**Interface:**

```dart
class GoogleAuthState {
  final bool isLoading;
  final String? error;
}

class GoogleAuthNotifier extends StateNotifier<GoogleAuthState> {
  Future<bool> signInWithGoogle();
  Future<void> handleOAuthCallback();
}
```

**Responsibilities:**

- Initiate the Google OAuth flow via Supabase
- Handle OAuth callbacks and token exchange
- Create or update user profiles after successful authentication
- Manage loading and error states
- Integrate with existing authStateProvider

### 3. User Profile Handler

Extension to the existing user profile logic to handle Google sign-in users.

**Interface:**

```dart
class GoogleUserProfileHandler {
  Future<custom.User> createOrUpdateGoogleUser(User supabaseUser);
  custom.User extractUserDataFromGoogle(User supabaseUser);
}
```

**Responsibilities:**

- Extract user data from Google OAuth response
- Create new user profiles for first-time Google users
- Update existing user profiles on subsequent logins
- Set appropriate default values for missing fields

## Data Models

### Existing User Model

The existing `custom.User` model will be used without modifications:

```dart
class User {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String address;
  final DateTime createdAt;
  final String role;
  final DateTime? lastLogin;
}
```

### Google User Metadata Mapping

Google OAuth provides the following data that maps to our User model:

| Google Field | User Model Field | Default if Missing |
| ------------ | ---------------- | ------------------ |
| email        | email            | (required)         |
| name         | fullName         | "Google User"      |
| -            | phone            | "" (empty string)  |
| -            | address          | "" (empty string)  |
| -            | role             | "customer"         |
| -            | createdAt        | DateTime.now()     |

### OAuth State

Supabase handles OAuth state internally. The application will rely on:

- `User` object from Supabase (contains OAuth metadata)
- `Session` object from Supabase (contains access tokens)

##

Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

After reviewing the prework analysis, I've identified several redundant properties that can be consolidated:

- Properties 1.3, 3.1, and 3.2 all relate to extracting user data from Google profiles - these can be combined
- Properties 3.3, 3.4, and 3.5 all relate to setting default values for new Google users - these can be combined
- Properties 2.5 and 5.3 both relate to error message display - these are the same property

**Property 1: Google user profile data extraction**
_For any_ successful Google OAuth response, the system should create a user profile with the email and full_name extracted from the Google profile data
**Validates: Requirements 1.3, 3.1, 3.2**

**Property 2: New Google user account creation**
_For any_ new user authenticating via Google OAuth, the system should create a user account with profile information from Google
**Validates: Requirements 1.2**

**Property 3: Email verification for Google users**
_For any_ user account created via Google OAuth, the email should be marked as verified automatically
**Validates: Requirements 1.4**

**Property 4: Existing user session creation**
_For any_ existing user authenticating via Google OAuth, the system should create a valid session with the user's credentials
**Validates: Requirements 2.2**

**Property 5: Last login timestamp update**
_For any_ successful Google authentication, the system should update the user's lastLogin field to the current timestamp
**Validates: Requirements 2.3**

**Property 6: OAuth error message display**
_For any_ Google OAuth failure, the system should display an error message to the user
**Validates: Requirements 2.5, 5.3**

**Property 7: Default field values for Google users**
_For any_ user profile created via Google sign-in, the system should set phone and address to empty strings, role to "customer", and createdAt to the current time
**Validates: Requirements 3.3, 3.4, 3.5**

**Property 8: Auth state provider integration**
_For any_ successful Google authentication, the authStateProvider should update to reflect the authenticated user
**Validates: Requirements 4.1**

**Property 9: Current user provider integration**
_For any_ successful Google authentication, the currentUserProvider should fetch and provide the correct user profile
**Validates: Requirements 4.2**

**Property 10: User profile structure consistency**
_For any_ user profile created via Google authentication, the profile structure should match the structure of profiles created via email/password authentication
**Validates: Requirements 4.3**

**Property 11: Error handling consistency**
_For any_ Google authentication error, the error handling should follow the same pattern as email/password authentication errors
**Validates: Requirements 4.4**

**Property 12: Session cleanup on logout**
_For any_ user logout action, the system should clear the Google authentication session and the authStateProvider should reflect no authenticated user
**Validates: Requirements 4.5**

## Error Handling

### OAuth Flow Errors

1. **User Cancellation**: When user cancels the Google OAuth consent screen

   - Display: "Sign-in cancelled. Please try again."
   - Action: Return to login/signup page, clear loading state

2. **Network Errors**: When network connection fails during OAuth

   - Display: "Network error. Please check your connection and try again."
   - Action: Clear loading state, allow retry

3. **Invalid OAuth Response**: When Google returns an invalid or malformed response

   - Display: "Authentication failed. Please try again."
   - Action: Log error details, clear loading state

4. **Supabase API Errors**: When Supabase fails to process the OAuth callback
   - Display: "Server error. Please try again later."
   - Action: Log error details, clear loading state

### Profile Creation Errors

1. **Database Write Failure**: When user profile creation fails

   - Display: "Failed to create user profile. Please contact support."
   - Action: Log error, attempt to clean up auth session

2. **Duplicate Email**: When a Google email already exists with email/password auth
   - Display: "An account with this email already exists. Please log in with your password."
   - Action: Clear auth session, redirect to login

### Error State Management

All errors will be managed through the `GoogleAuthState`:

```dart
class GoogleAuthState {
  final bool isLoading;
  final String? error;
  final GoogleAuthErrorType? errorType;
}

enum GoogleAuthErrorType {
  userCancelled,
  networkError,
  invalidResponse,
  serverError,
  profileCreationFailed,
  duplicateEmail,
}
```

## Testing Strategy

### Unit Testing

Unit tests will cover:

1. **GoogleAuthButton Widget**

   - Button renders with correct label
   - Button triggers OAuth flow on click
   - Button shows loading state during authentication
   - Button is disabled during loading

2. **GoogleUserProfileHandler**

   - Correctly extracts email from Google user data
   - Correctly extracts full name from Google user data
   - Sets appropriate default values for missing fields
   - Creates user profile with correct structure

3. **Error Handling**
   - Each error type displays the correct message
   - Error states are properly cleared after resolution

### Property-Based Testing

Property-based tests will verify the correctness properties defined above. We'll use the `test` package with custom generators for:

1. **Google OAuth Response Generator**: Generates valid Google user data with random emails and names
2. **Existing User Generator**: Generates existing user profiles for testing login scenarios
3. **Error Scenario Generator**: Generates various OAuth error conditions

**Testing Framework**: Dart's built-in `test` package with custom property-based testing utilities

**Test Configuration**: Each property test should run a minimum of 100 iterations to ensure coverage across the input space.

**Test Tagging**: Each property-based test must include a comment tag in the format:

```dart
// Feature: google-sign-in, Property X: [property description]
```

### Integration Testing

Integration tests will verify:

1. **End-to-End OAuth Flow**

   - Complete sign-up flow with Google
   - Complete login flow with Google
   - Profile creation and retrieval

2. **State Management Integration**

   - authStateProvider updates correctly
   - currentUserProvider fetches correct data
   - Logout clears all state

3. **UI Integration**
   - Google button appears on login page
   - Google button appears on signup page
   - Loading states display correctly
   - Error messages display correctly

## Implementation Notes

### Supabase Configuration

The Google OAuth provider must be configured in the Supabase dashboard:

1. Enable Google provider in Authentication > Providers
2. Add Google OAuth client ID and secret
3. Configure authorized redirect URIs
4. Set up the OAuth consent screen in Google Cloud Console

### Platform-Specific Considerations

**Web**:

- OAuth flow opens in a popup or redirect
- Callback handled via URL parameters
- No additional configuration needed

**Mobile (Android/iOS)**:

- Requires platform-specific OAuth configuration
- May need deep linking setup for callbacks
- Consider using `google_sign_in` package for native experience (future enhancement)

**Desktop**:

- OAuth flow opens in system browser
- Callback handled via custom URL scheme
- May require additional platform configuration

### Security Considerations

1. **Token Storage**: Supabase handles secure token storage
2. **HTTPS Required**: OAuth callbacks must use HTTPS in production
3. **State Parameter**: Supabase manages CSRF protection via state parameter
4. **Token Refresh**: Supabase automatically handles token refresh
5. **Scope Limitations**: Request only necessary Google scopes (email, profile)

## Dependencies

### New Dependencies Required

```yaml
# No new dependencies required
# Supabase Flutter SDK already includes OAuth support
```

### Existing Dependencies Used

- `supabase_flutter: ^2.8.4` - OAuth authentication
- `flutter_riverpod: ^2.6.1` - State management
- `google_fonts: ^6.2.1` - UI typography

## Future Enhancements

1. **Native Google Sign-In**: Use `google_sign_in` package for better mobile UX
2. **Account Linking**: Allow users to link Google account to existing email/password account
3. **Multiple OAuth Providers**: Add Facebook, Apple, GitHub sign-in options
4. **Profile Completion**: Prompt Google users to complete phone/address after first login
5. **OAuth Scope Management**: Request additional Google scopes for enhanced features
