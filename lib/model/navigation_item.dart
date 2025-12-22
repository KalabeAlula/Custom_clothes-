import 'package:flutter/material.dart';

/// Model class representing a navigation item in the bottom navigation bar.
class NavigationItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;

  const NavigationItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });
}

/// Const list of navigation items for the mobile bottom navigation bar.
const List<NavigationItem> navigationItems = [
  NavigationItem(
    label: 'Home',
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
    route: '/',
  ),
  NavigationItem(
    label: 'Products',
    icon: Icons.shopping_bag_outlined,
    activeIcon: Icons.shopping_bag,
    route: '/Products',
  ),
  NavigationItem(
    label: 'Cart',
    icon: Icons.shopping_cart_outlined,
    activeIcon: Icons.shopping_cart,
    route: '/cart',
  ),
  NavigationItem(
    label: 'Contact',
    icon: Icons.mail_outlined,
    activeIcon: Icons.mail,
    route: '/contacts',
  ),
  NavigationItem(
    label: 'About',
    icon: Icons.info_outlined,
    activeIcon: Icons.info,
    route: '/about',
  ),
  NavigationItem(
    label: 'Profile',
    icon: Icons.person_outlined,
    activeIcon: Icons.person,
    route: '/profile',
  ),
];
