# Implementation Plan

- [-] 1. Enhance OAuth detection and loading state initialization

  - [x] 1.1 Update `_MyAppState.initState()` to synchronously detect OAuth callbacks and set loading state before first build

    - Modify initState to check `OAuthCallbackProcessor.shouldProcessOnStart()` synchronously
    - Set `_isProcessingOAuth = true` immediately if OAuth callback detected
    - Use `WidgetsBinding.instance.addPostFrameCallback` for async processing
    - _Requirements: 1.1, 1.2_

  - [ ]\* 1.2 Write property test for OAuth detection triggers loading state
    - **Property 1: OAuth detection triggers loading state**
    - **Validates: Requirements 1.1, 1.2**
  - [ ]\* 1.3 Write property test for non-OAuth URLs don't trigger loading
    - **Property 5: Non-OAuth URLs don't trigger loading**
    - **Validates: Requirements 4.1, 4.2**

- [-] 2. Implement early URL cleanup during OAuth processing

  - [x] 2.1 Move URL cleanup to occur immediately after OAuth detection, before processing

    - Call `UrlCleaner.replaceUrl('/')` early in `_handleOAuthCallback()`
    - Ensure cleanup happens before OAuth token exchange
    - Wrap cleanup in try-catch to prevent blocking on failure
    - _Requirements: 2.1, 2.2, 2.3_

  - [ ]\* 2.2 Write property test for URL cleanup removes sensitive parameters
    - **Property 2: URL cleanup removes sensitive parameters**
    - **Validates: Requirements 2.1, 2.3**
  - [ ]\* 2.3 Write property test for URL cleanup failure continues authentication
    - **Property 3: URL cleanup failure continues authentication**
    - **Validates: Requirements 2.4**

- [x] 3. Enhance OAuth loading screen UI

  - [x] 3.1 Update the OAuth loading screen in `build()` method with improved styling

    - Ensure centered spinner with app branding colors (red[200])
    - Display "Signing you in..." message
    - Add smooth fade transition when loading completes
    - _Requirements: 3.1, 3.2, 3.3_

  - [ ]\* 3.4 Write property test for loading persists during processing
    - **Property 4: Loading persists during processing**
    - **Validates: Requirements 3.4**

- [x] 4. Implement error state handling for OAuth failures

  - [x] 4.1 Add error state to `_MyAppState` and display error UI when OAuth fails

    - Add `_oauthError` field to track error messages
    - Update loading screen to show error message when `_oauthError` is not null
    - Provide "Try Again" button that redirects to login
    - _Requirements: 1.5, 3.5_

  - [ ]\* 4.2 Write property test for OAuth failure shows error state
    - **Property 6: OAuth failure shows error state**
    - **Validates: Requirements 1.5**

- [x] 5. Add idempotency protection for multiple OAuth callbacks

  - [x] 5.1 Ensure multiple OAuth callback detections are handled without duplicate loading screens

    - Check `_isProcessingOAuth` flag before starting new processing
    - Log warning if duplicate callback detected
    - Return early if already processing
    - _Requirements: 4.3, 4.4, 4.5_

  - [ ]\* 5.2 Write property test for multiple callbacks handled idempotently
    - **Property 7: Multiple callbacks handled idempotently**
    - **Validates: Requirements 4.5**

- [x] 6. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.
