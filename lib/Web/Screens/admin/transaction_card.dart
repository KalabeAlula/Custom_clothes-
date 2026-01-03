import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Modern transaction card widget for displaying order information
/// in the admin transactions tab.
class TransactionCard extends StatelessWidget {
  final custom.Order order;
  final VoidCallback? onTap;

  const TransactionCard({super.key, required this.order, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              children: [
                _buildMainRow(),
                const SizedBox(height: 12),
                _buildDetailsRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainRow() {
    return Row(
      children: [
        _buildOrderIcon(),
        const SizedBox(width: 16),
        Expanded(child: _buildCustomerInfo()),
        _buildAmountSection(),
      ],
    );
  }

  Widget _buildOrderIcon() {
    final isPaid = order.paymentStatus.toLowerCase() == 'paid';
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isPaid ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        isPaid ? Icons.check_circle : Icons.hourglass_empty,
        color: isPaid ? Colors.green[400] : Colors.orange[400],
        size: 24,
      ),
    );
  }

  Widget _buildCustomerInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                order.fullName,
                style: GoogleFonts.roboto(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _buildStatusBadge(order.status),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          order.email,
          style: GoogleFonts.roboto(fontSize: 13, color: Colors.grey[600]),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    final color = _getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.roboto(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildAmountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'ETB ${order.totalPrice.toStringAsFixed(2)}',
          style: GoogleFonts.roboto(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 4),
        _buildPaymentStatusBadge(),
      ],
    );
  }

  Widget _buildPaymentStatusBadge() {
    final isPaid = order.paymentStatus.toLowerCase() == 'paid';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isPaid ? Colors.green[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPaid ? Colors.green[200]! : Colors.orange[200]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaid ? Icons.check : Icons.schedule,
            size: 12,
            color: isPaid ? Colors.green[600] : Colors.orange[600],
          ),
          const SizedBox(width: 4),
          Text(
            isPaid ? 'PAID' : 'UNPAID',
            style: GoogleFonts.roboto(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: isPaid ? Colors.green[600] : Colors.orange[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsRow() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Row(
        children: [
          _buildDetailItem(Icons.tag, 'Order ID', '#${_truncateId(order.id)}'),
          _buildDivider(),
          _buildDetailItem(
            Icons.calendar_today,
            'Date',
            _formatDate(order.orderDate),
          ),
          _buildDivider(),
          _buildDetailItem(
            Icons.shopping_bag,
            'Items',
            '${order.items.length}',
          ),
          _buildDivider(),
          _buildDetailItem(Icons.payment, 'Method', order.paymentMethod),
          _buildDivider(),
          Expanded(
            child: _buildDetailItem(
              Icons.receipt,
              'Tx Ref',
              _truncateTxRef(order.chapaTxRef ?? order.teleBirrTxRef),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[400]),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.roboto(
                  fontSize: 10,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(width: 1, height: 30, color: Colors.grey[200]);
  }

  String _truncateId(String id) {
    if (id.length > 8) {
      return '${id.substring(0, 8)}...';
    }
    return id;
  }

  String _truncateTxRef(String? txRef) {
    if (txRef == null) return 'N/A';
    if (txRef.length > 12) {
      return '${txRef.substring(0, 12)}...';
    }
    return txRef;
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
    return '${months[date.month - 1]} ${date.day}';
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
