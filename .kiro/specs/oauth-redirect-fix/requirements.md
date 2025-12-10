# Requirements Document

## Introduction

The application currently has a bug where Google OAuth sign-in redirects users to the password reset page instead of keeping them on the landing page. This occurs because the URL parameter detection logic in main.dart incorrectly identifies OAuth callback parameters as password reset parameters.

## Glossary

- **OAuth Callback**: The redirect URL that contains authentication tokens after successful OAuth sign-in
- **Password Reset Flow**: The process where users reset their password via email link
- **URL Fragment**: The part of the URL after the # symbol containing parameters
- **Query Parameters**: URL parameters passed after the ? symbol
- **Main App**: The root Flutter application widget that handles initial routing

## Requirements

### Requirement 1

**User Story:** As a user signing in with Google OAuth, I want to remain on the landing page after successful authentication, so that I can continue browsing without being redirected to an irrelevant password reset page.

#### Acceptance Criteria

1. WHEN a user completes Google OAuth sign-in THEN the system SHALL keep them on the current page or redirect to the landing page
2. WHEN OAuth callback parameters are present in the URL THEN the system SHALL NOT redirect to the password reset page
3. WHEN the URL contains `access_token` from OAuth flow THEN the system SHALL distinguish it from password reset tokens
4. WHEN the URL contains `code` from OAuth flow THEN the system SHALL distinguish it from password reset parameters
5. WHEN legitimate password reset parameters are present THEN the system SHALL still redirect to the password reset page

### Requirement 2

**User Story:** As a user requesting a password reset, I want to be properly redirected to the password reset page when clicking the email link, so that I can successfully reset my password.

#### Acceptance Criteria

1. WHEN a user clicks a password reset email link THEN the system SHALL redirect to the password reset page
2. WHEN the URL contains `type=recovery` parameter THEN the system SHALL redirect to the password reset page
3. WHEN the URL contains password reset specific tokens THEN the system SHALL redirect to the password reset page
4. WHEN password reset parameters are combined with `type=recovery` THEN the system SHALL prioritize password reset flow
5. WHEN invalid or expired password reset tokens are present THEN the system SHALL still redirect to the password reset page for proper error handling

### Requirement 3

**User Story:** As a developer, I want clear separation between OAuth and password reset URL parameter detection, so that the system correctly handles both authentication flows without conflicts.

#### Acceptance Criteria

1. WHEN detecting URL parameters THEN the system SHALL check for `type=recovery` to identify password reset flows
2. WHEN OAuth parameters are present without `type=recovery` THEN the system SHALL treat them as OAuth callbacks
3. WHEN both OAuth and password reset parameters are present THEN the system SHALL prioritize password reset flow
4. WHEN no special parameters are present THEN the system SHALL default to the landing page
5. WHEN URL parameter detection fails THEN the system SHALL gracefully default to the landing page
