# Implementation Plan

- [x] 1. Create URL parameter analysis utilities

  - Create utility class for parsing and analyzing URL parameters
  - Implement functions to distinguish OAuth from password reset parameters
  - Add parameter type detection logic
  - _Requirements: 3.1, 3.2, 3.3_

- [x] 1.1 Write property test for OAuth parameter classification

  - **Property 3: OAuth parameter classification**
  - **Validates: Requirements 3.2**

- [x] 1.2 Write property test for password reset priority

  - **Property 4: Password reset priority over OAuth**
  - **Validates: Requirements 2.4, 3.3**

- [x] 2. Update main.dart routing logic

  - Replace current parameter detection with enhanced logic
  - Implement priority-based route determination
  - Add proper error handling for malformed URLs
  - _Requirements: 1.1, 1.2, 2.1, 2.2, 3.4, 3.5_

- [x] 2.1 Write property test for OAuth callback routing

  - **Property 1: OAuth callbacks avoid password reset redirect**
  - **Validates: Requirements 1.2, 1.3, 1.4**

- [x] 2.2 Write property test for password reset type parameter

  - **Property 2: Password reset type parameter triggers correct redirect**
  - **Validates: Requirements 2.2, 2.4**

- [x] 2.3 Write property test for default routing

  - **Property 5: Default routing for normal URLs**
  - **Validates: Requirements 3.4, 3.5**

- [x] 3. Test OAuth flow integration

  - Verify Google OAuth sign-in stays on landing page
  - Test that legitimate password reset links still work
  - Validate error handling for edge cases
  - _Requirements: 1.1, 1.5, 2.1, 2.5_

- [x] 3.1 Write property test for password reset token validation

  - **Property 6: Password reset token validation**
  - **Validates: Requirements 2.1, 2.3, 2.5**

- [x] 3.2 Write unit tests for URL parameter utilities

  - Test parameter parsing functions
  - Test route determination logic
  - Test error handling for malformed URLs
  - _Requirements: 3.1, 3.4, 3.5_

- [x] 4. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.
