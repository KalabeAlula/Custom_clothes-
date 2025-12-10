# Password Reset Redesign Design Document

## Overview

This design document outlines the redesign of the password reset functionality to align with the existing authentication patterns in the Custom Ware Clothes Flutter application. The redesign focuses on simplifying the current overly complex implementation while maintaining consistency with the established Google sign-in and manual authentication flows.

## Architecture

The password reset system will follow the same architectural patterns as the existing authentication system:

- **Riverpod State Management**: Using StateNotifier and StateNotifierProvider patterns
- **Form-based UI**: Consistent with login and signup page designs
- **Supabase Integration**: Direct integration with Supabase auth for password reset operations
- **Route-based Navigation**: Clean navigation between forgot password and reset password pages

## Components and Interfaces

### State Management Components

#### ForgotPasswordFormState

```dart
class ForgotPasswordFormState {
  final String email;
  final bool isLoading;
  final String? error;
  final bool isSuccess;
  final int cooldownTime;
}
```

#### ForgotPasswordFormNotifier

```dart
class ForgotPasswordFormNotifier extends StateNotifier<ForgotPasswordFormState> {
  Future<bool> sendResetEmail();
  void setEmail(String email);
  void startCooldown();
}
```

#### ResetPasswordFormState

```dart
class ResetPasswordFormState {
  final String newPassword;
  final String confirmPassword;
  final bool isLoading;
  final String? error;
  final bool isSuccess;
  final bool isTokenValid;
}
```

#### ResetPasswordFormNotifier

```dart
class ResetPasswordFormNotifier extends StateNotifier<ResetPasswordFormState> {
  Future<bool> resetPassword(String token);
  void setNewPassword(String password);
  void setConfirmPassword(String password);
  void validateToken(String token);
}
```

### UI Components

#### ForgotPasswordPage

- Clean, minimal form with email input
- Consistent styling with login/signup pages
- Success state handling
- Cooldown timer for rate limiting
- Navigation back to login

#### ResetPasswordPage

- Token validation on page load
- Password and confirm password fields
- Password strength validation
- Success state with navigation to login
- Error handling for invalid/expired tokens

## Data Models

### URL Token Extraction

```dart
class TokenExtractor {
  static String? extractTokenFromUrl();
  static String? extractEmailFromUrl();
}
```

### Password Validation

```dart
class PasswordValidator {
  static String? validatePassword(String password);
  static String? validatePasswordMatch(String password, String confirm);
}
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

Property 1: Valid email submission triggers Supabase API call
_For any_ valid email address, when submitted through the forgot password form, the system should make a password reset request to Supabase
**Validates: Requirements 1.2**

Property 2: Successful email send updates UI state
_For any_ successful email send operation, the system should display a success message and temporarily disable the submit button
**Validates: Requirements 1.3**

Property 3: Invalid email formats trigger validation errors
_For any_ invalid email format, when submitted through the forgot password form, the system should display appropriate validation errors
**Validates: Requirements 1.4**

Property 4: Reset link navigation extracts token correctly
_For any_ valid password reset URL with token, clicking the link should navigate to the reset password page with the token properly extracted
**Validates: Requirements 2.1**

Property 5: Token validation determines form display
_For any_ token provided to the reset password page, the system should validate the token and display the appropriate UI (form for valid tokens, error for invalid tokens)
**Validates: Requirements 2.2**

Property 6: Password validation enforces strength and matching
_For any_ password and confirmation pair, the system should validate password strength requirements and ensure passwords match
**Validates: Requirements 2.3**

Property 7: Valid password submission updates password via Supabase
_For any_ valid password pair with valid token, submitting the reset form should call Supabase to update the password and display success
**Validates: Requirements 2.4**

Property 8: Successful password update provides login navigation
_For any_ successful password update, the system should provide clear navigation path to the login page
**Validates: Requirements 2.5**

Property 9: Password reset failures provide recovery options
_For any_ password reset failure scenario, the system should provide options to request a new reset link or return to login
**Validates: Requirements 5.3**

## Error Handling

The error handling strategy will align with existing authentication patterns:

### Forgot Password Errors

- **Invalid Email Format**: Client-side validation with immediate feedback
- **Rate Limiting**: Display cooldown timer and user-friendly message
- **Network Errors**: Generic error message with retry option
- **Supabase Errors**: Map specific error codes to user-friendly messages

### Reset Password Errors

- **Invalid/Expired Token**: Clear error message with option to request new reset link
- **Password Validation**: Real-time validation feedback matching signup page patterns
- **Network Errors**: Generic error message with retry option
- **Supabase Errors**: Map specific error codes to user-friendly messages

### Error Display Patterns

- Consistent error styling with existing auth pages
- Error messages positioned below form fields
- Clear error state management in Riverpod providers
- Automatic error clearing when user modifies input

## Testing Strategy

### Unit Testing

- Test state management logic in ForgotPasswordFormNotifier and ResetPasswordFormNotifier
- Test utility functions for token extraction and password validation
- Test error handling scenarios and state transitions
- Test form validation logic

### Property-Based Testing

The testing approach will use the **test** package for Flutter with custom property-based testing utilities. Each property-based test will run a minimum of 100 iterations to ensure comprehensive coverage.

Property-based tests will be implemented for:

- Email validation across various input formats
- Password validation with different strength requirements
- Token extraction from various URL formats
- State transitions in response to different API responses
- Error handling across different failure scenarios

Each property-based test will be tagged with comments explicitly referencing the correctness property from this design document using the format: **Feature: password-reset-redesign, Property {number}: {property_text}**

### Integration Testing

- Test complete forgot password flow from email input to success state
- Test complete reset password flow from token validation to password update
- Test navigation between pages and error recovery flows
- Test Supabase integration with mock responses

## Implementation Notes

### Code Organization

- Follow existing file naming conventions (snake_case for files)
- Use same directory structure as other auth pages
- Maintain consistent import organization
- Follow established Riverpod provider patterns

### Styling Consistency

- Reuse existing `_buildInputDecoration` method pattern
- Use same color scheme (Colors.red[200], Colors.redAccent[100])
- Maintain consistent typography with GoogleFonts.oswald and GoogleFonts.roboto
- Follow same button styling and layout patterns

### State Management

- Use StateNotifier pattern consistent with existing auth providers
- Implement proper error clearing when user modifies input
- Handle loading states consistently with existing patterns
- Maintain proper separation between UI state and business logic

### Navigation

- Use consistent navigation patterns with existing auth flows
- Implement proper route handling for password reset URLs
- Maintain navigation history appropriately
- Provide clear user guidance for next steps

This design ensures the password reset functionality integrates seamlessly with the existing authentication system while providing a clean, maintainable, and user-friendly experience.
