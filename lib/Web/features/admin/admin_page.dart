import 'package:custom_ware_clothes/Provider/auth_provider.dart';
import 'package:custom_ware_clothes/Web/features/admin/edit_products_tab.dart';
import 'package:custom_ware_clothes/Web/features/admin/product_tab.dart';
import 'package:custom_ware_clothes/Web/features/admin/stock_management_tab.dart';
import 'package:custom_ware_clothes/Web/features/admin/transactions_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminPage extends ConsumerWidget {
  const AdminPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authUserProvider);

    return userAsync.when(
      data: (user) {
        if (user == null || user.role != 'admin') {
          return const Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                'Access Denied: Admin Only',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        }
        return _AdminPageContent();
      },
      loading:
          () => const Scaffold(
            backgroundColor: Colors.black,
            body: Center(child: CircularProgressIndicator(color: Colors.white)),
          ),
      error:
          (error, stack) => Scaffold(
            backgroundColor: Colors.black,
            body: Center(
              child: Text(
                'Error loading user: $error',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
    );
  }
}

class _AdminPageContent extends ConsumerStatefulWidget {
  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends ConsumerState<_AdminPageContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text('Admin Panel', style: GoogleFonts.oswald(fontSize: 24)),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelStyle: GoogleFonts.oswald(fontSize: 16),
          unselectedLabelStyle: GoogleFonts.oswald(fontSize: 16),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Products'),
            Tab(text: 'Edit Products'),
            Tab(text: 'Stock Management'),
            Tab(text: 'Transactions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const ProductTab(),
          const EditProductsTab(),
          const StockManagementTab(),
          const TransactionsTab(),
        ],
      ),
    );
  }
}
