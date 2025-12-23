import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:custom_ware_clothes/router/route_paths.dart';
import 'package:custom_ware_clothes/router/route_extras.dart';

// Page imports
import 'package:custom_ware_clothes/Web/Screens/Landing/LandingPageWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/products/customizable_product_page.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/Signup.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ForgotPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ResetPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/admin_page.dart';
import 'package:custom_ware_clothes/Web/Screens/profile/profile_page.dart';
import 'package:custom_ware_clothes/Web/Screens/checkout/checkout_page.dart';
import 'package:custom_ware_clothes/Web/Screens/checkout/checkout_success_page.dart';
import 'package:custom_ware_clothes/Web/Screens/contact/contact_page.dart';
import 'package:custom_ware_clothes/Web/Screens/reviews/review_page.dart';
import 'package:custom_ware_clothes/Web/Screens/about/about_page.dart';
import 'package:custom_ware_clothes/Web/Screens/payment/paid_transactions_page.dart';
import 'package:custom_ware_clothes/Web/Screens/order/order_details_page.dart';

// Widget imports
import 'package:custom_ware_clothes/widgets/navigation/navigation_shell.dart';

/// Central router configuration using go_router
/// Provides declarative routing with ShellRoute for persistent navigation
class AppRouter {
  AppRouter._();

  /// Global navigator key for the root navigator
  static final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');

