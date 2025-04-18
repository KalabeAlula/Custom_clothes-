import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TransactionTable extends StatelessWidget {
  final List<custom.Order> orders;

  const TransactionTable({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        child: DataTable(
          columnSpacing: 20,
          headingRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[100]!,
          ),
          dataRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.white,
          ),
          columns: [
            DataColumn(
              label: Text(
                'DATE',
                style: GoogleFonts.roboto(
                  color: Colors.red[200],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'CUSTOMER',
                style: GoogleFonts.roboto(
                  color: Colors.red[200],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'ITEMS',
                style: GoogleFonts.roboto(
                  color: Colors.red[200],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'TOTAL',
                style: GoogleFonts.roboto(
                  color: Colors.red[200],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'STATUS',
                style: GoogleFonts.roboto(
                  color: Colors.red[200],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          rows:
              orders.map((order) {
                return DataRow(
                  cells: [
                    DataCell(
                      Text(
                        order.orderDate.toString(),
                        style: GoogleFonts.roboto(color: Colors.black87),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.fullName,
                        style: GoogleFonts.roboto(color: Colors.black87),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.items.length.toString(),
                        style: GoogleFonts.roboto(color: Colors.black87),
                      ),
                    ),
                    DataCell(
                      Text(
                        '\$${order.totalPrice.toStringAsFixed(2)}',
                        style: GoogleFonts.roboto(color: Colors.black87),
                      ),
                    ),
                    DataCell(
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(order.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          order.status,
                          style: GoogleFonts.roboto(
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
        ),
      ),
    );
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
