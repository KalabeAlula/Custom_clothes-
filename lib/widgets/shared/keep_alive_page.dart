import 'package:flutter/material.dart';

/// Wrapper widget that applies AutomaticKeepAliveClientMixin to preserve page state.
///
/// Use this for pages with expensive data loading or complex scroll states.
/// When wrapped with this widget, the page's state will be preserved when
/// navigating away and returning, including:
/// - Scroll positions
/// - Loaded data
/// - Form inputs
/// - Tab states
///
/// Example usage:
/// ```dart
/// KeepAlivePage(
///   child: MyExpensivePage(),
/// )
/// ```
class KeepAlivePage extends StatefulWidget {
  /// The child widget whose state should be preserved.
  final Widget child;

  const KeepAlivePage({required this.child, super.key});

  @override
  State<KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    // Required call for AutomaticKeepAliveClientMixin to work properly
    super.build(context);
    return widget.child;
  }
}
