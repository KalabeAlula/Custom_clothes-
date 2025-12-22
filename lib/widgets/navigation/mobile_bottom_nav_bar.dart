import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/model/navigation_item.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';

/// A mobile bottom navigation bar widget with cart badge support.
///
/// This widget displays a BottomNavigationBar with navigation items
/// defined in [navigationItems] and shows a badge on the cart icon
/// when there are items in the cart.
///
/// Theme Integration:
/// - Uses theme's primary color for selected items
/// - Uses theme's color scheme for consistent styling
/// - Responds to theme changes (light/dark mode)
/// - Applies appropriate elevation and shadow
///
/// Requirements: 3.1, 3.3, 3.4
class MobileBottomNavBar extends ConsumerWidget {
  /// The currently selected navigation index.
  final int selectedIndex;

  /// Callback when a navigation item is tapped.
  final ValueChanged<int> onItemTapped;

  const MobileBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch cart state for badge count
    final cartItems = ref.watch(cartProvider);
    final cartItemCount = cartItems.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    // Get theme colors for consistent styling
    // Requirements: 3.1, 3.4 - Use app's primary color scheme and respond to theme changes
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Primary color for selected items - uses theme's primary color (Colors.red[200])
    final selectedColor = colorScheme.primary;

    // Unselected color - adapts to theme brightness
    final unselectedColor =
        theme.brightness == Brightness.dark
            ? Colors.grey[400]
            : Colors.grey[600];

    // Background color - uses theme's surface color
    final backgroundColor = colorScheme.surface;

    // Badge color - slightly darker than primary for visibility
    final badgeColor = Colors.red[400];

    return Container(
      // Add shadow/elevation effect for visual distinction from content
      // Requirements: 3.3 - Appropriate elevation/shadow to distinguish from content
      decoration: BoxDecoration(
        color: backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: selectedIndex,
          onTap: onItemTapped,
          // Theme-aware colors
          // Requirements: 3.1 - Use app's primary color scheme for active items
          selectedItemColor: selectedColor,
          unselectedItemColor: unselectedColor,
          // Requirements: 3.2 - Display both icons and labels
          showUnselectedLabels: true,
          showSelectedLabels: true,
          // Background color from theme
          backgroundColor: backgroundColor,
          // Elevation set to 0 since we're using custom shadow via Container
          elevation: 0,
          // Selected label style for better visibility
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 12,
          ),
          items:
              navigationItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isSelected = index == selectedIndex;

                // Build the icon widget, with badge for cart
                Widget iconWidget = Icon(
                  isSelected ? item.activeIcon : item.icon,
                );

                // Add badge to cart item when cart has items
                // Requirements: 4.1, 4.2, 4.3 - Cart badge display
                if (item.label == 'Cart' && cartItemCount > 0) {
                  iconWidget = Badge(
                    label: Text(
                      cartItemCount > 99 ? '99+' : cartItemCount.toString(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: badgeColor,
                    child: iconWidget,
                  );
                }

                return BottomNavigationBarItem(
                  icon: iconWidget,
                  label: item.label,
                );
              }).toList(),
        ),
      ),
    );
  }
}
