import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/Signup.dart';

/// A navigation tab widget for web that highlights the active route.
///
/// This widget displays a text button that navigates to the specified route
/// and highlights itself when the current route matches.
///
/// Requirements: 6.2 - Active route highlighting
class TabsWeb extends StatelessWidget {
  final String title;
  final String route;

  const TabsWeb(this.title, {required this.route, super.key});

  /// Determines if this tab is currently active based on the current route.
  ///
  /// Requirements: 6.2 - Highlight the currently active route
  bool _isActiveRoute(BuildContext context) {
    // Get current location from GoRouter
    final currentLocation = GoRouterState.of(context).matchedLocation;

    // Normalize paths for comparison
    final normalizedCurrent = currentLocation.split('?').first;
    final normalizedRoute = route.split('?').first;

    // Exact match
    if (normalizedCurrent == normalizedRoute) {
      return true;
    }

    // Handle home route special case
    if (normalizedRoute == '/' && normalizedCurrent == '/') {
      return true;
    }

    // Handle sub-routes (e.g., /Products should highlight when on /Products/123)
    if (normalizedRoute != '/' &&
        normalizedCurrent.startsWith(normalizedRoute)) {
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isActive = _isActiveRoute(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 120), // Set a maximum width
      child: TextButton(
        onPressed: () {
          // Use pushReplacementNamed for main navigation tabs to avoid route stacking
          // This prevents memory buildup and improves performance
          switch (title) {
            case "Login":
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
              break;
            case "Sign Up":
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (context) => const RegistrationPage(),
                ),
              );
              break;
            default:
              // Use go_router for navigation
              context.go(route);
          }
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isActive ? Colors.red[400] : Colors.black,
                fontSize: 16,
                fontFamily: 'Mona Sans',
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              textAlign: TextAlign.center,
            ),
            // Active indicator line
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 4),
                height: 2,
                width: 24,
                decoration: BoxDecoration(
                  color: Colors.red[400],
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
