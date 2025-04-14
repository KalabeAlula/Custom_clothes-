import 'package:custom_ware_clothes/Provider/Product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'stock_table.dart';

class StockManagementTab extends ConsumerWidget {
  const StockManagementTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(productListProvider)
        .when(
          data: (products) {
            final productMap = {
              for (var product in products) product.id: product.name,
            };
            return ref
                .watch(productVariantsProvider(0))
                .when(
                  // Using 0 as placeholder; adjust if needed
                  data: (variants) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Card(
                        color: Colors.grey[850],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Manage Stock',
                                style: GoogleFonts.oswald(
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              StockTable(
                                variants: variants,
                                productMap: productMap,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  loading:
                      () => const Center(child: CircularProgressIndicator()),
                  error:
                      (error, stack) => Center(
                        child: Text(
                          'Error: $error',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error:
              (error, stack) => Center(
                child: Text(
                  'Error: $error',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
        );
  }
}
