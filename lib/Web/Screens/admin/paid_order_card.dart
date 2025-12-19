import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:custom_ware_clothes/model/paid_order_with_logo.dart';
import 'package:custom_ware_clothes/model/orderItem.dart';

/// Card widget displaying a single paid order with:
/// - Customer information header
/// - Order items list with size/color/quantity
/// - Logo preview section (if logo exists)
/// - Payment summary footer
///
/// Requirements: 2.1-2.5, 3.1-3.4, 4.1-4.4, 6.1-6.4
class PaidOrderCard extends StatelessWidget {
  final PaidOrderWithLogo paidOrder;
  final VoidCallback? onLogoTap;

  const PaidOrderCard({super.key, required this.paidOrder, this.onLogoTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCustomerInfoSection(),
          const Divider(height: 1),
          _buildOrderItemsSection(),
          const Divider(height: 1),
          _buildLogoPreviewSection(context),
          const Divider(height: 1),
          _buildPaymentSummarySection(),
        ],
      ),
    );
  }

  /// Format date without intl package
  String _formatDate(DateTime date) {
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
    final month = months[date.month - 1];
    final day = date.day.toString().padLeft(2, '0');
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$month $day, $year $hour:$minute';
  }

  /// Customer info section (name, email, shipping address, order date)
  /// Requirements: 4.1, 4.2, 4.3, 4.4
  Widget _buildCustomerInfoSection() {
    final order = paidOrder.order;
    final formattedDate =
        order.orderDate != null ? _formatDate(order.orderDate!) : 'N/A';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #${order.id}',
                style: GoogleFonts.roboto(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[300],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'PAID',
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.person, 'Customer', order.fullName),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.email, 'Email', order.email),
          const SizedBox(height: 8),
          _buildInfoRow(
            Icons.location_on,
            'Address',
            order.shippingAddress ?? 'No address provided',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.calendar_today, 'Order Date', formattedDate),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: GoogleFonts.roboto(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.roboto(fontSize: 14, color: Colors.black87),
          ),
        ),
      ],
    );
  }

  /// Order items list with product name, size, color swatch, quantity
  /// Requirements: 2.1, 2.2, 2.3, 2.4, 2.5
  Widget _buildOrderItemsSection() {
    final items = paidOrder.order.items;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order Items (${items.length})',
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Text(
              'No items in this order',
              style: GoogleFonts.roboto(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            )
          else
            ...items.map((item) => _buildOrderItemRow(item)),
        ],
      ),
    );
  }

  Widget _buildOrderItemRow(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Product name
          Expanded(
            flex: 3,
            child: Text(
              item.name,
              style: GoogleFonts.roboto(fontSize: 14, color: Colors.black87),
            ),
          ),
          // Size
          Expanded(
            flex: 1,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                item.size,
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[800],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Color swatch and hex code
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: item.color,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.grey[400]!),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                colorToHex(item.color),
                style: GoogleFonts.robotoMono(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Quantity
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'x${item.quantity}',
              style: GoogleFonts.roboto(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.red[400],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Logo preview section with thumbnail, position, dimensions
  /// Requirements: 3.1, 3.2, 3.3, 3.4
  Widget _buildLogoPreviewSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Custom Logo',
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          if (!paidOrder.hasLogo)
            _buildNoLogoIndicator()
          else
            _buildLogoDetails(context),
        ],
      ),
    );
  }

  Widget _buildNoLogoIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, color: Colors.grey[500], size: 24),
          const SizedBox(width: 8),
          Text(
            'No custom logo',
            style: GoogleFonts.roboto(
              fontSize: 14,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoDetails(BuildContext context) {
    final logo = paidOrder.logo!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo thumbnail
        GestureDetector(
          onTap: onLogoTap,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.network(
                logo.publicUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value:
                          loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                      strokeWidth: 2,
                      color: Colors.red[300],
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey[500],
                      size: 32,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Logo details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLogoDetailRow('Position', paidOrder.logoPositionDisplay),
              const SizedBox(height: 4),
              _buildLogoDetailRow(
                'Dimensions',
                paidOrder.logoDimensionsDisplay,
              ),
              const SizedBox(height: 4),
              _buildLogoDetailRow('File', logo.fileName),
              if (onLogoTap != null) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onLogoTap,
                  icon: const Icon(Icons.zoom_in, size: 16),
                  label: const Text('View Full Size'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red[300],
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogoDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: GoogleFonts.roboto(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.roboto(fontSize: 12, color: Colors.black87),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Payment summary section (total, method, tx ref, remaining balance)
  /// Requirements: 6.1, 6.2, 6.3, 6.4
  Widget _buildPaymentSummarySection() {
    final order = paidOrder.order;
    final txRef = paidOrder.transactionReference ?? 'N/A';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Summary',
            style: GoogleFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPaymentInfoColumn(
                'Total',
                '\$${order.totalPrice.toStringAsFixed(2)}',
              ),
              _buildPaymentInfoColumn('Method', paidOrder.paymentMethodDisplay),
              Expanded(
                child: _buildPaymentInfoColumn(
                  'Tx Ref',
                  txRef,
                  isMonospace: true,
                ),
              ),
            ],
          ),
          // Show remaining balance for large orders (>50 items)
          if (paidOrder.isLargeOrder) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange[700], size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Large order (${paidOrder.totalItems} items) - Check for remaining balance',
                      style: GoogleFonts.roboto(
                        fontSize: 12,
                        color: Colors.orange[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentInfoColumn(
    String label,
    String value, {
    bool isMonospace = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.roboto(
            fontSize: 11,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style:
              isMonospace
                  ? GoogleFonts.robotoMono(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  )
                  : GoogleFonts.roboto(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
