# Implementation Plan: Admin Logo Loading Fix

## Overview

This implementation fixes the custom logo loading issue in admin paid orders by enhancing the logo finalization process with better error handling, URL validation, fallback mechanisms, and diagnostic logging.

## Tasks

- [ ] 1. Enhance LogoStorageService with URL validation

  - [ ] 1.1 Add `validateUrl` method to check URL accessibility

    - Use HTTP HEAD request to verify URL returns 200
    - Log validation failures with URL and error details
    - _Requirements: 1.4, 2.1_

  - [ ] 1.2 Add `resolveLogoUrl` method for fallback URL resolution

    - Check final bucket first, then temp bucket
    - Return first accessible URL or null
    - _Requirements: 1.2, 2.3_

  - [ ]\* 1.3 Write property test for storage fallback behavior
    - **Property 2: Storage Fallback Behavior**
    - **Validates: Requirements 1.2, 2.3**

- [ ] 2. Enhance LogoPaymentProcessor with retry logic

  - [ ] 2.1 Add database update retry mechanism

    - Implement `_updateDatabaseWithRetry` method
    - Retry up to 3 times with exponential backoff
    - Log each retry attempt
    - _Requirements: 1.3_

  - [ ] 2.2 Add URL validation before marking finalization complete

    - Call `validateUrl` on the finalized public_url
    - Use fallback URL if primary validation fails
    - _Requirements: 1.4_

  - [ ] 2.3 Enhance logging throughout finalization process

    - Log operation start with logo ID, user ID, order ID
    - Log storage source and destination paths
    - Log completion status with final URL or error details
    - _Requirements: 1.1, 4.1, 4.2, 4.3, 4.4_

  - [ ]\* 2.4 Write property test for database retry behavior

    - **Property 3: Database Retry Behavior**
    - **Validates: Requirements 1.3**

  - [ ]\* 2.5 Write property test for URL validation before finalization

    - **Property 4: URL Validation Before Finalization Complete**
    - **Validates: Requirements 1.4**

  - [ ]\* 2.6 Write property test for logging completeness
    - **Property 1: Logo Finalization Logging Completeness**
    - **Validates: Requirements 1.1, 4.1, 4.2, 4.3, 4.4**

- [ ] 3. Checkpoint - Ensure core finalization logic tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [ ] 4. Enhance CustomLogoView with fallback queries

  - [ ] 4.1 Add `getLogoForOrderWithFallback` method

    - Try by order_id first
    - Fallback to user's most recent paid logo without order_id
    - _Requirements: 3.2_

  - [ ] 4.2 Add `associateLogoWithOrder` method

    - Update orphaned logo's order_id
    - Log association operation
    - _Requirements: 3.3_

  - [ ]\* 4.3 Write property test for order ID association integrity
    - **Property 6: Order ID Association Integrity**
    - **Validates: Requirements 3.1, 3.2**

- [ ] 5. Update paidOrdersWithLogosProvider to use fallback

  - [ ] 5.1 Modify provider to use `getLogoForOrderWithFallback`
    - Pass both order ID and user ID to fallback method
    - Handle null logos gracefully
    - _Requirements: 3.2_

- [ ] 6. Enhance PaidOrderCard logo display

  - [ ] 6.1 Add URL validation before displaying logo

    - Show loading state while validating
    - Cache validation results
    - _Requirements: 2.1_

  - [ ] 6.2 Add error state UI for invalid logo URLs

    - Display clear error indicator with file name
    - Show "Logo unavailable" message
    - Style with red/warning colors
    - _Requirements: 2.2_

  - [ ]\* 6.3 Write property test for URL validation and error display
    - **Property 5: URL Validation and Error Display**
    - **Validates: Requirements 2.1, 2.2**

- [ ] 7. Checkpoint - Ensure UI tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [ ] 8. Final integration and cleanup

  - [ ] 8.1 Update LogoPreviewDialog error handling

    - Improve error placeholder with more details
    - Add retry button for failed loads
    - _Requirements: 2.2_

  - [ ] 8.2 Add admin tool for manual logo association (optional)
    - Button to associate orphaned logos with orders
    - Only visible when orphaned logos exist
    - _Requirements: 3.3_

- [ ] 9. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional property tests that can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties
- The fix prioritizes reliability over performance - URL validation adds latency but ensures correctness
