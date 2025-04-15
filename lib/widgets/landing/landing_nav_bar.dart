import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/widgets/cart/cart_drawer.dart';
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black,
        border: Border(top: BorderSide(color: Colors.grey.shade800)),
      ),
      child: Row(
        children: [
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
          if (MediaQuery.of(context).size.width > 600) ...[
            const Spacer(),
            TabsWeb("Home", route: '/'),
            const SizedBox(width: 32),
            TabsWeb("Products", route: '/Products'),
            const SizedBox(width: 32),
            TabsWeb("Contacts", route: '/contacts'),
            const SizedBox(width: 32),
            TabsWeb("About", route: '/about'),
            const Spacer(),
          ],
          authState.when(
            loading:
                () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            error:
                (error, stack) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Text(
                    'Error',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
            data: (user) {
              if (user != null && user.emailConfirmedAt != null) {
                return userProfileAsync.when(
                  data:
                      (userProfile) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Text(
                              'Hi, ${userProfile?.fullName ?? 'User'}',
                              style: GoogleFonts.roboto(
                                color: Colors.red[200],
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 16),
                            if (userProfile?.role?.toLowerCase() ==
                                'admin') ...[
                              TabsWeb("Admin", route: '/admin'),
                              const SizedBox(width: 32),
                            ],
                            // Cart icon with badge
                            Stack(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.shopping_cart,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    _showCartDrawer(context, ref);
                                  },
                                  tooltip: 'Cart',
                                ),
                                if (cartItemCount > 0)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: Colors.red,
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
                            const SizedBox(width: 16),
                            // Profile icon
                            IconButton(
                              icon: const Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                if (context.mounted) {
                                  Navigator.pushNamed(context, '/profile');
                                }
                              },
                              tooltip: 'Profile',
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
                      (error, _) => const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12.0),
                        child: Text(
                          'Profile Error',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                );
              } else {
                return Row(
                  children: [
                    if (MediaQuery.of(context).size.width > 900)
                      TabsWeb("Login", route: '/login'),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (context.mounted) {
                          Navigator.pushNamed(context, '/register');
                        }
                      },
                      icon: const Icon(Icons.login, size: 18),
                      label: const Text('Sign Up'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.red.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  void _showCartDrawer(BuildContext context, WidgetRef ref) {
    // Verify the context is still valid and mounted
    if (!context.mounted) {
      print("Context not mounted in _showCartDrawer");
      return;
    }

    // Use addPostFrameCallback to avoid modifying provider during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Make sure cart is fetched for the current user
      if (context.mounted) {
        ref.read(cartProvider.notifier).fetchCart();
      }
    });

    // Show the drawer only if the scaffold is still accessible
    try {
      Scaffold.of(context).openEndDrawer();
    } catch (e) {
      print("Error opening drawer: $e");
      // Try alternate approach if Scaffold.of fails
      final scaffoldMessenger = ScaffoldMessenger.of(context);
      scaffoldMessenger.clearSnackBars();
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Opening cart...'),
          duration: Duration(milliseconds: 500),
        ),
      );

      // Use Navigator.of to find the nearest scaffold and open drawer
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.of(context).push(
            PageRouteBuilder(
              opaque: false,
              pageBuilder: (_, __, ___) => const CartDrawer(),
            ),
          );
        }
      });
    }
  }
}
