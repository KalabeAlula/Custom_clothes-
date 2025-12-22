import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/widgets/navigation/mobile_bottom_nav_bar.dart';
import 'package:custom_ware_clothes/Provider/mobile_nav_provider.dart';
import 'package:custom_ware_clothes/Web/Screens/Landing/LandingPageWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/products/customizable_product_page.dart';
import 'package:custom_ware_clothes/Web/Screens/checkout/checkout_page.dart';
import 'package:custom_ware_clothes/Web/Screens/profile/profile_page.dart';
import 'package:custom_ware_clothes/Web/Screens/contact/contact_page.dart';
import 'package:custom_ware_clothes/Web/Screens/about/about_page.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';

/// A shell widget that provides the bottom navigation bar for mobile devices.
///
/// This widget wraps the main content pages in an [IndexedStack] to preserve
/// page state when switching between navigation items. The bottom navigation
/// bar is integrated at the bottom of the scaffold.
///
/// Theme Integration:
/// - Uses theme's scaffold background color
/// - Passes theme context to child widgets
/// - Ensures consistent styling across all pages
///
/// Requirements: 1.1, 1.2, 2.1, 2.2, 2.4, 3.1, 3.3, 3.4
class MobileShell extends ConsumerStatefulWidget {
  const MobileShell({super.key});

  @override
  ConsumerState<MobileShell> createState() => _MobileShellState();
}

class _MobileShellState extends ConsumerState<MobileShell> {
  /// List of pages corresponding to each navigation item.
  /// Order matches navigationItems: Home, Products, Cart, Profile
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Initialize pages - these are kept alive via IndexedStack
    // Each page is wrapped with CartDrawerWrapper to provide cart functionality
    // Order matches navigationItems: Home, Products, Cart, Contact, About, Profile
    _pages = const [
      _MobileHomePage(),
      _MobileProductsPage(),
      _MobileCartPage(),
      _MobileContactPage(),
      _MobileAboutPage(),
      _MobileProfilePage(),
    ];
  }

  /// Handles navigation item tap by updating the selected index.
  void _onItemTapped(int index) {
    // Validate index is within bounds
    if (index < 0 || index >= _pages.length) {
      // Default to Home (index 0) for invalid indices
      ref.read(mobileNavIndexProvider.notifier).state = 0;
      return;
    }
    ref.read(mobileNavIndexProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    // Watch the current navigation index
    final selectedIndex = ref.watch(mobileNavIndexProvider);

    // Ensure selectedIndex is valid
    final validIndex = selectedIndex.clamp(0, _pages.length - 1);

    // Get theme for consistent styling
    // Requirements: 3.1, 3.4 - Theme consistency
    final theme = Theme.of(context);

    return Scaffold(
      // Use theme's scaffold background color for consistency
      backgroundColor: theme.scaffoldBackgroundColor,
      // Use IndexedStack to preserve page state when switching tabs
      // This ensures scroll positions and other state are maintained
      body: IndexedStack(index: validIndex, children: _pages),
      // Integrate the bottom navigation bar
      // The MobileBottomNavBar handles its own theme integration
      bottomNavigationBar: MobileBottomNavBar(
        selectedIndex: validIndex,
        onItemTapped: _onItemTapped,
      ),
      // Provide cart drawer access via end drawer
      endDrawer: const CartDrawer(),
    );
  }
}

/// Mobile-optimized Home page wrapper.
/// Wraps the LandingPageWeb for use within the MobileShell.
/// The page works within IndexedStack to preserve scroll position.
class _MobileHomePage extends StatelessWidget {
  const _MobileHomePage();

  @override
  Widget build(BuildContext context) {
    // LandingPageWeb has its own Scaffold, which works within IndexedStack
    // The MobileShell's Scaffold provides the bottom nav bar
    return const LandingPageWeb();
  }
}

/// Mobile-optimized Products page wrapper.
/// Wraps the CustomizableProductPage for use within the MobileShell.
/// The page works within IndexedStack to preserve scroll position.
class _MobileProductsPage extends StatelessWidget {
  const _MobileProductsPage();

  @override
  Widget build(BuildContext context) {
    return const CustomizableProductPage();
  }
}

/// Mobile-optimized Cart page wrapper.
/// Wraps the CheckoutPage for use within the MobileShell.
/// The page works within IndexedStack to preserve scroll position.
class _MobileCartPage extends StatelessWidget {
  const _MobileCartPage();

  @override
  Widget build(BuildContext context) {
    return const CheckoutPage();
  }
}

/// Mobile-optimized Profile page wrapper.
/// Wraps the ProfilePage for use within the MobileShell.
/// The page works within IndexedStack to preserve scroll position.
class _MobileProfilePage extends StatelessWidget {
  const _MobileProfilePage();

  @override
  Widget build(BuildContext context) {
    return const ProfilePage();
  }
}

/// Mobile-optimized Contact page wrapper.
/// Wraps the ContactPage for use within the MobileShell.
/// The page works within IndexedStack to preserve scroll position.
class _MobileContactPage extends StatelessWidget {
  const _MobileContactPage();

  @override
  Widget build(BuildContext context) {
    return const ContactPage();
  }
}

/// Mobile-optimized About page wrapper.
/// Wraps the AboutPage for use within the MobileShell.
/// The page works within IndexedStack to preserve scroll position.
class _MobileAboutPage extends StatelessWidget {
  const _MobileAboutPage();

  @override
  Widget build(BuildContext context) {
    return const AboutPage();
  }
}
