import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:custom_ware_clothes/widgets/navigation/mobile_bottom_nav_bar.dart';
import 'package:custom_ware_clothes/widgets/landing/landing_nav_bar.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:custom_ware_clothes/router/route_paths.dart';
import 'package:custom_ware_clothes/model/navigation_item.dart';

/// Persistent navigation shell that wraps main content pages.
/// Uses ShellRoute to prevent rebuilds when switching between child routes.
///
/// This widget provides:
/// - Responsive layout detection (mobile < 600px)
/// - Mobile: Bottom navigation bar with MobileBottomNavBar
/// - Desktop: Top navigation bar with LandingNavBar
/// - Cart drawer access
///
/// Requirements: 2.1, 2.4, 6.1
class NavigationShell extends ConsumerStatefulWidget {
  /// The child widget (current page) provided by go_router
  final Widget child;

  /// The current GoRouterState for route information
  final GoRouterState state;

  const NavigationShell({required this.child, required this.state, super.key});

  @override
  ConsumerState<NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends ConsumerState<NavigationShell> {
  /// Mobile breakpoint width in pixels
  static const double _mobileBreakpoint = 600.0;

  /// Returns the current navigation index based on route location.
  /// Maps route paths to navigation item indices.
  ///
  /// Requirements: 6.2
  int _getSelectedIndex(String location) {
    // Normalize the location by removing query parameters
    final path = location.split('?').first;

    // Find matching navigation item index
    for (int i = 0; i < navigationItems.length; i++) {
      final item = navigationItems[i];
      // Handle exact match
      if (path == item.route) {
        return i;
      }
      // Handle checkout route mapping to Cart
      if (item.route == '/cart' &&
          (path == RoutePaths.checkout ||
              path.startsWith(RoutePaths.checkout))) {
        return i;
      }
      // Handle sub-routes (e.g., /Products/123 should highlight Products)
      if (item.route != '/' && path.startsWith(item.route)) {
        return i;
      }
    }

    // Default to Home (index 0) if no match found
    return 0;
  }

  /// Handles navigation item tap by navigating to the corresponding route.
  ///
  /// Requirements: 6.3
  void _onItemTapped(int index) {
    // Validate index bounds
    if (index < 0 || index >= navigationItems.length) {
      return;
    }

    final item = navigationItems[index];
    String targetRoute = item.route;

    // Map cart route to checkout route
    if (targetRoute == '/cart') {
      targetRoute = RoutePaths.checkout;
    }

    // Navigate using go_router
    context.go(targetRoute);
  }

  /// Determines if bottom navigation should be shown for the current route.
  /// Hides bottom nav for sub-pages like order details, payment history, etc.
  ///
  /// Requirements: 6.5
  bool _shouldShowBottomNav(String location) {
    return !RoutePaths.isSubPageRoute(location);
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.state.matchedLocation;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < _mobileBreakpoint;
    final showBottomNav = _shouldShowBottomNav(location);

    // Get theme for consistent styling
    final theme = Theme.of(context);

    if (isMobile) {
      // Mobile layout with bottom navigation bar
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: widget.child,
        bottomNavigationBar:
            showBottomNav
                ? MobileBottomNavBar(
                  selectedIndex: _getSelectedIndex(location),
                  onItemTapped: _onItemTapped,
                )
                : null,
        endDrawer: const CartDrawer(),
      );
    } else {
      // Desktop layout with top navigation bar
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Column(
          children: [
            // Top navigation bar for desktop
            const LandingNavBar(),
            // Main content area
            Expanded(child: widget.child),
          ],
        ),
        endDrawer: const CartDrawer(),
      );
    }
  }
}
