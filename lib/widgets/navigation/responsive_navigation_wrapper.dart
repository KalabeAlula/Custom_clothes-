import 'package:flutter/material.dart';
import 'package:custom_ware_clothes/widgets/navigation/mobile_shell.dart';

/// A wrapper widget that determines which navigation to show based on screen width.
///
/// This widget uses [LayoutBuilder] to detect the screen width and switches
/// between mobile navigation (MobileShell with BottomNavigationBar) and
/// web navigation (existing drawer/app bar) based on a 600-pixel threshold.
///
/// Requirements: 1.4, 5.1, 5.2, 5.3
class ResponsiveNavigationWrapper extends StatelessWidget {
  /// The child widget to display for web/desktop screens (width >= 600px).
  /// This should be the existing web navigation layout.
  final Widget child;

  /// Optional custom mobile widget. If not provided, uses [MobileShell].
  final Widget? mobileChild;

  /// The breakpoint width for switching between mobile and web navigation.
  /// Defaults to 600 pixels as per requirements.
  static const double mobileBreakpoint = 600.0;

  const ResponsiveNavigationWrapper({
    super.key,
    required this.child,
    this.mobileChild,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Check if screen width is below mobile breakpoint
        if (constraints.maxWidth < mobileBreakpoint) {
          // Show MobileShell with BottomNavigationBar for mobile screens
          return mobileChild ?? const MobileShell();
        }
        // Show existing web navigation for larger screens
        return child;
      },
    );
  }
}
