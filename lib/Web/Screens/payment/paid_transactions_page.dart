import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';
import 'package:custom_ware_clothes/widgets/payment/paid_transactions_tab.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';
import 'package:custom_ware_clothes/utils/navigation_helper.dart';
import 'package:google_fonts/google_fonts.dart';

/// A full-page screen for displaying user payment history
/// Provides authentication checks and responsive design
class PaidTransactionsPage extends ConsumerWidget {
  const PaidTransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    // Check if we're in mobile view - hide drawer since bottom nav bar handles navigation
    final isMobileNav = ResponsiveUtils.isMobile(context);

    return Scaffold(
      backgroundColor: Colors.white,
      // Only show drawer on desktop - mobile uses bottom nav bar
      drawer: isMobileNav ? null : const AppDrawer(),
      body: Column(
        children: [
          // LandingNavBar removed - NavigationShell provides the top nav bar for desktop
          Expanded(
            child: authState.when(
              data: (user) {
                // Check if user is authenticated and email is confirmed
                if (user == null || user.emailConfirmedAt == null) {
                  return _buildUnauthenticatedView(context);
                }

                // User is authenticated, show payment history
                return _buildAuthenticatedView(context, isMobile);
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildErrorView(context, error),
            ),
          ),
        ],
      ),
    );
  }

  /// Build view for unauthenticated users
  Widget _buildUnauthenticatedView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'Authentication Required',
              style: GoogleFonts.oswald(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Please log in to view your payment history and transaction details.',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => NavigationHelper.goToLogin(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[200],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Log In'),
                ),
                const SizedBox(width: 16),
                OutlinedButton(
                  onPressed: () => NavigationHelper.goToRegister(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red[200],
                    side: BorderSide(color: Colors.red[200]!),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('Sign Up'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build view for authenticated users
  Widget _buildAuthenticatedView(BuildContext context, bool isMobile) {
    // Calculate available height for the transactions list
    // Account for nav bar, header, and padding
    final screenHeight = MediaQuery.of(context).size.height;
    final availableHeight = screenHeight - (isMobile ? 280 : 200);

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page Header
                Row(
                  children: [
                    IconButton(
                      onPressed: () => NavigationHelper.goBack(context),
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Back',
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Payment History',
                            style: GoogleFonts.oswald(
                              fontSize: isMobile ? 20 : 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          if (!isMobile)
                            Text(
                              'View and manage your completed transactions',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: isMobile ? 16 : 24),

                // Payment History Content
                SizedBox(
                  height: availableHeight > 300 ? availableHeight : 300,
                  child: const PaidTransactionsTab(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build error view
  Widget _buildErrorView(BuildContext context, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
            const SizedBox(height: 24),
            Text(
              'Authentication Error',
              style: GoogleFonts.oswald(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to verify your authentication status. Please try refreshing the page.',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => NavigationHelper.goToHome(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[200],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
