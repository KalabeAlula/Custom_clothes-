import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final currentUserAsync = ref.watch(currentUserProvider);
    return Drawer(
      child: Container(
        color: Colors.white,
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.red[200]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset('assets/logo-transparent.png', width: 40),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Custom Ware Clothes',
                            style: GoogleFonts.roboto(
                              color: Colors.red[200],
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Custom Ware Clothes',
                      style: GoogleFonts.roboto(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.home,
                title: 'Home',
                onTap: () => Navigator.pushNamed(context, '/'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.shopping_bag,
                title: 'Products',
                onTap: () => Navigator.pushNamed(context, '/Products'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.star,
                title: 'Reviews',
                onTap: () => Navigator.pushNamed(context, '/reviews'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.contact_mail,
                title: 'Contacts',
                onTap: () => Navigator.pushNamed(context, '/contacts'),
              ),
              _buildDrawerItem(
                context: context,
                icon: Icons.info,
                title: 'About',
                onTap: () => Navigator.pushNamed(context, '/about'),
              ),

              // Authentication-aware navigation items
              authState.when(
                data: (user) {
                  if (user != null && user.emailConfirmedAt != null) {
                    // Authenticated user items
                    return Column(
                      children: [
                        const Divider(),
                        _buildDrawerItem(
                          context: context,
                          icon: Icons.person,
                          title: 'Profile',
                          onTap: () => Navigator.pushNamed(context, '/profile'),
                        ),
                        _buildDrawerItem(
                          context: context,
                          icon: Icons.receipt_long,
                          title: 'Payment History',
                          onTap:
                              () => Navigator.pushNamed(
                                context,
                                '/payment-history',
                              ),
                        ),
                        // Show admin option if user is admin
                        currentUserAsync.when(
                          data: (userProfile) {
                            if (userProfile?.role?.toLowerCase() == 'admin') {
                              return _buildDrawerItem(
                                context: context,
                                icon: Icons.admin_panel_settings,
                                title: 'Admin',
                                onTap:
                                    () =>
                                        Navigator.pushNamed(context, '/admin'),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        const Divider(),
                        _buildDrawerItem(
                          context: context,
                          icon: Icons.logout,
                          title: 'Logout',
                          onTap: () {
                            ref.read(logoutProvider)();
                            Navigator.pushReplacementNamed(context, '/');
                          },
                        ),
                      ],
                    );
                  } else {
                    // Unauthenticated user items
                    return Column(
                      children: [
                        const Divider(),
                        _buildDrawerItem(
                          context: context,
                          icon: Icons.login,
                          title: 'Login',
                          onTap: () => Navigator.pushNamed(context, '/login'),
                        ),
                        _buildDrawerItem(
                          context: context,
                          icon: Icons.person_add,
                          title: 'Sign Up',
                          onTap:
                              () => Navigator.pushNamed(context, '/register'),
                        ),
                      ],
                    );
                  }
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.red[200]),
      title: Text(
        title,
        style: GoogleFonts.roboto(color: Colors.black, fontSize: 16),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}
