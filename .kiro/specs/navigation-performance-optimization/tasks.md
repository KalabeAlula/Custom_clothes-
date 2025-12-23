# Implementation Plan: Navigation Performance Optimization

## Overview

This implementation plan migrates the Custom Ware Clothes app from Navigator 1.0 to go_router with ShellRoute for persistent navigation, adds AutomaticKeepAliveClientMixin to heavy pages, and ensures consistent use of CachedNetworkImage for lazy loading.

## Tasks

- [x] 1. Add go_router dependency and create router configuration

  - [x] 1.1 Add go_router package to pubspec.yaml

    - Add `go_router: ^14.0.0` to dependencies
    - Run `flutter pub get`
    - _Requirements: 1.1_

  - [x] 1.2 Create route path constants and extra data models

    - Create `lib/router/route_paths.dart` with all route path constants
    - Create `lib/router/route_extras.dart` with CheckoutSuccessExtra and OrderDetailsExtra classes
    - _Requirements: 1.4, 5.2, 5.5_

  - [x] 1.3 Create the main GoRouter configuration

    - Create `lib/router/app_router.dart` with GoRouter setup
    - Define all routes matching current Route.dart paths
    - Configure redirect logic for invalid routes
    - _Requirements: 1.1, 1.2, 1.5, 5.2_

  - [ ]\* 1.4 Write property test for route configuration completeness
    - **Property 1: Route Configuration Completeness**
    - **Validates: Requirements 1.1, 5.2**

- [x] 2. Implement NavigationShell with ShellRoute

  - [x] 2.1 Create NavigationShell widget

    - Create `lib/widgets/navigation/navigation_shell.dart`
    - Implement responsive layout detection (mobile < 600px)
    - Integrate existing MobileBottomNavBar for mobile
    - Integrate existing web navigation for desktop
    - _Requirements: 2.1, 2.4, 6.1_

  - [x] 2.2 Configure ShellRoute in GoRouter

    - Update `app_router.dart` to use ShellRoute with NavigationShell
    - Define child routes for Home, Products, Cart, Profile, Contact, About, Admin
    - _Requirements: 2.1, 2.2_

  - [x] 2.3 Implement route-based navigation index calculation

    - Add method to determine selected nav index from current route
    - Add method to navigate to route when nav item tapped
    - _Requirements: 6.2, 6.3_

  - [ ]\* 2.4 Write property test for shell rebuild prevention

    - **Property 4: Shell Rebuild Prevention**
    - **Validates: Requirements 2.2, 6.3**

  - [ ]\* 2.5 Write property test for responsive layout adaptation
    - **Property 6: Responsive Layout Adaptation**
    - **Validates: Requirements 2.4, 2.5, 6.1**

- [x] 3. Configure authentication routes outside ShellRoute

  - [x] 3.1 Define auth routes at top level of GoRouter

    - Add /login, /register, /forgot-password, /reset-password routes
    - Ensure these routes do NOT use NavigationShell
    - _Requirements: 7.1, 7.2_

  - [x] 3.2 Implement authentication redirect logic

    - Add redirect guard for protected routes
    - Redirect to login if not authenticated
    - Preserve intended destination for post-login redirect
    - _Requirements: 5.4, 7.3_

  - [ ]\* 3.3 Write property test for auth routes shell exclusion

    - **Property 12: Auth Routes Shell Exclusion**
    - **Validates: Requirements 7.1, 7.2, 7.3**

  - [ ]\* 3.4 Write property test for authentication redirect
    - **Property 9: Authentication Route Redirect**
    - **Validates: Requirements 5.4**

- [x] 4. Checkpoint - Verify router configuration

  - Ensure all tests pass, ask the user if questions arise.

- [x] 5. Implement KeepAlivePage wrapper and apply to heavy pages

  - [x] 5.1 Create KeepAlivePage wrapper widget

    - Create `lib/widgets/shared/keep_alive_page.dart`
    - Implement AutomaticKeepAliveClientMixin
    - _Requirements: 3.4_

  - [x] 5.2 Apply KeepAlivePage to LandingPageWeb

    - Wrap LandingPageWeb content with KeepAlivePage
    - Ensure scroll position is preserved
    - _Requirements: 3.2_

  - [x] 5.3 Apply KeepAlivePage to CustomizableProductPage

    - Wrap CustomizableProductPage content with KeepAlivePage
    - Ensure product data and scroll position are preserved
    - _Requirements: 3.1_

  - [x] 5.4 Apply KeepAlivePage to ProfilePage

    - Wrap ProfilePage content with KeepAlivePage
    - Ensure user data and tab state are preserved
    - _Requirements: 3.3_

  - [ ]\* 5.5 Write property test for state preservation across navigation
    - **Property 5: State Preservation Across Navigation**
    - **Validates: Requirements 2.3, 3.1, 3.2, 3.3**

