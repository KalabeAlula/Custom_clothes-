import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/model/Category.dart' as custom;
import 'package:custom_ware_clothes/model/product.dart' as custom;
// Corrected import path

final categoryListProvider = FutureProvider<List<custom.Category>>((ref) async {
  final categoryViewModel = ref.read(categoryViewModelProvider);
  return await categoryViewModel.getAllCategories();
});

final productsByCategoryProvider =
    FutureProvider.family<List<custom.Product>, int>((ref, categoryId) async {
      final productViewModel = ref.read(
        productViewModelProvider,
      ); // Changed to productViewModelProvider
      return await productViewModel.getProductsByCategory(categoryId);
    });
