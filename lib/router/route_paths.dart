/// Route path constants for type-safe navigation
/// These paths match the existing Route.dart implementation for backward compatibility
class RoutePaths {
  RoutePaths._();

  // Main routes (within NavigationShell)
  static const String home = '/';
  static const String products = '/Products';
  static const String checkout = '/checkout';
  static const String checkoutSuccess = '/checkout/success';
  static const String profile = '/profile';
  static const String contacts = '/contacts';
  static const String about = '/about';
  static const String admin = '/admin';
  static const String reviews = '/reviews';

  // Sub-page routes (outside NavigationShell bottom nav)
  static const String paymentHistory = '/payment-history';
  static const String orderDetails = '/order-details';

  // Authentication routes (outside NavigationShell)
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  /// List of all main navigation routes that should show bottom nav
  static const List<String> mainNavRoutes = [
    home,
    products,
    checkout,
    profile,
    contacts,
    about,
    admin,
    reviews,
  ];

  /// List of authentication routes that don't use NavigationShell
  /// Requirements: 7.1, 7.2
  static const List<String> authRoutes = [
    login,
    register,
    forgotPassword,
    resetPassword,
  ];

  /// List of sub-page routes that hide bottom navigation
  static const List<String> subPageRoutes = [
    paymentHistory,
    orderDetails,
    checkoutSuccess,
  ];

  /// List of routes that require authentication
  /// Requirements: 5.4
  static const List<String> protectedRoutes = [
    profile,
    admin,
    checkout,
    checkoutSuccess,
    paymentHistory,
    orderDetails,
  ];

  /// Check if a route is an auth route
  /// Requirements: 7.1, 7.2
  static bool isAuthRoute(String path) {
    return authRoutes.contains(path);
  }

  /// Check if a route is a sub-page (should hide bottom nav)
  static bool isSubPageRoute(String path) {
    return subPageRoutes.any((route) => path.startsWith(route));
  }

  /// Check if a route should show the navigation shell
  static bool shouldShowShell(String path) {
    return !isAuthRoute(path);
  }

  /// Check if a route requires authentication
  /// Requirements: 5.4
  static bool isProtectedRoute(String path) {
    return protectedRoutes.any((route) => path.startsWith(route));
  }
}
