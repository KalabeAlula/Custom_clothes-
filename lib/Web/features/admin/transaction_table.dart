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
            (states) => Colors.grey[800]!,
          ),
          dataRowColor: MaterialStateColor.resolveWith(
            (states) => Colors.grey[900]!,
          ),
          columns: [
            DataColumn(
              label: Text(
                'DATE',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'CUSTOMER',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'ITEMS',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'TOTAL',
                style: GoogleFonts.oswald(color: Colors.white),
              ),
            ),
            DataColumn(
              label: Text(
                'STATUS',
                style: GoogleFonts.oswald(color: Colors.white),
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
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.fullName,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.items.length.toString(),
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        '\$${order.totalPrice.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    DataCell(
                      Text(
                        order.status,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }
}
