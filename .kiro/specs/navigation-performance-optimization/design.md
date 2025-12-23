# Design Document: Navigation Performance Optimization

## Overview

This design document outlines the implementation of navigation performance optimizations for the Custom Ware Clothes Flutter application. The primary goals are:

1. **Faster navigation** - Using `go_router` with `ShellRoute` to prevent page rebuilds when switching between main sections
2. **State preservation** - Using `AutomaticKeepAliveClientMixin` to keep heavy pages alive across navigation
3. **Efficient image loading** - Ensuring `CachedNetworkImage` is used consistently for lazy loading

The current implementation uses `Navigator 1.0` with `onGenerateRoute`, which rebuilds pages on every navigation. This design migrates to `go_router` while maintaining backward compatibility.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         GoRouter                                 │
│  ┌─────────────────────────────────────────────────────────────┐│
│  │                    Route Configuration                       ││
│  │  ┌─────────────────┐  ┌─────────────────────────────────┐  ││
│  │  │  Auth Routes    │  │       ShellRoute                 │  ││
│  │  │  /login         │  │  ┌─────────────────────────────┐│  ││
│  │  │  /register      │  │  │    NavigationShell          ││  ││
│  │  │  /forgot-pwd    │  │  │  ┌───────────────────────┐  ││  ││
│  │  │  /reset-pwd     │  │  │  │ Mobile: BottomNavBar  │  ││  ││
│  │  └─────────────────┘  │  │  │ Desktop: TopNavBar    │  ││  ││
│  │                       │  │  └───────────────────────┘  ││  ││
│  │                       │  │  Child Routes:              ││  ││
│  │                       │  │  - / (Home)                 ││  ││
│  │                       │  │  - /Products                ││  ││
│  │                       │  │  - /checkout                ││  ││
│  │                       │  │  - /profile                 ││  ││
│  │                       │  │  - /contacts                ││  ││
│  │                       │  │  - /about                   ││  ││
│  │                       │  │  - /admin                   ││  ││
│  │                       │  └─────────────────────────────┘│  ││
│  │                       └─────────────────────────────────┘  ││
│  └─────────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────────┘
```

### Navigation Flow

```mermaid
flowchart TD
    A[App Start] --> B{Check URL Parameters}
    B -->|OAuth Callback| C[Process OAuth]
    B -->|Password Reset| D[Reset Password Page]
    B -->|Normal| E[GoRouter Init]

    C --> E
    D --> E

    E --> F{Route Type}
    F -->|Auth Route| G[Auth Pages - No Shell]
    F -->|Main Route| H[ShellRoute - NavigationShell]

    H --> I{Screen Width}
    I -->|< 600px| J[Mobile Layout + BottomNav]
    I -->|>= 600px| K[Desktop Layout + TopNav]

    J --> L[Child Page with KeepAlive]
    K --> L
```

## Components and Interfaces

### 1. GoRouter Configuration (`lib/router/app_router.dart`)

```dart
/// Central router configuration using go_router
/// Provides declarative routing with ShellRoute for persistent navigation
class AppRouter {
  /// Creates the GoRouter instance with all route configurations
  static GoRouter createRouter({
    required GlobalKey<NavigatorState> navigatorKey,
    String? initialLocation,
  });

  /// Route paths as constants for type-safe navigation
  static const String home = '/';
  static const String products = '/Products';
  static const String checkout = '/checkout';
  static const String checkoutSuccess = '/checkout/success';
  static const String profile = '/profile';
  static const String contacts = '/contacts';
  static const String about = '/about';
  static const String admin = '/admin';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String paymentHistory = '/payment-history';
  static const String orderDetails = '/order-details/:orderId';
  static const String reviews = '/reviews';
}
```

### 2. Navigation Shell (`lib/widgets/navigation/navigation_shell.dart`)

```dart
/// Persistent navigation shell that wraps main content pages
/// Uses ShellRoute to prevent rebuilds when switching between child routes
class NavigationShell extends ConsumerStatefulWidget {
  final Widget child;
  final GoRouterState state;

