import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/LoginWeb.dart';
import 'package:custom_ware_clothes/Web/Screens/auth/Signup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../shared/custom_widget.dart';

class LandingNavBar extends ConsumerWidget {
  const LandingNavBar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!context.mounted) return const SizedBox.shrink();
    final authState = ref.watch(authStateProvider);
    final userProfileAsync = ref.watch(currentUserProvider);
    final cartItems = ref.watch(cartProvider);
    final cartItemCount = cartItems.fold(0, (sum, item) => sum + item.quantity);

    // Get screen width for responsive layout
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;
    final isDesktop = screenWidth >= 1024;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      // Use a column for narrower devices to avoid overflow
      child:
          isMobile
              ? Column(
                children: [
                  // Top row with logo and menu button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Logo section
                      Row(
                        children: [
                          Image.asset('assets/logo-transparent.png', width: 40),
                          const SizedBox(width: 8),
                          Text(
                            'CWC',
                            style: GoogleFonts.roboto(
                              fontWeight: FontWeight.bold,
                              color: Colors.red[200],
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),

                      // Auth section for mobile
                      _buildAuthSection(
                        context,
                        ref,
                        authState,
                        userProfileAsync,
                        cartItemCount,
                        isMobile,
                        isDesktop,
                      ),
                    ],
                  ),
                ],
              )
              : Row(
                children: [
                  // Logo section
                  Row(
                    children: [
                      Image.asset('assets/logo-transparent.png', width: 40),
                      const SizedBox(width: 8),
                      Text(
                        'CWC',
                        style: GoogleFonts.roboto(
                          fontWeight: FontWeight.bold,
                          color: Colors.red[200],
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),

                  // Navigation tabs - only shown on tablet and desktop
                  if (isTablet || isDesktop) ...[
                    const Spacer(),
                    Flexible(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TabsWeb("Home", route: '/'),
                            SizedBox(width: isDesktop ? 32 : 16),
                            TabsWeb("Products", route: '/Products'),
                            SizedBox(width: isDesktop ? 32 : 16),
                            TabsWeb("Reviews", route: '/reviews'),
                            SizedBox(width: isDesktop ? 32 : 16),
                            TabsWeb("Contacts", route: '/contacts'),
                            SizedBox(width: isDesktop ? 32 : 16),
                            TabsWeb("About", route: '/about'),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],

                  // Auth section
                  _buildAuthSection(
                    context,
                    ref,
                    authState,
                    userProfileAsync,
                    cartItemCount,
                    isMobile,
                    isDesktop,
                  ),
                ],
              ),
    );
  }

  Widget _buildAuthSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue authState,
    AsyncValue userProfileAsync,
    int cartItemCount,
    bool isMobile,
    bool isDesktop,
  ) {
    return authState.when(
      loading:
          () => const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      error:
          (error, stack) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text('Error', style: TextStyle(color: Colors.red[200])),
          ),
      data: (user) {
        if (user != null && user.emailConfirmedAt != null) {
          return userProfileAsync.when(
            data:
                (userProfile) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isDesktop)
                        Flexible(
                          child: Text(
                            'Hi, ${userProfile?.fullName ?? 'User'}',
                            style: GoogleFonts.roboto(
                              color: Colors.red[200],
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if (isDesktop) const SizedBox(width: 16),
                      if (isDesktop &&
                          userProfile?.role?.toLowerCase() == 'admin') ...[
                        TabsWeb("Admin", route: '/admin'),
                        const SizedBox(width: 16),
                      ],
                      // Cart icon with badge
                      Stack(
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.shopping_cart,
                              color: Colors.red[200],
                            ),
                            onPressed: () {
                              _showCartDrawer(context, ref);
                            },
                            tooltip: 'Cart',
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          if (cartItemCount > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.red[200],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  '$cartItemCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 4),
                      // Profile icon
                      IconButton(
                        icon: Icon(Icons.person, color: Colors.red[200]),
                        onPressed: () {
                          if (context.mounted) {
                            Navigator.pushNamed(context, '/profile');
                          }
                        },
                        tooltip: 'Profile',
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                        padding: EdgeInsets.zero,
                      ),

                      // Menu button for mobile
                      if (isMobile)
                        IconButton(
                          icon: Icon(Icons.menu, color: Colors.red[200]),
                          onPressed: () {
                            Scaffold.of(context).openDrawer();
                          },
                          tooltip: 'Menu',
                          constraints: const BoxConstraints(
                            minWidth: 40,
                            minHeight: 40,
                          ),
                          padding: EdgeInsets.zero,
                        ),
                    ],
                  ),
                ),
            loading:
                () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            error:
                (error, _) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    'Profile Error',
                    style: TextStyle(color: Colors.red[200]),
                  ),
                ),
          );
        } else {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isDesktop)
                TextButton(
                  onPressed: () {
                    print(
                      "Direct login button pressed from landing_nav_bar.dart",
                    );
                    // Directly navigate to login page with MaterialPageRoute to bypass any nested navigators
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => const LoginPage(),
                      ),
                    );
                  },
                  child: Text(
                    "Login",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontFamily: 'Mona Sans',
                    ),
                  ),
                ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  print(
                    "Direct sign up button pressed from landing_nav_bar.dart",
                  );
                  // Directly navigate to registration page with MaterialPageRoute to bypass any nested navigators
                  Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute(
                      builder: (context) => const RegistrationPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.login, size: 16),
                label: Text(isDesktop ? 'Sign Up' : ''),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.red[200],
                  backgroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding:
                      isDesktop
                          ? const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          )
                          : const EdgeInsets.all(8),
                ),
              ),

              // Menu button for mobile when not logged in
              if (isMobile)
                IconButton(
                  icon: Icon(Icons.menu, color: Colors.red[200]),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  tooltip: 'Menu',
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  padding: EdgeInsets.zero,
                ),
            ],
          );
        }
      },
    );
  }

  void _showCartDrawer(BuildContext context, WidgetRef ref) {
    // Verify the context is still valid and mounted
    if (!context.mounted) {
      print("Context not mounted in _showCartDrawer");
      return;
    }

    // First invalidate cart provider and fetch fresh data
    ref.invalidate(cartProvider);

    // Use addPostFrameCallback to avoid modifying provider during build
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Make sure cart is fetched for the current user
      if (context.mounted) {
        // Wait for cart to be fetched before opening drawer
        await ref.read(cartProvider.notifier).fetchCart();

        // Now show the drawer
        if (context.mounted) {
          try {
            // Use Navigator.of(context, rootNavigator: true) to find the root navigator
            // This will help us access the Scaffold from CartDrawerWrapper
            final ScaffoldState? scaffoldState = Scaffold.maybeOf(
              Navigator.of(context, rootNavigator: true).context,
            );

            if (scaffoldState != null) {
              scaffoldState.openEndDrawer();
            } else {
              print("No root Scaffold found");
              // Fallback to the nearest scaffold if root scaffold not found
              try {
                Scaffold.of(context).openEndDrawer();
              } catch (e) {
                print("Error with fallback approach: $e");
              }
            }
          } catch (e) {
            print("Error opening drawer: $e");
            // Try alternate approach if the above fails
            try {
              // Try to find the nearest scaffold
              final scaffold = Scaffold.maybeOf(context);
              if (scaffold != null) {
                scaffold.openEndDrawer();
              } else {
                print("No Scaffold ancestor found");
              }
            } catch (e2) {
              print("Error with fallback approach: $e2");
            }
          }
        }
      }
    });
  }
}
