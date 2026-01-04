import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

final productListProvider = FutureProvider<List<custom.Product>>((ref) async {
  final productViewModel = ref.read(productViewModelProvider);
  final products = await productViewModel.getAllProducts();
  AppLogger.d('Fetched products: $products');
  return products;
});

final selectedProductProvider = StateProvider<custom.Product?>((ref) => null);

final productVariantsProvider =
    FutureProvider.family<List<custom.ProductVariant>, int>((
      ref,
      productId,
    ) async {
      final productVariantViewModel = ref.read(productVariantViewModelProvider);
      return await productVariantViewModel.getProductVariants(productId);
    });

final allProductsProvider = FutureProvider<List<custom.Product>>((ref) async {
  final productViewModel = ref.read(productViewModelProvider);
  return await productViewModel.getAllProducts();
});

final allProductVariantsProvider = FutureProvider<List<custom.ProductVariant>>((
  ref,
) async {
  final productVariantViewModel = ref.read(productVariantViewModelProvider);
  return await productVariantViewModel.getAllProductVariants();
});

final selectedVariantProvider = StateProvider<custom.ProductVariant?>(
  (ref) => null,
);

final productProvider = FutureProvider.family<custom.Product?, int>((
  ref,
  productId,
) async {
  final productViewModel = ref.read(productViewModelProvider);
  return await productViewModel.getProductById(productId);
});

// Helper to refresh providers after stock updates
void refreshStockProviders(WidgetRef ref) {
  ref.invalidate(allProductVariantsProvider);
  ref.invalidate(productVariantsProvider);
  ref.invalidate(productListProvider);
  ref.invalidate(allProductsProvider);
}
