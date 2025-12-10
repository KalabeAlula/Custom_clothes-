# Implementation Plan

- [x] 1. Add Google OAuth state management to User_Provider.dart

  - Create `GoogleAuthState` class with isLoading and error fields
  - Create `GoogleAuthNotifier` class extending StateNotifier
  - Implement `signInWithGoogle()` method that calls Supabase OAuth
  - Implement error handling for OAuth failures
  - Create `googleAuthProvider` StateNotifierProvider
  - _Requirements: 1.1, 2.1, 5.1, 5.2_

- [ ]\* 1.1 Write property test for Google user profile data extraction

  - **Property 1: Google user profile data extraction**
  - **Validates: Requirements 1.3, 3.1, 3.2**

- [ ]\* 1.2 Write property test for email verification

  - **Property 3: Email verification for Google users**
  - **Validates: Requirements 1.4**

- [x] 2. Create Google user profile handler

  - Add `createOrUpdateGoogleUser()` method to handle Google OAuth users
  - Extract email and full_name from Supabase User object
  - Set default values for phone (empty string) and address (empty string)
  - Set role to "customer" and createdAt to current timestamp
  - Check if user profile exists, create if new, update lastLogin if existing
  - Integrate with existing userViewModelProvider
  - _Requirements: 1.2, 1.3, 2.2, 2.3, 3.1, 3.2, 3.3, 3.4, 3.5_

- [ ]\* 2.1 Write property test for new Google user account creation

  - **Property 2: New Google user account creation**
  - **Validates: Requirements 1.2**

- [ ]\* 2.2 Write property test for default field values

  - **Property 7: Default field values for Google users**
  - **Validates: Requirements 3.3, 3.4, 3.5**

- [ ]\* 2.3 Write property test for last login timestamp update

  - **Property 5: Last login timestamp update**
  - **Validates: Requirements 2.3**

- [x] 3. Create reusable GoogleAuthButton widget

  - Create new file `lib/widgets/auth/google_auth_button.dart`
  - Implement button with Google branding (logo and colors)
  - Accept `label` parameter for "Sign in with Google" or "Sign up with Google"
  - Connect to googleAuthProvider for state management
  - Show loading indicator when isLoading is true
  - Disable button during loading to prevent duplicate requests
  - Display error message if error exists
  - Call `signInWithGoogle()` on button press
  - _Requirements: 1.1, 2.1, 5.1, 5.2, 5.3_

- [ ]\* 3.1 Write unit tests for GoogleAuthButton widget

  - Test button renders with correct label
  - Test button triggers OAuth flow on click
  - Test button shows loading state
  - Test button is disabled during loading
  - Test error message display

- [x] 4. Integrate GoogleAuthButton into LoginWeb.dart

  - Import GoogleAuthButton widget
  - Add button below the email/password login button
  - Add "OR" divider between login methods
  - Use label "Sign in with Google"
  - Handle successful authentication by navigating to home
  - _Requirements: 2.1, 2.4_

- [x] 5. Integrate GoogleAuthButton into Signup.dart

  - Import GoogleAuthButton widget
  - Add button below the registration form submit button
  - Add "OR" divider between registration methods
  - Use label "Sign up with Google"
  - Handle successful authentication by navigating to home
  - _Requirements: 1.1, 1.5_

- [ ]\* 5.1 Write property test for auth state provider integration

  - **Property 8: Auth state provider integration**
  - **Validates: Requirements 4.1**

- [ ]\* 5.2 Write property test for current user provider integration

  - **Property 9: Current user provider integration**
  - **Validates: Requirements 4.2**

- [x] 6. Add OAuth callback handling

  - Verify that authStateProvider automatically detects OAuth callback
  - Ensure currentUserProvider fetches user profile after OAuth success
  - Test that navigation to home page occurs after successful authentication
  - _Requirements: 1.5, 2.4, 4.1, 4.2_

- [ ]\* 6.1 Write property test for user profile structure consistency

  - **Property 10: User profile structure consistency**
  - **Validates: Requirements 4.3**

- [ ]\* 6.2 Write property test for error handling consistency

  - **Property 11: Error handling consistency**
  - **Validates: Requirements 4.4**

- [x] 7. Implement comprehensive error handling

  - Add error type enum for different OAuth failure scenarios
  - Map Supabase OAuth errors to user-friendly messages
  - Handle user cancellation gracefully
  - Handle network errors with retry suggestion
  - Handle duplicate email scenario
  - Ensure error messages are consistent with existing auth errors
  - _Requirements: 2.5, 4.4, 5.3_

- [ ]\* 7.1 Write property test for OAuth error message display

  - **Property 6: OAuth error message display**
  - **Validates: Requirements 2.5, 5.3**

- [x] 8. Add logout session cleanup

  - Verify existing logout provider clears Google OAuth session
  - Test that authStateProvider updates to null after logout
  - Ensure Supabase session is completely cleared
  - _Requirements: 4.5_

- [ ]\* 8.1 Write property test for session cleanup on logout

  - **Property 12: Session cleanup on logout**
  - **Validates: Requirements 4.5**

- [ ]\* 8.2 Write property test for existing user session creation

  - **Property 4: Existing user session creation**
  - **Validates: Requirements 2.2**

- [x] 9. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [x] 10. Update documentation

  - Add Google Sign-In setup instructions to README
  - Document Supabase OAuth configuration steps
  - Add troubleshooting guide for common OAuth issues
  - Document the Google Cloud Console setup requirements
  - _Requirements: 6.1, 6.2_

- [x] 11. Fix OAuth freezing issue and add debugging

  - Add detailed logging to GoogleAuthNotifier.signInWithGoogle() method
  - Implement proper error handling for OAuth configuration issues
  - Add browser console debugging instructions
  - Test and verify OAuth flow works with correct redirect URI configuration
  - Add fallback error messages for common OAuth issues
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_
