// =============================================================================
// DEPRECATED: This file is no longer used.
// =============================================================================
//
// The application has migrated from Navigator 1.0 to go_router for improved
// navigation performance and URL handling.
//
// New routing implementation:
// - lib/router/app_router.dart - Main GoRouter configuration
// - lib/router/route_paths.dart - Route path constants
// - lib/router/route_extras.dart - Route extra data models
// - lib/widgets/navigation/navigation_shell.dart - Persistent navigation shell
// - lib/utils/navigation_helper.dart - Navigation helper methods
//
// Migration completed as part of the navigation-performance-optimization spec.
// This file is kept for reference only and will be removed in a future release.
//
// Requirements: 1.1 - Migrate to go_router package
// =============================================================================

import 'package:custom_ware_clothes/Web/Screens/admin/admin_page.dart';
import 'package:custom_ware_clothes/Web/Screens/about/about_page.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ForgotPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/ResetPassword.dart';
import 'package:custom_ware_clothes/Web/Screens/checkout/checkout_page.dart';
import 'package:custom_ware_clothes/Web/Screens/checkout/checkout_success_page.dart';
import 'package:custom_ware_clothes/Web/Screens/contact/contact_page.dart';
import 'package:custom_ware_clothes/Web/Screens/products/customizable_product_page.dart';
import 'package:custom_ware_clothes/Web/Screens/profile/profile_page.dart';
import 'package:custom_ware_clothes/Web/Screens/reviews/review_page.dart';
import 'package:custom_ware_clothes/Web/Screens/payment/paid_transactions_page.dart';
import 'package:custom_ware_clothes/Web/Screens/order/order_details_page.dart';

import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:custom_ware_clothes/widgets/navigation/responsive_navigation_wrapper.dart';
import 'package:custom_ware_clothes/widgets/navigation/mobile_shell.dart';
import 'package:flutter/material.dart';

import 'package:custom_ware_clothes/Web/Screens/Landing/LandingPageWeb.dart';

import 'package:custom_ware_clothes/Web/Screens/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/Signup.dart';

/// @Deprecated('Use AppRouter from lib/router/app_router.dart instead')
///
/// This class provided Navigator 1.0 routing using onGenerateRoute.
/// It has been replaced by go_router with ShellRoute for better performance.
///
/// Migration guide:
/// - Replace `Navigator.pushNamed(context, '/route')` with `context.go('/route')`
/// - Replace `Navigator.pushReplacementNamed` with `context.go` or `context.pushReplacement`
/// - Use `NavigationHelper` from lib/utils/navigation_helper.dart for convenience methods
/// - Route paths are defined in `RoutePaths` from lib/router/route_paths.dart
///
/// See lib/router/app_router.dart for the new routing implementation.
@Deprecated(
  'Use AppRouter from lib/router/app_router.dart instead. '
  'This class will be removed in a future release.',
)
class Routes {
  /// Mobile breakpoint width - screens narrower than this use MobileShell
  @Deprecated('Use responsive layout detection in NavigationShell instead')
  static const double mobileBreakpoint = 600.0;

  /// @Deprecated('Use AppRouter.createRouter() from lib/router/app_router.dart instead')
  ///
  /// This method generated routes using Navigator 1.0 pattern.
  /// The new go_router implementation provides:
  /// - Declarative routing with ShellRoute for persistent navigation
  /// - Better URL handling and deep linking
  /// - Improved performance by not rebuilding the navigation shell
  @Deprecated(
    'Use AppRouter.createRouter() from lib/router/app_router.dart instead. '
    'This method will be removed in a future release.',
  )
  static Route<dynamic> generateRoute(RouteSettings settings) {
    // Wrap each page with CartDrawerWrapper to provide the cart drawer
    Widget wrapWithDrawer(Widget page) {
      return CartDrawerWrapper(child: page);
    }

    // Wrap page with responsive navigation - uses MobileShell for mobile, web nav for desktop
    Widget wrapWithResponsiveNav(Widget webPage) {
      return ResponsiveNavigationWrapper(
        // Web/desktop: use existing navigation with cart drawer
        child: wrapWithDrawer(webPage),
        // Mobile: MobileShell handles navigation internally
        mobileChild: const MobileShell(),
      );
    }

    switch (settings.name) {
      case '/':
        // Main landing page - use responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const LandingPageWeb()),
          settings: settings,
        );
      case '/Products':
        // Products page - use responsive navigation
        return MaterialPageRoute(
          builder:
              (_) => wrapWithResponsiveNav(const CustomizableProductPage()),
          settings: settings,
        );
      case '/login':
        // Auth pages don't need responsive nav wrapper or cart drawer
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
          settings: settings,
        );
      case '/register':
        // Auth pages don't need responsive nav wrapper or cart drawer
        return MaterialPageRoute(
          builder: (_) => const RegistrationPage(),
          settings: settings,
        );
      case '/forgot-password':
        // Auth pages don't need responsive nav wrapper or cart drawer
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordPage(),
          settings: settings,
        );
      case '/reset-password':
        // Auth pages don't need responsive nav wrapper or cart drawer
        return MaterialPageRoute(
          builder: (_) => const ResetPasswordPage(),
          settings: settings,
        );
      case '/admin':
        // Admin page - use responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const AdminPage()),
          settings: settings,
        );
      case '/profile':
        // Profile page - use responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const ProfilePage()),
          settings: settings,
        );
      case '/checkout':
        // Checkout page - use responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const CheckoutPage()),
          settings: settings,
        );
      case '/checkout/success':
        // Checkout success - doesn't need mobile shell (transient page)
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder:
              (_) => wrapWithDrawer(
                CheckoutSuccessPage(
                  txRef: args['txRef'] as String,
                  items: args['items'] as List<CartItem>,
                  total: args['total'] as double,
                  orderId: args['orderId'] as String?,
                  paymentMethod: args['paymentMethod'] as String,
                ),
              ),
          settings: settings,
        );
      case '/contacts':
        // Contact page - use responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const ContactPage()),
          settings: settings,
        );
      case '/reviews':
        // Reviews page - use responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const ReviewPage()),
          settings: settings,
        );
      case '/about':
        // About page - use responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const AboutPage()),
          settings: settings,
        );
      case '/payment-history':
        // Payment history - detail page, don't wrap with responsive nav
        // This allows it to show properly on mobile when navigating from profile
        return MaterialPageRoute(
          builder: (_) => wrapWithDrawer(const PaidTransactionsPage()),
          settings: settings,
        );
      case '/order-details':
        // Order details - use responsive navigation
        final args = settings.arguments as Map<String, dynamic>?;
        final orderId = args?['orderId'] as String?;
        if (orderId == null) {
          // Redirect to profile if no order ID provided
          return MaterialPageRoute(
            builder: (_) => wrapWithResponsiveNav(const ProfilePage()),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder:
              (_) => wrapWithResponsiveNav(OrderDetailsPage(orderId: orderId)),
          settings: settings,
        );
      default:
        // Default to landing page with responsive navigation
        return MaterialPageRoute(
          builder: (_) => wrapWithResponsiveNav(const LandingPageWeb()),
          settings: settings,
        );
    }
  }
}
