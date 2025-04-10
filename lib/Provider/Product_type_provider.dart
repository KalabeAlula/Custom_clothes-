import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:custom_ware_clothes/model/product.dart' as custom;
// Updated import

// Product Type Selection
final selectedProductTypeProvider = StateProvider<String?>((ref) => 'T-Shirt');

// Color Selection
final selectedColorsProvider =
    StateNotifierProvider<ColorSelectionNotifier, Set<String>>(
      (ref) => ColorSelectionNotifier(),
    );

class ColorSelectionNotifier extends StateNotifier<Set<String>> {
  ColorSelectionNotifier() : super({});
  void add(String color) => state = {...state, color};
  void remove(String color) => state = {...state}..remove(color);
}

// Size Selection
final selectedSizesProvider =
    StateNotifierProvider<SizeSelectionNotifier, Set<String>>(
      (ref) => SizeSelectionNotifier(),
    );

class SizeSelectionNotifier extends StateNotifier<Set<String>> {
  SizeSelectionNotifier() : super({});
  void add(String size) => state = {...state, size};
  void remove(String size) => state = {...state}..remove(size);
}

// Product List Provider
final productListProvider = FutureProvider<List<custom.Product>>((ref) async {
  final productViewModel = ref.read(
    productViewModelProvider,
  ); // Updated to Productview
  final products = await productViewModel.getAllProducts();
  print('Fetched products: $products');
  return products;
});

// Selected Product Provider
final selectedProductProvider = StateProvider<custom.Product?>((ref) => null);

// Product Variants Provider
final productVariantsProvider =
    FutureProvider.family<List<custom.ProductVariant>, int>((
      ref,
      productId,
    ) async {
      final productVariantViewModel = ref.read(
        productVariantViewModelProvider,
      ); // Updated to Productvarinat
      return await productVariantViewModel.getProductVariants(productId);
    });

// Selected Variant Provider
final selectedVariantProvider = StateProvider<custom.ProductVariant?>(
  (ref) => null,
);

// Product Provider
final productProvider = FutureProvider.family<custom.Product?, int>((
  ref,
  productId,
) async {
  final productViewModel = ref.read(
    productViewModelProvider,
  ); // Updated to Productview
  return await productViewModel.getProductById(productId);
});

// Products by Category Provider
final productsByCategoryProvider =
    FutureProvider.family<List<custom.Product>, int>((ref, categoryId) async {
      final productViewModel = ref.read(
        productViewModelProvider,
      ); // Updated to Productview
      return await productViewModel.getProductsByCategory(categoryId);
    });
