import 'package:flutter_riverpod/flutter_riverpod.dart';

/// StateProvider for tracking the selected navigation index in the mobile bottom navigation bar.
/// Default index is 0 (Home).
final mobileNavIndexProvider = StateProvider<int>((ref) => 0);