  /// Navigator key for the shell routes
  static final GlobalKey<NavigatorState> _shellNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'shell');

  /// Storage for intended destination (preserved across redirects)
  /// Used to redirect users back to their intended page after login
  /// Requirements: 5.4, 7.3
  static String? _pendingRedirect;

  /// Creates the GoRouter instance with all route configurations
  ///
  /// [initialLocation] - Optional initial route, defaults to home
  static GoRouter createRouter({String? initialLocation}) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: initialLocation ?? RoutePaths.home,
      debugLogDiagnostics: true,

      // Redirect logic for invalid routes and authentication
      // Requirements: 1.5, 5.4, 7.3
      redirect: (context, state) {
        final path = state.matchedLocation;
        final isAuthenticated = _isUserAuthenticated();
        final isAuthRoute = RoutePaths.isAuthRoute(path);
        final isProtectedRoute = RoutePaths.isProtectedRoute(path);

        // Check if the route is valid
        if (!_isValidRoute(path)) {
          return RoutePaths.home;
        }

        // If user is authenticated and trying to access auth routes,
        // redirect to home or pending redirect destination
        // Requirements: 7.3
        if (isAuthenticated && isAuthRoute) {
          final redirect = _pendingRedirect;
          _pendingRedirect = null;
          return redirect ?? RoutePaths.home;
        }

        // If user is not authenticated and trying to access protected routes,
        // redirect to login and preserve intended destination
        // Requirements: 5.4
        if (!isAuthenticated && isProtectedRoute) {
          // Store the intended destination for post-login redirect
          _pendingRedirect = path;
          return RoutePaths.login;
        }

        return null; // No redirect needed
      },

      routes: _buildRoutes(),

      // Error page for unmatched routes
      errorBuilder:
          (context, state) =>
              NavigationShell(state: state, child: const LandingPageWeb()),
    );
  }

  /// Check if the current user is authenticated
  /// Returns true if user is logged in with a valid session
  static bool _isUserAuthenticated() {
    try {
      final supabase = Supabase.instance.client;
      final session = supabase.auth.currentSession;
      final user = supabase.auth.currentUser;

      // User is authenticated if they have a valid session and user object
      // Also check if email is confirmed for email/password users
      if (session != null && user != null) {
        // For OAuth users, emailConfirmedAt might be null but they're still valid
        // Check if the session is not expired
        final expiresAt = session.expiresAt;
        if (expiresAt != null) {
          final expiryTime = DateTime.fromMillisecondsSinceEpoch(
            expiresAt * 1000,
          );
          if (expiryTime.isBefore(DateTime.now())) {
            return false; // Session expired
          }
        }
        return true;
      }
      return false;
    } catch (e) {
      // If there's any error checking auth state, assume not authenticated
      return false;
    }
  }

  /// Get the pending redirect destination (for post-login navigation)
  static String? getPendingRedirect() {
    return _pendingRedirect;
  }

  /// Clear the pending redirect destination
  static void clearPendingRedirect() {
    _pendingRedirect = null;
  }

  /// Set a pending redirect destination manually
  static void setPendingRedirect(String? path) {
    _pendingRedirect = path;
  }

  /// Check if a route path is valid
  static bool _isValidRoute(String path) {
    // List of all valid route prefixes
    const validPrefixes = [
      RoutePaths.home,
      RoutePaths.products,
      RoutePaths.checkout,
      RoutePaths.profile,
      RoutePaths.contacts,
      RoutePaths.about,
      RoutePaths.admin,
      RoutePaths.reviews,
      RoutePaths.paymentHistory,
      RoutePaths.orderDetails,
      RoutePaths.login,
      RoutePaths.register,
      RoutePaths.forgotPassword,
      RoutePaths.resetPassword,
    ];

    // Check exact match or prefix match for parameterized routes
    for (final prefix in validPrefixes) {
      if (path == prefix ||
          path.startsWith('$prefix/') ||
          path.startsWith('$prefix?')) {
        return true;
      }
    }

    // Special case for home route
    if (path == '/' || path.isEmpty) {
      return true;
    }

    return false;
  }

  /// Build all routes for the application
  static List<RouteBase> _buildRoutes() {
    return [
      // ============================================
      // Authentication Routes (outside NavigationShell)
      // These routes don't show the main navigation
      // Requirements: 7.1, 7.2
      // ============================================
      GoRoute(
        path: RoutePaths.login,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.register,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RegistrationPage(),
      ),
      GoRoute(
        path: RoutePaths.forgotPassword,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: RoutePaths.resetPassword,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const ResetPasswordPage(),
      ),

      // ============================================
      // ShellRoute for main navigation
      // NavigationShell persists across child route changes
      // Requirements: 2.1, 2.2
      // ============================================
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return NavigationShell(state: state, child: child);
        },
        routes: [
          // Home route
          GoRoute(
            path: RoutePaths.home,
            builder: (context, state) => const LandingPageWeb(),
          ),
          // Products route
          GoRoute(
            path: RoutePaths.products,
            builder: (context, state) => const CustomizableProductPage(),
          ),
          // Checkout route (Cart)
          GoRoute(
            path: RoutePaths.checkout,
            builder: (context, state) => const CheckoutPage(),
          ),
          // Checkout success route
          GoRoute(
            path: RoutePaths.checkoutSuccess,
            builder: (context, state) {
              final extra = state.extra;

              // Handle CheckoutSuccessExtra object
              if (extra is CheckoutSuccessExtra) {
                return CheckoutSuccessPage(
                  txRef: extra.txRef,
                  items: extra.items,
                  total: extra.total,
                  orderId: extra.orderId,
                  paymentMethod: extra.paymentMethod,
                );
              }

              // Handle Map for backward compatibility
              if (extra is Map<String, dynamic>) {
                final checkoutExtra = CheckoutSuccessExtra.fromMap(extra);
                return CheckoutSuccessPage(
                  txRef: checkoutExtra.txRef,
                  items: checkoutExtra.items,
                  total: checkoutExtra.total,
                  orderId: checkoutExtra.orderId,
                  paymentMethod: checkoutExtra.paymentMethod,
                );
              }

              // Fallback to profile if no valid arguments
              return const ProfilePage();
            },
          ),
          // Profile route
          GoRoute(
            path: RoutePaths.profile,
            builder: (context, state) => const ProfilePage(),
          ),
          // Contacts route
          GoRoute(
            path: RoutePaths.contacts,
            builder: (context, state) => const ContactPage(),
          ),
          // About route
          GoRoute(
            path: RoutePaths.about,
            builder: (context, state) => const AboutPage(),
          ),
          // Admin route
          GoRoute(
            path: RoutePaths.admin,
            builder: (context, state) => const AdminPage(),
          ),
          // Reviews route
          GoRoute(
            path: RoutePaths.reviews,
            builder: (context, state) => const ReviewPage(),
          ),
          // Payment history route (sub-page)
          GoRoute(
            path: RoutePaths.paymentHistory,
            builder: (context, state) => const PaidTransactionsPage(),
          ),
          // Order details route (sub-page)
          GoRoute(
            path: RoutePaths.orderDetails,
            builder: (context, state) {
              final extra = state.extra;
              String? orderId;

              // Handle OrderDetailsExtra object
              if (extra is OrderDetailsExtra) {
                orderId = extra.orderId;
              }
              // Handle Map for backward compatibility
              else if (extra is Map<String, dynamic>) {
                orderId = extra['orderId'] as String?;
              }

              // Fallback to profile if no valid order ID
              if (orderId == null) {
                return const ProfilePage();
              }

              return OrderDetailsPage(orderId: orderId);
            },
          ),
        ],
      ),
    ];
  }
}
