import 'package:custom_ware_clothes/Provider/auth_provider.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/category_management_tab.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/edit_products_tab.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/product_tab.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/stock_management_tab.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/transactions_tab.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/color_management_tab.dart';
import 'package:custom_ware_clothes/Web/Screens/admin/paid_orders_tab.dart';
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
            backgroundColor: Colors.white,
            body: Center(
              child: Text(
                'Access Denied: Admin Only',
                style: TextStyle(color: Colors.red),
              ),
            ),
          );
        }
        return _AdminPageContent();
      },
      loading:
          () => const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator(color: Colors.red)),
          ),
      error:
          (error, stack) => Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Text(
                'Error loading user: $error',
                style: TextStyle(color: Colors.red),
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
    _tabController = TabController(length: 7, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 7,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Row(
            children: [
              Image.asset('assets/logo-transparent.png', width: 30),
              const SizedBox(width: 8),
              Text(
                'Admin Panel',
                style: GoogleFonts.roboto(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red[200],
                ),
              ),
            ],
          ),
          centerTitle: false,
          bottom: TabBar(
            controller: _tabController,
            labelStyle: GoogleFonts.roboto(fontSize: 16),
            unselectedLabelStyle: GoogleFonts.roboto(fontSize: 16),
            labelColor: Colors.red[200],
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.red[200],
            isScrollable: true,
            tabs: const [
              Tab(text: 'Products'),
              Tab(text: 'Edit Products'),
              Tab(text: 'Stock Management'),
              Tab(text: 'Transactions'),
              Tab(text: 'Categories'),
              Tab(text: 'Color Management'),
              Tab(text: 'Paid Orders'),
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
            const CategoryManagementTab(),
            const ColorManagementTab(),
            const PaidOrdersTab(),
          ],
        ),
      ),
    );
  }
}
