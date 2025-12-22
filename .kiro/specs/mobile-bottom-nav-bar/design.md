# Design Document: Mobile Bottom Navigation Bar

## Overview

This design implements a bottom navigation bar for mobile devices in the Custom Ware Clothes Flutter application. The bottom navigation bar replaces the existing drawer/tab bar navigation on mobile screens (width < 600px), providing a more intuitive and standard mobile navigation experience.

The implementation uses Flutter's `BottomNavigationBar` widget with Riverpod for state management, integrating with the existing cart provider for badge display and maintaining consistency with the app's design system.

## Architecture

The bottom navigation bar follows a shell-based architecture pattern where a main scaffold wraps the content pages and provides persistent navigation:

```
┌─────────────────────────────────────┐
│           MobileShell               │
│  ┌───────────────────────────────┐  │
│  │                               │  │
│  │      Content Area             │  │
│  │   (IndexedStack of pages)     │  │
│  │                               │  │
│  └───────────────────────────────┘  │
│  ┌───────────────────────────────┐  │
│  │   BottomNavigationBar         │  │
│  │  [Home][Products][Cart][Profile]│  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
```

### Navigation Flow

```mermaid
flowchart TD
    A[App Launch] --> B{Screen Width?}
    B -->|< 600px| C[MobileShell with BottomNavBar]
    B -->|>= 600px| D[Existing Web Navigation]
    C --> E[IndexedStack]
    E --> F[Home Page]
    E --> G[Products Page]
    E --> H[Cart Page]
    E --> I[Profile Page]
    J[User Taps Nav Item] --> K[Update Selected Index]
    K --> L[IndexedStack Shows Corresponding Page]
```

## Components and Interfaces

### 1. MobileShell Widget

The main container widget that provides the bottom navigation bar and manages page switching.

```dart
class MobileShell extends ConsumerStatefulWidget {
  const MobileShell({super.key});

  @override
  ConsumerState<MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends ConsumerState<MobileShell> {
  int _selectedIndex = 0;

  // Page controllers for preserving scroll positions
  final List<ScrollController> _scrollControllers = [];

  void _onItemTapped(int index);

  @override
  Widget build(BuildContext context);
}
```

### 2. MobileBottomNavBar Widget

A reusable bottom navigation bar component with cart badge support.

```dart
class MobileBottomNavBar extends ConsumerWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;

  const MobileBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref);
}
```

### 3. Navigation Index Provider

A simple state provider to track the current navigation index across the app.

```dart
final mobileNavIndexProvider = StateProvider<int>((ref) => 0);
```

### 4. ResponsiveNavigationWrapper

A wrapper widget that determines which navigation to show based on screen width.

```dart
class ResponsiveNavigationWrapper extends StatelessWidget {
  final Widget child;
  final Widget mobileChild;

  const ResponsiveNavigationWrapper({
    super.key,
    required this.child,
    required this.mobileChild,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return mobileChild;
        }
        return child;
      },
    );
  }
}
```

## Data Models

### NavigationItem Model

```dart
class NavigationItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;

  const NavigationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });
}

// Navigation items configuration
const List<NavigationItem> navigationItems = [
  NavigationItem(
    label: 'Home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
    route: '/',
  ),
  NavigationItem(
    label: 'Products',
    icon: Icons.shopping_bag_outlined,
    activeIcon: Icons.shopping_bag,
    route: '/Products',
  ),
  NavigationItem(
    label: 'Cart',
    icon: Icons.shopping_cart_outlined,
    activeIcon: Icons.shopping_cart,
    route: '/cart',
  ),
  NavigationItem(
    label: 'Profile',
    icon: Icons.person_outlined,
    activeIcon: Icons.person,
    route: '/profile',
  ),
];
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: Screen Width Determines Navigation Type

_For any_ screen width value, if the width is less than 600 pixels, the MobileShell with BottomNavigationBar SHALL be displayed; otherwise, the existing web navigation SHALL be displayed.

**Validates: Requirements 1.1, 1.4, 5.1, 5.3**

### Property 2: Navigation Item Selection Navigates Correctly

_For any_ navigation item index in the range [0, 3], tapping that item SHALL result in the corresponding page being displayed in the content area.

**Validates: Requirements 2.1**

### Property 3: Active State Reflects Selected Item

_For any_ selected index, the BottomNavigationBar SHALL display the active visual state (filled icon, primary color) only for the item at that index, and inactive state for all other items.

**Validates: Requirements 2.2**

### Property 4: Scroll Position Preserved Across Tab Switches

_For any_ page with scrollable content, switching to another tab and back SHALL preserve the original scroll position.

**Validates: Requirements 2.4**

### Property 5: Cart Badge Reflects Cart Item Count

_For any_ cart state, the cart navigation item badge SHALL display the total item count when count > 0, and SHALL NOT display a badge when count == 0.

**Validates: Requirements 4.1, 4.2, 4.3**

### Property 6: Theme Changes Update Navigation Bar Colors

_For any_ theme change (light to dark or vice versa), the BottomNavigationBar colors SHALL update to match the new theme's color scheme.

**Validates: Requirements 3.4**

## Error Handling

### Navigation Errors

1. **Invalid Index**: If an invalid navigation index is provided, default to index 0 (Home)
2. **Page Load Failure**: Display an error widget within the content area, keeping navigation functional
3. **Cart Provider Error**: Display badge with "!" indicator if cart count cannot be retrieved

### Responsive Transition Errors

1. **Layout Rebuild**: Handle rapid screen resizing gracefully without flickering
2. **State Preservation**: Maintain navigation state when transitioning between mobile and web layouts

## Testing Strategy

### Unit Tests

- Test `NavigationItem` model creation and properties
- Test `mobileNavIndexProvider` state changes
- Test cart badge count calculation from cart provider

### Property-Based Tests

Property-based testing will be used to verify the correctness properties defined above. Each property test will run a minimum of 100 iterations with randomly generated inputs.

**Testing Framework**: `flutter_test` with custom property testing utilities

**Property Test Implementation**:

1. **Screen Width Navigation Type Test**

   - Generate random screen widths (100-1200 pixels)
   - Verify correct navigation type is rendered
   - Tag: **Feature: mobile-bottom-nav-bar, Property 1: Screen width determines navigation type**

2. **Navigation Selection Test**

   - Generate random valid indices (0-3)
   - Verify correct page is displayed after selection
   - Tag: **Feature: mobile-bottom-nav-bar, Property 2: Navigation item selection navigates correctly**

3. **Active State Test**

   - Generate random selected indices
   - Verify only selected item shows active state
   - Tag: **Feature: mobile-bottom-nav-bar, Property 3: Active state reflects selected item**

4. **Scroll Position Preservation Test**

   - Generate random scroll positions
   - Switch tabs and verify position is preserved
   - Tag: **Feature: mobile-bottom-nav-bar, Property 4: Scroll position preserved**

5. **Cart Badge Test**
   - Generate random cart item counts (0-100)
   - Verify badge visibility and count accuracy
   - Tag: **Feature: mobile-bottom-nav-bar, Property 5: Cart badge reflects cart item count**

### Widget Tests

- Test `MobileBottomNavBar` renders correctly with all navigation items
- Test `MobileShell` integrates bottom nav bar and content area
- Test `ResponsiveNavigationWrapper` switches between navigation modes

### Integration Tests

- Test full navigation flow from app launch to page switching
- Test cart badge updates when items are added/removed
- Test responsive behavior when screen is resized
