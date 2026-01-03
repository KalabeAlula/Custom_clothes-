import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:custom_ware_clothes/services/csv_export_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'transaction_card.dart';

// Define a provider for all orders (not just user orders)
final allOrdersProvider = FutureProvider<List<custom.Order>>((ref) async {
  final orderViewModel = ref.read(orderViewModelProvider);
  return await orderViewModel.getAllOrders();
});

class TransactionsTab extends ConsumerStatefulWidget {
  const TransactionsTab({super.key});

  @override
  ConsumerState<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends ConsumerState<TransactionsTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'all';
  String _sortBy = 'date_desc';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<custom.Order> _filterAndSortOrders(List<custom.Order> orders) {
    var filtered =
        orders.where((order) {
          // Search filter
          if (_searchQuery.isNotEmpty) {
            final query = _searchQuery.toLowerCase();
            final matchesName = order.fullName.toLowerCase().contains(query);
            final matchesEmail = order.email.toLowerCase().contains(query);
            final matchesId = order.id.toLowerCase().contains(query);
            final matchesTxRef =
                (order.chapaTxRef?.toLowerCase().contains(query) ?? false) ||
                (order.teleBirrTxRef?.toLowerCase().contains(query) ?? false);
            if (!matchesName && !matchesEmail && !matchesId && !matchesTxRef) {
              return false;
            }
          }

          // Status filter
          if (_statusFilter != 'all' &&
              order.status.toLowerCase() != _statusFilter) {
            return false;
          }

          return true;
        }).toList();

    // Sort
    switch (_sortBy) {
      case 'date_desc':
        filtered.sort(
          (a, b) => (b.orderDate ?? DateTime(1970)).compareTo(
            a.orderDate ?? DateTime(1970),
          ),
        );
        break;
      case 'date_asc':
        filtered.sort(
          (a, b) => (a.orderDate ?? DateTime(1970)).compareTo(
            b.orderDate ?? DateTime(1970),
          ),
        );
        break;
      case 'amount_desc':
        filtered.sort((a, b) => b.totalPrice.compareTo(a.totalPrice));
        break;
      case 'amount_asc':
        filtered.sort((a, b) => a.totalPrice.compareTo(b.totalPrice));
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(allOrdersProvider)
        .when(
          data: (orders) => _buildContent(orders),
          loading: () => _buildLoadingState(),
          error: (error, stack) => _buildErrorState(error),
        );
  }

  Widget _buildContent(List<custom.Order> orders) {
    final filteredOrders = _filterAndSortOrders(orders);
    final stats = _calculateStats(orders);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(stats),
          const SizedBox(height: 16),
          _buildStatsCards(stats),
          const SizedBox(height: 16),
          _buildFiltersSection(),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.08),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child:
                  filteredOrders.isEmpty
                      ? _buildEmptyState()
                      : _buildTransactionsList(filteredOrders),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> stats) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaction History',
              style: GoogleFonts.roboto(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage and track all customer orders',
              style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
        Row(
          children: [
            _buildRefreshButton(),
            const SizedBox(width: 12),
            _buildExportButton(),
          ],
        ),
      ],
    );
  }

  Widget _buildRefreshButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ref.invalidate(allOrdersProvider),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.refresh, size: 18, color: Colors.grey[700]),
              const SizedBox(width: 8),
              Text(
                'Refresh',
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showExportDialog(),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.red[50],
            border: Border.all(color: Colors.red[200]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.download, size: 18, color: Colors.red[400]),
              const SizedBox(width: 8),
              Text(
                'Export',
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.red[400],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExportDialog() {
    final ordersAsync = ref.read(allOrdersProvider);
    ordersAsync.whenData((orders) {
      final filteredOrders = _filterAndSortOrders(orders);

      showDialog(
        context: context,
        builder:
            (context) => _ExportDialog(
              allOrders: orders,
              filteredOrders: filteredOrders,
              hasFilters: _searchQuery.isNotEmpty || _statusFilter != 'all',
            ),
      );
    });
  }

  Map<String, dynamic> _calculateStats(List<custom.Order> orders) {
    final totalRevenue = orders.fold<double>(
      0,
      (sum, order) =>
          order.paymentStatus.toLowerCase() == 'paid'
              ? sum + order.totalPrice
              : sum,
    );
    final completedOrders =
        orders.where((o) => o.status.toLowerCase() == 'completed').length;
    final pendingOrders =
        orders.where((o) => o.status.toLowerCase() == 'pending').length;
    final processingOrders =
        orders.where((o) => o.status.toLowerCase() == 'processing').length;

    return {
      'total': orders.length,
      'revenue': totalRevenue,
      'completed': completedOrders,
      'pending': pendingOrders,
      'processing': processingOrders,
    };
  }

  Widget _buildStatsCards(Map<String, dynamic> stats) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Orders',
            stats['total'].toString(),
            Icons.receipt_long,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Total Revenue',
            'ETB ${stats['revenue'].toStringAsFixed(2)}',
            Icons.attach_money,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Completed',
            stats['completed'].toString(),
            Icons.check_circle,
            Colors.teal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Pending',
            stats['pending'].toString(),
            Icons.hourglass_empty,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Processing',
            stats['processing'].toString(),
            Icons.sync,
            Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.08),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: _buildSearchField()),
          const SizedBox(width: 16),
          Expanded(flex: 1, child: _buildStatusDropdown()),
          const SizedBox(width: 16),
          Expanded(flex: 1, child: _buildSortDropdown()),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      decoration: InputDecoration(
        hintText: 'Search by name, email, order ID, or transaction ref...',
        hintStyle: GoogleFonts.roboto(color: Colors.grey[400], fontSize: 14),
        prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
        suffixIcon:
            _searchQuery.isNotEmpty
                ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[400]),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
                : null,
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.red[200]!, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildStatusDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _statusFilter,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
          style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[800]),
          items: const [
            DropdownMenuItem(value: 'all', child: Text('All Status')),
            DropdownMenuItem(value: 'completed', child: Text('Completed')),
            DropdownMenuItem(value: 'pending', child: Text('Pending')),
            DropdownMenuItem(value: 'processing', child: Text('Processing')),
            DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
          ],
          onChanged: (value) => setState(() => _statusFilter = value!),
        ),
      ),
    );
  }

  Widget _buildSortDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _sortBy,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
          style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[800]),
          items: const [
            DropdownMenuItem(value: 'date_desc', child: Text('Newest First')),
            DropdownMenuItem(value: 'date_asc', child: Text('Oldest First')),
            DropdownMenuItem(
              value: 'amount_desc',
              child: Text('Highest Amount'),
            ),
            DropdownMenuItem(value: 'amount_asc', child: Text('Lowest Amount')),
          ],
          onChanged: (value) => setState(() => _sortBy = value!),
        ),
      ),
    );
  }

  Widget _buildTransactionsList(List<custom.Order> orders) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return TransactionCard(
          order: orders[index],
          onTap: () => _showOrderDetails(orders[index]),
        );
      },
    );
  }

  void _showOrderDetails(custom.Order order) {
    showDialog(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: 500,
              constraints: const BoxConstraints(maxHeight: 600),
              child: _OrderDetailsDialog(order: order),
            ),
          ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty || _statusFilter != 'all'
                ? 'No transactions match your filters'
                : 'No transactions found',
            style: GoogleFonts.roboto(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty || _statusFilter != 'all'
                ? 'Try adjusting your search or filter criteria'
                : 'Transactions will appear here once orders are placed',
            style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[500]),
          ),
          if (_searchQuery.isNotEmpty || _statusFilter != 'all') ...[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _statusFilter = 'all';
                });
              },
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear Filters'),
              style: TextButton.styleFrom(foregroundColor: Colors.red[300]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            'Loading transactions...',
            style: GoogleFonts.roboto(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              'Failed to load transactions',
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
              onPressed: () => ref.invalidate(allOrdersProvider),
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

class _OrderDetailsDialog extends StatelessWidget {
  final custom.Order order;

  const _OrderDetailsDialog({required this.order});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDialogHeader(context),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection('Customer Information', [
                  _buildDetailRow(Icons.person, 'Name', order.fullName),
                  _buildDetailRow(Icons.email, 'Email', order.email),
                  _buildDetailRow(
                    Icons.location_on,
                    'Address',
                    order.shippingAddress ?? 'Not provided',
                  ),
                ]),
                const SizedBox(height: 20),
                _buildSection('Order Details', [
                  _buildDetailRow(Icons.tag, 'Order ID', order.id),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Date',
                    _formatDate(order.orderDate),
                  ),
                  _buildDetailRow(
                    Icons.shopping_bag,
                    'Items',
                    '${order.items.length} item(s)',
                  ),
                ]),
                const SizedBox(height: 20),
                _buildSection('Payment Information', [
                  _buildDetailRow(
                    Icons.attach_money,
                    'Total',
                    'ETB ${order.totalPrice.toStringAsFixed(2)}',
                  ),
                  _buildDetailRow(Icons.payment, 'Method', order.paymentMethod),
                  _buildDetailRow(
                    Icons.receipt,
                    'Tx Ref',
                    order.chapaTxRef ?? order.teleBirrTxRef ?? 'N/A',
                  ),
                ]),
                const SizedBox(height: 20),
                _buildItemsList(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDialogHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order Details',
                style: GoogleFonts.roboto(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '#${order.id}',
                style: GoogleFonts.robotoMono(
                  fontSize: 14,
                  color: Colors.red[300],
                ),
              ),
            ],
          ),
          Row(
            children: [
              _buildStatusBadge(order.status),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
                color: Colors.grey[600],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.roboto(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.roboto(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[500]),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: GoogleFonts.roboto(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.roboto(fontSize: 13, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Order Items',
          style: GoogleFonts.roboto(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 12),
        ...order.items.map(
          (item) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.name,
                    style: GoogleFonts.roboto(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    item.size,
                    style: GoogleFonts.roboto(fontSize: 11),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: item.color,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'x${item.quantity}',
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[400],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _ExportDialog extends StatefulWidget {
  final List<custom.Order> allOrders;
  final List<custom.Order> filteredOrders;
  final bool hasFilters;

  const _ExportDialog({
    required this.allOrders,
    required this.filteredOrders,
    required this.hasFilters,
  });

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  bool _exportFiltered = true;
  bool _detailedExport = false;
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    final ordersToExport =
        _exportFiltered ? widget.filteredOrders : widget.allOrders;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Export Transactions',
                  style: GoogleFonts.roboto(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                  color: Colors.grey[600],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Export scope option
            if (widget.hasFilters) ...[
              Text(
                'Export Scope',
                style: GoogleFonts.roboto(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              _buildOptionTile(
                title: 'Filtered transactions',
                subtitle:
                    '${widget.filteredOrders.length} orders matching current filters',
                value: true,
                groupValue: _exportFiltered,
                onChanged: (value) => setState(() => _exportFiltered = value!),
              ),
              _buildOptionTile(
                title: 'All transactions',
                subtitle: '${widget.allOrders.length} total orders',
                value: false,
                groupValue: _exportFiltered,
                onChanged: (value) => setState(() => _exportFiltered = value!),
              ),
              const SizedBox(height: 16),
            ],

            // Export format option
            Text(
              'Export Format',
              style: GoogleFonts.roboto(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            _buildOptionTile(
              title: 'Summary (one row per order)',
              subtitle: 'Basic order information',
              value: false,
              groupValue: _detailedExport,
              onChanged: (value) => setState(() => _detailedExport = value!),
            ),
            _buildOptionTile(
              title: 'Detailed (one row per item)',
              subtitle: 'Includes individual item details',
              value: true,
              groupValue: _detailedExport,
              onChanged: (value) => setState(() => _detailedExport = value!),
            ),

            const SizedBox(height: 24),

            // Export info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: Colors.blue[600]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Exporting ${ordersToExport.length} orders as CSV file',
                      style: GoogleFonts.roboto(
                        fontSize: 13,
                        color: Colors.blue[800],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.roboto(color: Colors.grey[600]),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed:
                      _isExporting
                          ? null
                          : () => _performExport(ordersToExport),
                  icon:
                      _isExporting
                          ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Icon(Icons.download, size: 18),
                  label: Text(_isExporting ? 'Exporting...' : 'Export CSV'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[400],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required String title,
    required String subtitle,
    required bool value,
    required bool groupValue,
    required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: [
            Radio<bool>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: Colors.red[400],
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.roboto(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[800],
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.roboto(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _performExport(List<custom.Order> orders) async {
    if (orders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No transactions to export'),
          backgroundColor: Colors.orange[400],
        ),
      );
      return;
    }

    setState(() => _isExporting = true);

    try {
      final csvContent =
          _detailedExport
              ? CsvExportService.generateDetailedCsv(orders)
              : CsvExportService.generateCsv(orders);

      final timestamp = DateTime.now().toIso8601String().split('T')[0];
      final filename =
          'transactions_${_detailedExport ? 'detailed_' : ''}$timestamp.csv';

      final success = await CsvExportService.downloadCsv(csvContent, filename);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Successfully exported ${orders.length} transactions'
                  : 'Export completed - check your downloads',
            ),
            backgroundColor: Colors.green[400],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red[400],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }
}
