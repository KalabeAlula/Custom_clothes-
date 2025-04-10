import 'package:custom_ware_clothes/View/CategoryView.dart';
import 'package:custom_ware_clothes/model/product.dart' as custom;
import 'package:custom_ware_clothes/utils/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Productview {
  final SupabaseClient _supabase = Supabase.instance.client;
  final CategoryService _categoryService = CategoryService();
  Future<List<custom.Product>> getAllProducts() async {
    try {
      final response = await _supabase.from('products').select('''
        *,
        categories!category_id(name)
      ''');
      return (response as List<dynamic>).map((p) {
        final productJson = p as Map<String, dynamic>;
        // Map category name from the joined categories table
        productJson['category'] = productJson['categories']?['name'] as String?;
        return custom.Product.fromJson(productJson);
      }).toList();
    } catch (e) {
      print('Error fetching products: $e');
      return [];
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
          .eq('category_id', categoryId);
      return (response as List<dynamic>).map((p) {
        final productJson = p as Map<String, dynamic>;
        productJson['category'] = productJson['categories']?['name'] as String?;
        return custom.Product.fromJson(productJson);
      }).toList();
    } catch (e) {
      print('Error fetching products by category $categoryId: $e');
      return [];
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
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('Product not found: $productId');
        return null;
      }
      print('Error fetching product: $e');
      return null;
    } catch (e) {
      print('Generic error fetching product: $e');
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
                'sizes': product.sizes, // Note: Supabase column name is 'sizes'
                'image_url': product.imageUrl,
                'category_id':
                    product.category != null
                        ? (await _categoryService.getCategoryIdByName(
                          product.category!,
                        ))
                        : null,
                'stock_quantity': product.stockQuantity,
              })
              .select()
              .single();
      return custom.Product.fromJson(response);
    } catch (e) {
      print('Error creating product: $e');
      return null;
    }
  }

  Future<void> updateProduct(custom.Product product) async {
    try {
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

  Future<void> deleteProduct(int productId) async {
    try {
      await _supabase.from('products').delete().eq('id', productId);
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
    }
  }
}
