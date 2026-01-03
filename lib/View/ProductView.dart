import 'dart:typed_data';

import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/model/productVarinat.dart';
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../View/CategoryView.dart'; // For CategoryService

class ProductViewModel {
  final _supabase = Supabase.instance.client;
  final CategoryService _categoryService = CategoryService();

  Future<String> uploadImage(Uint8List imageBytes, String fileName) async {
    try {
      await _supabase.storage
          .from('product-images')
          .uploadBinary(fileName, imageBytes);
      print('Uploaded image to: $fileName');
      return fileName; // Return file path, e.g., "hat_1744613801572.jpg"
    } catch (e) {
      print('Error uploading image: $e');
      rethrow;
    }
  }

  Future<List<custom.Product>> getAllProducts() async {
    try {
      final response = await _supabase
          .from('products')
          .select('''
        *,
        categories!category_id(name)
      ''')
          .eq('is_active', true);
      return (response as List<dynamic>).map((p) {
        final productJson = p as Map<String, dynamic>;
        productJson['category'] = productJson['categories']?['name'] as String?;
        return custom.Product.fromJson(productJson);
      }).toList();
    } catch (e) {
      print('Error fetching products: $e');
      rethrow;
    }
  }

  Future<List<custom.Product>> getProductsByCategory(int categoryId) async {
    try {
      final response = await _supabase
          .from('products')
          .select('''
        *,
        categories!category_id(name)
      ''')
          .eq('category_id', categoryId)
          .eq('is_active', true);
      return (response as List<dynamic>).map((p) {
        final productJson = p as Map<String, dynamic>;
        productJson['category'] = productJson['categories']?['name'] as String?;
        return custom.Product.fromJson(productJson);
      }).toList();
    } catch (e) {
      print('Error fetching products by category $categoryId: $e');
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
      print('Error fetching product $productId: $e');
      return null;
    }
  }

  Future<custom.Product?> createProduct(
    custom.Product product, {
    Uint8List? imageBytes,
  }) async {
    try {
      String imageUrl = product.imageUrl;
      if (imageBytes != null) {
        final fileName =
            'products/${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await uploadImage(imageBytes, fileName);
      }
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
                'image_url': imageUrl, // Store file path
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
      print('Error creating product: $e');
      rethrow;
    }
  }

  Future<void> updateProduct(
    custom.Product product, {
    Uint8List? imageBytes,
  }) async {
    try {
      String imageUrl = product.imageUrl;
      if (imageBytes != null) {
        final fileName =
            'products/${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await uploadImage(imageBytes, fileName);
        // Optionally delete old image
        if (product.imageUrl.isNotEmpty) {
          await _deleteOldImage(product.imageUrl);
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
            'image_url': imageUrl,
            'category_id':
                product.category != null
                    ? (await _categoryService.getCategoryIdByName(
                      product.category!,
                    ))
                    : null,
            'stock_quantity': product.stockQuantity,
          })
          .eq('id', product.id);
    } catch (e) {
      print('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> _deleteOldImage(String imageUrl) async {
    try {
      final fileName =
          imageUrl.startsWith('https://')
              ? imageUrl.split('product-images/').last
              : imageUrl;
      await _supabase.storage.from('product-images').remove([fileName]);
      print('Deleted old image: $fileName');
    } catch (e) {
      print('Error deleting old image: $e');
    }
  }

  Future<void> deleteProduct(int productId, {String? imageUrl}) async {
    try {
      // Soft delete - mark product as inactive instead of hard delete
      // This preserves order history while hiding the product from the catalog
      await _supabase
          .from('products')
          .update({'is_active': false})
          .eq('id', productId);
      print('Soft deleted product: $productId');
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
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
      print('Error fetching product variants for product $productId: $e');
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
      print('Error fetching all product variants: $e');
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
      print('Error creating product variant: $e');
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
      print('Error updating product variant: $e');
      rethrow;
    }
  }

  Future<void> _deleteOldImage(String imageUrl) async {
    try {
      final fileName = imageUrl.split('/').last;
      await _supabase.storage.from('product-images').remove([fileName]);
    } catch (e) {
      print('Error deleting old image: $e');
    }
  }

  Future<void> fixImageUrls() async {
    try {
      final response = await _supabase.from('products').select('id, image_url');
      for (var product in response) {
        String imageUrl = product['image_url'];
        if (imageUrl.startsWith('https://')) {
          // Extract the file path (everything after 'product-images/')
          final filePath = imageUrl.split('product-images/').last;
          await _supabase
              .from('products')
              .update({'image_url': filePath})
              .eq('id', product['id']);
          print('Updated product ${product['id']} image_url to $filePath');
        }
      }
    } catch (e) {
      print('Error fixing image URLs: $e');
    }
  }
}

final productViewModelProvider = Provider<ProductViewModel>(
  (ref) => ProductViewModel(),
);
final productVariantViewModelProvider = Provider<ProductVariantViewModel>(
  (ref) => ProductVariantViewModel(),
);
