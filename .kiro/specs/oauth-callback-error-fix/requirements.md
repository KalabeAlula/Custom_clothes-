# Requirements Document

## Introduction

The application has a critical bug where Google OAuth sign-in causes a JavaScript error and incorrectly redirects users to the password reset page instead of completing the authentication flow properly. This occurs after successful OAuth authentication when the user is redirected back to the application with OAuth callback parameters.

## Glossary

- **OAuth Callback**: The redirect URL that contains authentication tokens after successful OAuth sign-in from Google
- **JavaScript Error**: Runtime error in the compiled Flutter web application causing authentication flow to fail
- **Authentication State**: The current login status and user session managed by Supabase
- **URL Parameter Detection**: Logic that analyzes URL parameters to determine appropriate routing
- **Auth State Provider**: Riverpod provider that manages authentication state changes

## Requirements

### Requirement 1

**User Story:** As a user completing Google OAuth sign-in, I want the authentication flow to complete successfully without JavaScript errors, so that I can access the application as an authenticated user.

#### Acceptance Criteria

1. WHEN a user returns from Google OAuth with callback parameters THEN the system SHALL process the authentication without JavaScript errors
2. WHEN OAuth callback parameters are present in the URL THEN the system SHALL complete the authentication flow successfully
3. WHEN authentication completes successfully THEN the system SHALL update the user's authentication state
4. WHEN JavaScript errors occur during OAuth callback THEN the system SHALL handle them gracefully without breaking the flow
5. WHEN OAuth authentication fails THEN the system SHALL provide clear error messages to the user

### Requirement 2

**User Story:** As a user completing Google OAuth sign-in, I want to remain on the landing page after successful authentication, so that I can continue using the application without being redirected to irrelevant pages.

#### Acceptance Criteria

1. WHEN OAuth authentication completes successfully THEN the system SHALL keep the user on the landing page
2. WHEN OAuth callback parameters are detected THEN the system SHALL NOT redirect to the password reset page
3. WHEN the URL contains OAuth `code` parameter without `type=recovery` THEN the system SHALL treat it as OAuth callback
4. WHEN authentication state changes to signed-in THEN the system SHALL remain on the current page
5. WHEN OAuth flow completes THEN the system SHALL clean up URL parameters appropriately

### Requirement 3

**User Story:** As a user with a legitimate password reset link, I want to be properly redirected to the password reset page, so that I can reset my password without interference from OAuth logic.

#### Acceptance Criteria

1. WHEN a user clicks a password reset email link THEN the system SHALL redirect to the password reset page
2. WHEN the URL contains `type=recovery` parameter THEN the system SHALL prioritize password reset flow over OAuth detection
3. WHEN password reset parameters are present with `type=recovery` THEN the system SHALL ignore any OAuth-like parameters
4. WHEN invalid password reset tokens are present THEN the system SHALL still show the password reset page for proper error handling
5. WHEN both OAuth and password reset indicators are present THEN the system SHALL prioritize password reset flow

### Requirement 4

**User Story:** As a developer, I want robust error handling for OAuth callback processing, so that authentication failures don't break the application or cause JavaScript errors.

#### Acceptance Criteria

1. WHEN OAuth callback processing encounters errors THEN the system SHALL handle them gracefully without crashing
2. WHEN JavaScript errors occur during authentication THEN the system SHALL log them appropriately and continue functioning
3. WHEN Supabase authentication fails THEN the system SHALL provide meaningful error messages
4. WHEN URL parameter parsing fails THEN the system SHALL default to safe routing behavior
5. WHEN authentication state updates fail THEN the system SHALL maintain application stability