- [x] 6. Create NavigationHelper for backward compatibility

  - [x] 6.1 Create NavigationHelper class

    - Create `lib/utils/navigation_helper.dart`
    - Implement goTo, replaceTo, goBack methods wrapping go_router
    - Implement goToCheckoutSuccess with typed parameters
    - _Requirements: 5.1, 5.3, 5.5_

  - [ ]\* 6.2 Write property test for route parameter passing
    - **Property 7: Route Parameter Passing**
    - **Validates: Requirements 1.4, 5.3**

- [x] 7. Integrate GoRouter into main.dart

  - [x] 7.1 Update main.dart to use GoRouter

    - Replace MaterialApp with MaterialApp.router
    - Configure routerConfig with AppRouter
    - Maintain OAuth callback handling
    - _Requirements: 1.2, 1.3_

  - [x] 7.2 Handle initial route determination with URL parameters

    - Integrate existing URL parameter analysis
    - Configure GoRouter initial location based on URL
    - _Requirements: 1.2_

  - [ ]\* 7.3 Write property test for initial route determination

    - **Property 2: Initial Route Determination**
    - **Validates: Requirements 1.2**

  - [ ]\* 7.4 Write property test for invalid route fallback
    - **Property 3: Invalid Route Fallback**
    - **Validates: Requirements 1.5**

- [x] 8. Checkpoint - Verify main integration

  - Ensure all tests pass, ask the user if questions arise.

- [x] 9. Update existing navigation calls throughout the app

  - [x] 9.1 Update navigation calls in auth widgets

    - Update LoginWeb.dart, Signup.dart, ForgotPassword.dart, ResetPassword.dart
    - Replace Navigator.pushNamed with NavigationHelper or context.go
    - _Requirements: 5.1_

  - [x] 9.2 Update navigation calls in checkout flow

    - Update CheckoutPage.dart, CheckoutSuccessPage.dart
    - Use NavigationHelper.goToCheckoutSuccess for success navigation
    - _Requirements: 5.1, 5.5_

  - [x] 9.3 Update navigation calls in profile and order pages

    - Update ProfilePage.dart, OrderDetailsPage.dart, PaidTransactionsPage.dart
    - Replace Navigator calls with go_router equivalents
    - _Requirements: 5.1_

  - [x] 9.4 Update navigation calls in landing and product pages

    - Update LandingPageWeb.dart, CustomizableProductPage.dart
    - Replace Navigator calls with go_router equivalents
    - _Requirements: 5.1_

  - [x] 9.5 Update navigation calls in admin pages
    - Update AdminPage.dart and related admin widgets
    - Replace Navigator calls with go_router equivalents
    - _Requirements: 5.1_

- [x] 10. Implement sub-page navigation visibility control

  - [x] 10.1 Add logic to hide bottom nav for sub-pages

    - Update NavigationShell to detect sub-page routes
    - Hide bottom navigation for order-details, payment-history, checkout-success
    - _Requirements: 6.5_

  - [ ]\* 10.2 Write property test for sub-page navigation visibility
    - **Property 11: Sub-Page Navigation Visibility**
    - **Validates: Requirements 6.5**

- [x] 11. Verify and optimize image loading

  - [x] 11.1 Audit image loading across the app

    - Review all network image usages
    - Ensure CachedNetworkImage is used consistently
    - _Requirements: 4.1, 4.2, 4.3_

  - [ ]\* 11.2 Write property test for image cache efficiency
    - **Property 8: Image Cache Efficiency**
    - **Validates: Requirements 4.4**

- [x] 12. Implement active route highlighting

  - [x] 12.1 Update navigation bar to highlight active route

    - Ensure MobileBottomNavBar highlights based on current route
    - Ensure web navigation highlights based on current route
    - _Requirements: 6.2_

  - [ ]\* 12.2 Write property test for active route highlighting
    - **Property 10: Active Route Highlighting**
    - **Validates: Requirements 6.2**

- [x] 13. Remove old routing code

  - [x] 13.1 Remove or deprecate Route.dart
    - Mark old Routes class as deprecated
    - Remove unused route generation code
    - Update any remaining references
    - _Requirements: 1.1_

- [ ] 14. Final checkpoint - Full integration testing
  - Ensure all tests pass, ask the user if questions arise.
  - Verify navigation works correctly on web and mobile
  - Verify state preservation across navigation
  - Verify OAuth and password reset flows still work

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- Property tests validate universal correctness properties
- Unit tests validate specific examples and edge cases
- The migration maintains backward compatibility with existing navigation patterns
- OAuth callback handling in main.dart must be preserved during integration
