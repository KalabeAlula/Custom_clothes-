import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart';
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

import '../View/CategoryView.dart'; // For CategoryService

class ProductViewModel {
  final _supabase = Supabase.instance.client;
  final CategoryService _categoryService = CategoryService();

  Future<List<custom.Product>> getAllProducts() async {
    try {
      final response = await _supabase.from('products').select('''
        *,
        categories!category_id(name)
      ''');
      return (response as List<dynamic>).map((p) {
        final productJson = p as Map<String, dynamic>;
        productJson['category'] = productJson['categories']?['name'] as String?;
        return custom.Product.fromJson(productJson);
      }).toList();
    } catch (e) {
      AppLogger.e('Error fetching products: $e', criticalError: true);
      rethrow;
    }
  }

  Future<custom.Product?> getProductById(int productId) async {
    try {
      final response =
          await _supabase
              .from('products')
              .select('''
        *,
        categories!category_id(name)
      ''')
              .eq('id', productId)
              .single();
      response['category'] = response['categories']?['name'] as String?;
      return custom.Product.fromJson(response);
    } catch (e) {
      AppLogger.e('Error fetching product $productId: $e', criticalError: true);
      return null;
    }
  }

  Future<custom.Product?> createProduct(custom.Product product) async {
    try {
      final colorsAsStrings =
          product.availableColors.map((c) => c.toHex()).toList();
      final response =
          await _supabase
              .from('products')
              .insert({
                'name': product.name,
                'available_colors': colorsAsStrings,
                'description': product.description,
                'price': product.price,
                'sizes': product.sizes,
                'image_url': product.imageUrl,
                'category_id':
                    product.category != null
                        ? (await _categoryService.getCategoryIdByName(
                          product.category!,
                        ))
                        : null,
                'stock_quantity': product.stockQuantity,
              })
              .select('*, categories!category_id(name)')
              .single();
      response['category'] = response['categories']?['name'] as String?;
      return custom.Product.fromJson(response);
    } catch (e) {
      AppLogger.e('Error creating product: $e', criticalError: true);
      rethrow;
    }
  }

  Future<void> updateProduct(custom.Product product) async {
    try {
      int? categoryId;
      if (product.category != null) {
        categoryId = await _categoryService.getCategoryIdByName(
          product.category!,
        );
        if (categoryId == null) {
          throw Exception(
            'Failed to find category ID for "${product.category}". Cannot update product.',
          );
        }
      }

      final colorsAsStrings =
          product.availableColors.map((c) => c.toHex()).toList();
      await _supabase
          .from('products')
          .update({
            'name': product.name,
            'available_colors': colorsAsStrings,
            'description': product.description,
            'price': product.price,
            'sizes': product.sizes,
            'image_url': product.imageUrl,
            'category_id': categoryId,
            'stock_quantity': product.stockQuantity,
          })
          .eq('id', product.id);

      // Optional: Uncomment to enable variant syncing
      // final oldProduct = await getProductById(product.id);
      // if (oldProduct != null) await _syncProductVariants(product, oldProduct);
    } catch (e) {
      AppLogger.e('Error updating product: $e', criticalError: true);
      rethrow;
    }
  }

  // Optional: Add if you need variant syncing
  Future<void> _syncProductVariants(
    custom.Product newProduct,
    custom.Product oldProduct,
  ) async {
    final newColors = newProduct.availableColors.toSet();
    final oldColors = oldProduct.availableColors.toSet();
    final newSizes = newProduct.sizes.toSet();
    final oldSizes = oldProduct.sizes.toSet();

    final variantsResponse = await _supabase
        .from('product_variants')
        .select()
        .eq('product_id', newProduct.id);
    final existingVariants =
        (variantsResponse as List)
            .map((json) => ProductVariant.fromJson(json))
            .toList();

    // Delete variants for removed colors/sizes
    for (var variant in existingVariants) {
      if (!newColors.contains(variant.color) ||
          !newSizes.contains(variant.size)) {
        await _supabase.from('product_variants').delete().eq('id', variant.id);
      }
    }

    // Add or update variants for new colors/sizes
    final stockPerVariant =
        (newProduct.stockQuantity ?? 0) ~/ (newColors.length * newSizes.length);
    for (var color in newColors) {
      for (var size in newSizes) {
        final existingVariant = existingVariants.firstWhere(
          (v) => v.color == color && v.size == size,
          orElse:
              () => ProductVariant(
                id: 0,
                productId: newProduct.id,
                color: color,
                size: size,
                stockQuantity: 0,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
        );
        if (existingVariant.id == 0) {
          await _supabase.from('product_variants').insert({
            'product_id': newProduct.id,
            'color': color.toHex(),
            'size': size,
            'stock_quantity': stockPerVariant,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          });
        } else if (existingVariant.stockQuantity != stockPerVariant) {
          await _supabase
              .from('product_variants')
              .update({
                'stock_quantity': stockPerVariant,
                'updated_at': DateTime.now().toIso8601String(),
              })
              .eq('id', existingVariant.id);
        }
      }
    }
  }
}

class ProductVariantViewModel {
  final _supabase = Supabase.instance.client;

  Future<List<ProductVariant>> getProductVariants(int productId) async {
    try {
      final response = await _supabase
          .from('product_variants')
          .select()
          .eq('product_id', productId);
      return (response as List)
          .map((json) => ProductVariant.fromJson(json))
          .toList();
    } catch (e) {
      AppLogger.e(
        'Error fetching product variants for product $productId: $e',
        criticalError: true,
      );
      rethrow;
    }
  }

  Future<List<ProductVariant>> getAllProductVariants() async {
    try {
      final response = await _supabase.from('product_variants').select();
      return (response as List)
          .map((json) => ProductVariant.fromJson(json))
          .toList();
    } catch (e) {
      AppLogger.e(
        'Error fetching all product variants: $e',
        criticalError: true,
      );
      rethrow;
    }
  }

  Future<ProductVariant?> createProductVariant(ProductVariant variant) async {
    try {
      final response =
          await _supabase
              .from('product_variants')
              .insert(variant.toJson())
              .select()
              .single();
      return ProductVariant.fromJson(response);
    } catch (e) {
      AppLogger.e('Error creating product variant: $e', criticalError: true);
      rethrow;
    }
  }

  Future<void> updateProductVariant(ProductVariant variant) async {
    try {
      await _supabase
          .from('product_variants')
          .update(variant.toJson())
          .eq('id', variant.id);
    } catch (e) {
      AppLogger.e('Error updating product variant: $e', criticalError: true);
      rethrow;
    }
  }
}

final productViewModelProvider = Provider<ProductViewModel>(
  (ref) => ProductViewModel(),
);
final productVariantViewModelProvider = Provider<ProductVariantViewModel>(
  (ref) => ProductVariantViewModel(),
);
