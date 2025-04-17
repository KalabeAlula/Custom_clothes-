import 'package:custom_ware_clothes/Core/logo_storage_service.dart';
import 'package:custom_ware_clothes/View/CartView.dart';
import 'package:custom_ware_clothes/View/CategoryView.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/View/ProductVarinatView.dart';
import 'package:custom_ware_clothes/View/ProductView.dart';
import 'package:custom_ware_clothes/View/ReviewView.dart';
import 'package:custom_ware_clothes/View/UserView.dart';
import 'package:custom_ware_clothes/View/orderView.dart';
import 'package:custom_ware_clothes/View/paymentView.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Define all ViewModel providers with correct class names
final userViewModelProvider = Provider<Userview>((ref) => Userview());
final reviewViewModelProvider = Provider<Reviewview>((ref) => Reviewview());
final productViewModelProvider = Provider<ProductViewModel>(
  (ref) => ProductViewModel(),
);
final productVariantViewModelProvider = Provider<Productvarinat>(
  (ref) => Productvarinat(),
);
final paymentViewModelProvider = Provider<Paymentview>((ref) => Paymentview());
final orderViewModelProvider = Provider<Orderview>((ref) => Orderview());
final categoryViewModelProvider = Provider<Categoryview>(
  (ref) => Categoryview(),
);
final cartViewModelProvider = Provider<CartView>((ref) => CartView());
final customLogoViewModelProvider = Provider<CustomLogoView>(
  (ref) => CustomLogoView(),
);
final logoStorageServiceProvider = Provider<LogoStorageService>(
  (ref) => LogoStorageService(),
);
