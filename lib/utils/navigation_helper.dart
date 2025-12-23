import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:custom_ware_clothes/model/cartItem.dart';
import 'package:custom_ware_clothes/router/route_paths.dart';
import 'package:custom_ware_clothes/router/route_extras.dart';

/// Helper class for navigation that provides backward-compatible methods
/// Wraps go_router navigation for easier migration from Navigator 1.0
///
/// Requirements: 5.1, 5.3, 5.5
class NavigationHelper {
  NavigationHelper._();

  /// Navigate to a named route (replaces Navigator.pushNamed)
  ///
  /// [context] - BuildContext for navigation
  /// [route] - Route path to navigate to
  /// [extra] - Optional extra data to pass to the route
  ///
  /// Requirements: 5.1
  static void goTo(BuildContext context, String route, {Object? extra}) {
    context.go(route, extra: extra);
  }

  /// Navigate and push a new route onto the stack
  /// Use this when you want to preserve the back stack
  ///
  /// [context] - BuildContext for navigation
  /// [route] - Route path to navigate to
  /// [extra] - Optional extra data to pass to the route
  ///
  /// Requirements: 5.1
  static void pushTo(BuildContext context, String route, {Object? extra}) {
    context.push(route, extra: extra);
  }

  /// Navigate and replace current route (replaces Navigator.pushReplacementNamed)
  ///
  /// [context] - BuildContext for navigation
  /// [route] - Route path to navigate to
  /// [extra] - Optional extra data to pass to the route
  ///
  /// Requirements: 5.1
  static void replaceTo(BuildContext context, String route, {Object? extra}) {
    context.pushReplacement(route, extra: extra);
  }

  /// Go back (replaces Navigator.pop)
  ///
  /// [context] - BuildContext for navigation
  /// [result] - Optional result to return to the previous route
  ///
  /// Requirements: 5.1
  static void goBack<T extends Object?>(BuildContext context, [T? result]) {
    if (context.canPop()) {
      context.pop(result);
    } else {
      // If can't pop, go to home
      context.go(RoutePaths.home);
    }
  }

  /// Check if navigation can go back
  ///
  /// [context] - BuildContext for navigation
  static bool canGoBack(BuildContext context) {
    return context.canPop();
  }

  /// Navigate to checkout success with required parameters
  /// Uses typed CheckoutSuccessExtra for type-safe parameter passing
  ///
  /// [context] - BuildContext for navigation
  /// [txRef] - Transaction reference from payment
  /// [items] - List of cart items in the order
  /// [total] - Total order amount
  /// [orderId] - Optional order ID from database
  /// [paymentMethod] - Payment method used (e.g., 'chapa', 'telebirr')
  ///
  /// Requirements: 5.3, 5.5
  static void goToCheckoutSuccess(
    BuildContext context, {
    required String txRef,
    required List<CartItem> items,
    required double total,
    String? orderId,
    required String paymentMethod,
  }) {
    final extra = CheckoutSuccessExtra(
      txRef: txRef,
      items: items,
      total: total,
      orderId: orderId,
      paymentMethod: paymentMethod,
    );

    context.go(RoutePaths.checkoutSuccess, extra: extra);
  }

  /// Navigate to order details page with order ID
  ///
  /// [context] - BuildContext for navigation
  /// [orderId] - The order ID to display details for
  ///
  /// Requirements: 5.3
  static void goToOrderDetails(
    BuildContext context, {
    required String orderId,
  }) {
    final extra = OrderDetailsExtra(orderId: orderId);
    context.go(RoutePaths.orderDetails, extra: extra);
  }

  /// Navigate to login page
  /// Optionally preserves the intended destination for post-login redirect
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToLogin(BuildContext context) {
    context.go(RoutePaths.login);
  }

  /// Navigate to registration page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToRegister(BuildContext context) {
    context.go(RoutePaths.register);
  }

  /// Navigate to forgot password page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToForgotPassword(BuildContext context) {
    context.go(RoutePaths.forgotPassword);
  }

  /// Navigate to reset password page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToResetPassword(BuildContext context) {
    context.go(RoutePaths.resetPassword);
  }

  /// Navigate to home/landing page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToHome(BuildContext context) {
    context.go(RoutePaths.home);
  }

  /// Navigate to products page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToProducts(BuildContext context) {
    context.go(RoutePaths.products);
  }

  /// Navigate to checkout/cart page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToCheckout(BuildContext context) {
    context.go(RoutePaths.checkout);
  }

  /// Navigate to profile page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToProfile(BuildContext context) {
    context.go(RoutePaths.profile);
  }

  /// Navigate to contacts page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToContacts(BuildContext context) {
    context.go(RoutePaths.contacts);
  }

  /// Navigate to about page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToAbout(BuildContext context) {
    context.go(RoutePaths.about);
  }

  /// Navigate to admin page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToAdmin(BuildContext context) {
    context.go(RoutePaths.admin);
  }

  /// Navigate to reviews page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToReviews(BuildContext context) {
    context.go(RoutePaths.reviews);
  }

  /// Navigate to payment history page
  ///
  /// [context] - BuildContext for navigation
  ///
  /// Requirements: 5.1
  static void goToPaymentHistory(BuildContext context) {
    context.go(RoutePaths.paymentHistory);
  }

  /// Get the current route location
  ///
  /// [context] - BuildContext for navigation
  static String getCurrentLocation(BuildContext context) {
    return GoRouterState.of(context).matchedLocation;
  }

  /// Check if the current route matches a given path
  ///
  /// [context] - BuildContext for navigation
  /// [path] - Route path to check against
  static bool isCurrentRoute(BuildContext context, String path) {
    final currentLocation = getCurrentLocation(context);
    return currentLocation == path || currentLocation.startsWith('$path/');
  }
}
