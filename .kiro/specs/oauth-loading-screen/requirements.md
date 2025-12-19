# Requirements Document

## Introduction

After Google OAuth sign-in completes, users experience a black screen where access tokens are momentarily visible in the URL before the application fully loads. This creates both a poor user experience and a potential security concern as sensitive authentication tokens are displayed. This feature adds a loading screen that displays immediately after OAuth callback detection to hide tokens and provide visual feedback during the authentication process.

## Glossary

- **OAuth Callback**: The redirect URL containing authentication tokens after successful Google sign-in
- **Access Token**: Sensitive authentication credential returned by Google OAuth that grants access to user resources
- **Loading Screen**: A visual indicator displayed during authentication processing to provide user feedback
- **Token Visibility**: The exposure of sensitive OAuth tokens in the browser URL bar during callback processing
- **Black Screen**: The blank/empty screen state that occurs between OAuth redirect and application rendering
- **OAuth Processing State**: The application state during which OAuth callback parameters are being processed

## Requirements

### Requirement 1

**User Story:** As a user completing Google sign-in, I want to see a loading screen immediately after being redirected back to the application, so that I don't see a black screen or exposed access tokens.

#### Acceptance Criteria

1. WHEN Google OAuth redirects back to the application with callback parameters THEN the system SHALL display a loading screen immediately
2. WHEN OAuth callback parameters are detected in the URL THEN the system SHALL show visual feedback before any other processing
3. WHEN the loading screen is displayed THEN the system SHALL show a spinner and "Signing you in..." message
4. WHEN OAuth processing completes successfully THEN the system SHALL transition smoothly to the landing page
5. WHEN OAuth processing fails THEN the system SHALL display an appropriate error message instead of a black screen

### Requirement 2

**User Story:** As a security-conscious user, I want my OAuth access tokens to be hidden from view as quickly as possible, so that sensitive credentials are not exposed in the browser URL bar.

#### Acceptance Criteria

1. WHEN OAuth callback parameters are detected THEN the system SHALL clean the URL before displaying the main application
2. WHEN the loading screen is shown THEN the system SHALL initiate URL cleanup to remove sensitive tokens
3. WHEN URL cleanup completes THEN the system SHALL have removed access_token, refresh_token, and code parameters
4. WHEN URL cleanup fails THEN the system SHALL log the error and continue with authentication
5. WHEN the user views the browser URL bar during OAuth processing THEN the system SHALL have already initiated token removal

### Requirement 3

**User Story:** As a user, I want the loading screen to provide clear feedback about the authentication progress, so that I know the application is working and not frozen.

#### Acceptance Criteria

1. WHEN the loading screen is displayed THEN the system SHALL show a centered loading indicator
2. WHEN OAuth processing is in progress THEN the system SHALL display a "Signing you in..." message
3. WHEN the loading screen is shown THEN the system SHALL use consistent branding colors
4. WHEN authentication takes longer than expected THEN the system SHALL continue showing the loading indicator
5. WHEN the loading screen transitions to the main app THEN the system SHALL do so without visual glitches

### Requirement 4

**User Story:** As a developer, I want the OAuth loading screen to integrate seamlessly with existing authentication flows, so that other authentication methods continue to work correctly.

#### Acceptance Criteria

1. WHEN password reset flows are initiated THEN the system SHALL NOT show the OAuth loading screen
2. WHEN normal navigation occurs without OAuth parameters THEN the system SHALL NOT show the OAuth loading screen
3. WHEN OAuth loading screen is displayed THEN the system SHALL properly detect OAuth callback completion
4. WHEN OAuth processing state changes THEN the system SHALL update the UI accordingly
5. WHEN multiple OAuth callbacks are detected THEN the system SHALL handle them without duplicate loading screens
