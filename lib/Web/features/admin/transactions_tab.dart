import 'package:custom_ware_clothes/Provider/order_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'transaction_table.dart';

// Define a provider for all orders (not just user orders)
final allOrdersProvider = FutureProvider<List<custom.Order>>((ref) async {
  final orderViewModel = ref.read(orderViewModelProvider);
  return await orderViewModel.getAllOrders();
});

class TransactionsTab extends ConsumerWidget {
  const TransactionsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(allOrdersProvider)
        .when(
          data: (orders) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Transaction History',
                        style: GoogleFonts.roboto(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.red[200],
                        ),
                      ),
                    ),
                    orders.isEmpty
                        ? Expanded(
                          child: Center(
                            child: Text(
                              'No transactions found',
                              style: GoogleFonts.roboto(
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        )
                        : TransactionTable(orders: orders),
                  ],
                ),
              ),
            );
          },
          loading:
              () => const Center(
                child: CircularProgressIndicator(color: Colors.red),
              ),
          error:
              (error, stack) => Center(
                child: Text(
                  'Error loading transactions: $error',
                  style: TextStyle(color: Colors.red),
                ),
              ),
        );
  }
}
