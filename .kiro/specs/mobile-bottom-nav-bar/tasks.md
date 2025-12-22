# Implementation Plan: Mobile Bottom Navigation Bar

## Overview

This plan implements a bottom navigation bar for mobile devices, replacing the existing drawer navigation on screens narrower than 600 pixels. The implementation follows a shell-based architecture with IndexedStack for page state preservation.

## Tasks

- [x] 1. Create navigation data model and provider

  - [x] 1.1 Create NavigationItem model class in `lib/model/navigation_item.dart`

    - Define label, icon, activeIcon, and route properties
    - Create const list of navigation items (Home, Products, Cart, Profile)
    - _Requirements: 1.3_

  - [x] 1.2 Create mobile navigation index provider in `lib/Provider/mobile_nav_provider.dart`
    - Create StateProvider for tracking selected index
    - _Requirements: 2.1, 2.2_

- [x] 2. Implement MobileBottomNavBar widget

  - [x] 2.1 Create `lib/widgets/navigation/mobile_bottom_nav_bar.dart`

    - Implement ConsumerWidget with BottomNavigationBar
    - Add cart badge using Badge widget with cartProvider
    - Use app's primary color scheme (Colors.red[200])
    - Display both icons and labels for each item
    - _Requirements: 1.3, 3.1, 3.2, 3.3, 4.1, 4.2, 4.3_

  - [ ]\* 2.2 Write property test for cart badge display
    - **Property 5: Cart badge reflects cart item count**
    - **Validates: Requirements 4.1, 4.2, 4.3**

- [-] 3. Implement MobileShell scaffold

  - [x] 3.1 Create `lib/widgets/navigation/mobile_shell.dart`

    - Implement ConsumerStatefulWidget with Scaffold
    - Use IndexedStack for content area to preserve page state
    - Integrate MobileBottomNavBar at bottom
    - Handle navigation item tap to switch pages
    - _Requirements: 1.1, 1.2, 2.1, 2.2, 2.4_

  - [ ]\* 3.2 Write property test for navigation selection

    - **Property 2: Navigation item selection navigates correctly**
    - **Validates: Requirements 2.1**

  - [ ]\* 3.3 Write property test for active state
    - **Property 3: Active state reflects selected item**
    - **Validates: Requirements 2.2**

- [x] 4. Implement responsive navigation wrapper

  - [x] 4.1 Create `lib/widgets/navigation/responsive_navigation_wrapper.dart`

    - Use LayoutBuilder to detect screen width
    - Show MobileShell when width < 600px
    - Show existing web navigation when width >= 600px
    - _Requirements: 1.4, 5.1, 5.2, 5.3_

  - [ ]\* 4.2 Write property test for screen width navigation type
    - **Property 1: Screen width determines navigation type**
    - **Validates: Requirements 1.1, 1.4, 5.1, 5.3**

- [x] 5. Integrate with routing system

  - [x] 5.1 Update `lib/Route.dart` to use ResponsiveNavigationWrapper

    - Wrap main routes with responsive wrapper
    - Ensure mobile shell is used for mobile screens
    - Maintain existing web navigation for larger screens
    - _Requirements: 1.4, 5.1, 5.2, 5.3_

  - [x] 5.2 Create mobile-specific page wrappers if needed
    - Ensure pages work correctly within IndexedStack
    - Handle any page-specific navigation requirements
    - _Requirements: 1.2, 2.4_

- [x] 6. Checkpoint - Ensure all tests pass

  - Ensure all tests pass, ask the user if questions arise.

- [-] 7. Polish and theme integration

  - [x] 7.1 Ensure theme consistency

    - Verify bottom nav bar uses correct colors from theme
    - Test with both light and dark themes if applicable
    - Add appropriate elevation/shadow
    - _Requirements: 3.1, 3.3, 3.4_

  - [ ]\* 7.2 Write property test for theme changes
    - **Property 6: Theme changes update navigation bar colors**
    - **Validates: Requirements 3.4**

- [ ] 8. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- The implementation uses existing cartProvider for badge functionality
- IndexedStack preserves scroll positions automatically
- Property tests validate universal correctness properties