  const NavigationShell({
    required this.child,
    required this.state,
    super.key,
  });
}

class _NavigationShellState extends ConsumerState<NavigationShell> {
  /// Returns the current navigation index based on route
  int _getSelectedIndex(String location);

  /// Handles navigation item tap
  void _onItemTapped(int index);

  /// Determines if bottom nav should be shown for current route
  bool _shouldShowBottomNav(String location);
}
```

### 3. KeepAlive Page Wrapper (`lib/widgets/shared/keep_alive_page.dart`)

```dart
/// Wrapper widget that applies AutomaticKeepAliveClientMixin to preserve page state
/// Use this for pages with expensive data loading or complex scroll states
class KeepAlivePage extends StatefulWidget {
  final Widget child;

  const KeepAlivePage({required this.child, super.key});
}

class _KeepAlivePageState extends State<KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    return widget.child;
  }
}
```

### 4. Navigation Helper (`lib/utils/navigation_helper.dart`)

```dart
/// Helper class for navigation that provides backward-compatible methods
/// Wraps go_router navigation for easier migration from Navigator 1.0
class NavigationHelper {
  /// Navigate to a named route (replaces Navigator.pushNamed)
  static void goTo(BuildContext context, String route, {Object? extra});

  /// Navigate and replace current route (replaces Navigator.pushReplacementNamed)
  static void replaceTo(BuildContext context, String route, {Object? extra});

  /// Go back (replaces Navigator.pop)
  static void goBack(BuildContext context);

  /// Navigate to checkout success with required parameters
  static void goToCheckoutSuccess(
    BuildContext context, {
    required String txRef,
    required List<CartItem> items,
    required double total,
    String? orderId,
    required String paymentMethod,
  });
}
```

## Data Models

### Route Extra Data Models

```dart
/// Extra data for checkout success route
class CheckoutSuccessExtra {
  final String txRef;
  final List<CartItem> items;
  final double total;
  final String? orderId;
  final String paymentMethod;

  const CheckoutSuccessExtra({
    required this.txRef,
    required this.items,
    required this.total,
    this.orderId,
    required this.paymentMethod,
  });
}

/// Extra data for order details route
class OrderDetailsExtra {
  final String orderId;

  const OrderDetailsExtra({required this.orderId});
}
```

### Navigation State

```dart
/// Provider for tracking current navigation state
final currentRouteProvider = StateProvider<String>((ref) => '/');

