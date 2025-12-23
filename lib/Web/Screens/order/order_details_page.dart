import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/widgets/shared/app_drawer.dart';
import 'package:custom_ware_clothes/utils/responsive_utils.dart';
import 'package:custom_ware_clothes/utils/navigation_helper.dart';
import 'package:google_fonts/google_fonts.dart';

/// A page for displaying detailed order information
/// Accessed from payment history or order management
class OrderDetailsPage extends ConsumerWidget {
  final String orderId;

  const OrderDetailsPage({super.key, required this.orderId});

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

                // User is authenticated, show order details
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
              'Please log in to view order details.',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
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
          ],
        ),
      ),
    );
  }

  /// Build view for authenticated users
  Widget _buildAuthenticatedView(BuildContext context, bool isMobile) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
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
                            'Order Details',
                            style: GoogleFonts.oswald(
                              fontSize: isMobile ? 24 : 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          Text(
                            'Order ID: $orderId',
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
                const SizedBox(height: 24),

                // Order Details Content
                _buildOrderDetailsContent(context, isMobile),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build order details content
  Widget _buildOrderDetailsContent(BuildContext context, bool isMobile) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Information',
              style: GoogleFonts.oswald(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),

            // Placeholder content - this would be replaced with actual order data
            _buildInfoRow('Order ID', orderId),
            const SizedBox(height: 12),
            _buildInfoRow('Status', 'Processing'),
            const SizedBox(height: 12),
            _buildInfoRow('Order Date', 'Loading...'),
            const SizedBox(height: 12),
            _buildInfoRow('Total Amount', 'Loading...'),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            Text(
              'Order Items',
              style: GoogleFonts.oswald(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),

            // Placeholder for order items
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(
                child: Text(
                  'Order details are being loaded...\n\nThis page will be enhanced with full order information in a future update.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        () => NavigationHelper.goToPaymentHistory(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[200],
                      side: BorderSide(color: Colors.red[200]!),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('View Payment History'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => NavigationHelper.goToProducts(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[200],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Continue Shopping'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Build information row widget
  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            '$label:',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ),
        Expanded(child: Text(value, style: TextStyle(color: Colors.grey[700]))),
      ],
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
              'Error Loading Order',
              style: GoogleFonts.oswald(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load order details. Please try again.',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => NavigationHelper.goBack(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[200],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
