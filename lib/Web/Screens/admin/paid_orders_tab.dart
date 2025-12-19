import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/Provider/order_providers.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_order_card.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/logo_preview_dialog.dart';

/// Tab widget that displays only paid orders with their associated custom logos.
/// Uses paidOrdersWithLogosProvider to fetch data.
///
/// Requirements: 1.2, 5.1
class PaidOrdersTab extends ConsumerWidget {
  const PaidOrdersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paidOrdersAsync = ref.watch(paidOrdersWithLogosProvider);

    return paidOrdersAsync.when(
      data: (paidOrders) => _buildContent(context, ref, paidOrders),
      loading: () => _buildLoadingState(),
      error: (error, stack) => _buildErrorState(context, ref, error),
    );
  }

  /// Builds the main content with the list of paid orders
  Widget _buildContent(BuildContext context, WidgetRef ref, List paidOrders) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.1),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(paidOrders.length),
            Expanded(
              child:
                  paidOrders.isEmpty
                      ? _buildEmptyState()
                      : _buildOrdersList(context, paidOrders),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the header section with title and order count
  Widget _buildHeader(int orderCount) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Paid Orders',
            style: GoogleFonts.roboto(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red[200],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Text(
              '$orderCount orders',
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.green[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the scrollable list of paid order cards
  Widget _buildOrdersList(BuildContext context, List paidOrders) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: paidOrders.length,
      itemBuilder: (context, index) {
        final paidOrder = paidOrders[index];
        return PaidOrderCard(
          paidOrder: paidOrder,
          onLogoTap:
              paidOrder.hasLogo
                  ? () => LogoPreviewDialog.show(context, paidOrder.logo!)
                  : null,
        );
      },
    );
  }

  /// Builds the empty state when no paid orders exist
  /// Requirement: 1.2
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No paid orders available',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Orders with completed payments will appear here',
            style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  /// Builds the loading indicator while fetching data
  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Loading paid orders...',
            style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  /// Builds the error state with retry button
  Widget _buildErrorState(BuildContext context, WidgetRef ref, Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Failed to load paid orders',
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(paidOrdersWithLogosProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[300],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
