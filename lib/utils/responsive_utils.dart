import 'package:flutter/material.dart';

/// Utility class for responsive layout helpers.
class ResponsiveUtils {
  /// The breakpoint width for switching between mobile and desktop layouts.
  /// Matches the breakpoint used in ResponsiveNavigationWrapper.
  static const double mobileBreakpoint = 600.0;

  /// Returns true if the current screen width is below the mobile breakpoint.
  /// Use this to conditionally show/hide UI elements based on screen size.
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }

  /// Returns true if the current screen width is at or above the mobile breakpoint.
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= mobileBreakpoint;
  }
}