/// Provider for navigation shell key to preserve state
final shellKeyProvider = Provider<GlobalKey<NavigatorState>>((ref) {
  return GlobalKey<NavigatorState>();
});
```

## Correctness Properties

_A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees._

### Property 1: Route Configuration Completeness

_For any_ route path defined in the current `Routes.generateRoute` implementation, the new `GoRouter` configuration SHALL contain an equivalent route definition.

**Validates: Requirements 1.1, 5.2**

### Property 2: Initial Route Determination

_For any_ valid URL with query parameters or fragments, the `GoRouter` SHALL determine the correct initial route matching the expected behavior (password reset parameters → reset-password route, OAuth parameters → landing after processing, normal → landing).

**Validates: Requirements 1.2**

### Property 3: Invalid Route Fallback

_For any_ route path that is not defined in the route configuration, the `GoRouter` SHALL redirect to the landing page ('/').

**Validates: Requirements 1.5**

### Property 4: Shell Rebuild Prevention

_For any_ sequence of navigations between child routes of the `ShellRoute`, the `NavigationShell` widget SHALL NOT be rebuilt (build method called only once during initial render).

**Validates: Requirements 2.2, 6.3**

### Property 5: State Preservation Across Navigation

_For any_ page wrapped with `AutomaticKeepAliveClientMixin`, navigating away from the page and returning SHALL preserve the page's state (scroll position, loaded data, form inputs).

**Validates: Requirements 2.3, 3.1, 3.2, 3.3**

### Property 6: Responsive Layout Adaptation

_For any_ screen width value, the `NavigationShell` SHALL render the mobile layout (bottom navigation) when width < 600 pixels and desktop layout (top/side navigation) when width >= 600 pixels.

**Validates: Requirements 2.4, 2.5, 6.1**

### Property 7: Route Parameter Passing

_For any_ route that accepts parameters (path parameters or extra data), the destination page SHALL receive the exact parameter values that were passed during navigation.

**Validates: Requirements 1.4, 5.3**

### Property 8: Image Cache Efficiency

_For any_ image URL loaded via `CachedNetworkImage`, subsequent requests for the same URL SHALL NOT trigger additional network requests (served from cache).

**Validates: Requirements 4.4**

### Property 9: Authentication Route Redirect

_For any_ protected route accessed without authentication, the `GoRouter` SHALL redirect to the login page.

**Validates: Requirements 5.4**

### Property 10: Active Route Highlighting

_For any_ current route location, the navigation bar (bottom or top) SHALL highlight exactly one item corresponding to that route.

**Validates: Requirements 6.2**

### Property 11: Sub-Page Navigation Visibility

_For any_ route that is a sub-page (order details, payment history, checkout success), the bottom navigation bar SHALL be hidden.

**Validates: Requirements 6.5**

### Property 12: Auth Routes Shell Exclusion

_For any_ authentication route (/login, /register, /forgot-password, /reset-password), the `NavigationShell` widget SHALL NOT be rendered.

**Validates: Requirements 7.1, 7.2, 7.3**

## Error Handling

### Navigation Errors

1. **Invalid Route Access**

   - Redirect to landing page with error logging
   - Display user-friendly message if needed

2. **Missing Route Parameters**

   - For required parameters: redirect to safe fallback route
   - For optional parameters: use default values

3. **Authentication Failures**
   - Redirect to login page
   - Preserve intended destination for post-login redirect

### State Preservation Errors

1. **Memory Pressure**

   - Allow `wantKeepAlive` to return false under memory pressure
   - Gracefully reload data when page is rebuilt

2. **State Corruption**
   - Implement state validation on page restoration
   - Reset to initial state if validation fails

## Testing Strategy

### Unit Tests

Unit tests will verify specific examples and edge cases:

1. **Route Configuration Tests**

   - Verify all expected routes are defined
   - Test route path matching
   - Test parameter extraction

2. **Navigation Helper Tests**

   - Test `goTo`, `replaceTo`, `goBack` methods
   - Test checkout success navigation with all parameters

3. **Keep Alive Tests**
   - Verify `wantKeepAlive` returns true
   - Test state preservation behavior

### Property-Based Tests

Property-based tests will use the `test` package with custom generators to verify universal properties:

**Testing Framework**: Dart's built-in `test` package with custom property test helpers

**Configuration**: Minimum 100 iterations per property test

**Test Annotations**: Each test will be tagged with:

```dart
// Feature: navigation-performance-optimization, Property N: [property description]
// Validates: Requirements X.Y
```

#### Property Test Implementations

1. **Route Completeness Property Test**

   - Generate list of all current route paths
   - Verify each exists in new configuration

2. **Shell Rebuild Prevention Property Test**

   - Generate random navigation sequences between shell routes
   - Track build counts and verify shell builds only once

3. **State Preservation Property Test**

   - Generate random state values (scroll positions, form data)
   - Navigate away and back
   - Verify state equality

4. **Responsive Layout Property Test**

   - Generate random screen widths
   - Verify correct layout is rendered

5. **Route Parameter Property Test**

   - Generate random parameter values
   - Navigate with parameters
   - Verify received values match sent values

6. **Invalid Route Property Test**
   - Generate random invalid route strings
   - Verify all redirect to landing page

### Integration Tests

1. **Full Navigation Flow**

   - Test complete user journey through app
   - Verify state preservation across multiple navigations

2. **OAuth Flow Integration**

   - Test OAuth callback handling with go_router
   - Verify proper redirect after authentication

3. **Checkout Flow**
   - Test navigation to checkout success with all parameters
   - Verify backward navigation behavior
