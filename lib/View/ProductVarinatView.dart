import 'dart:ui';

import 'package:custom_ware_clothes/model/productVarinat.dart' as custom;
import 'package:custom_ware_clothes/widgets/utils/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Productvarinat {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<custom.ProductVariant>> getProductVariants(int productId) async {
    try {
      final response = await _supabase
          .from('product_variants')
          .select()
          .eq('product_id', productId);
      return (response as List<dynamic>)
          .map((v) => custom.ProductVariant.fromJson(v as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching product variants for product $productId: $e');
      return [];
    }
  }

  Future<custom.ProductVariant?> getProductVariantById(int variantId) async {
    try {
      final response =
          await _supabase
              .from('product_variants')
              .select()
              .eq('id', variantId)
              .single();
      return custom.ProductVariant.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('Product variant not found: $variantId');
        return null;
      }
      print('Error fetching product variant: $e');
      return null;
    } catch (e) {
      print('Generic error fetching product variant: $e');
      return null;
    }
  }

  Future<custom.ProductVariant?> createProductVariant(
    custom.ProductVariant variant,
  ) async {
    try {
      final response =
          await _supabase
              .from('product_variants')
              .insert({
                'product_id': variant.productId,
                'color': variant.color.toHex(),
                'size': variant.size,
                'stock_quantity': variant.stockQuantity,
              })
              .select()
              .single();
      return custom.ProductVariant.fromJson(response);
    } catch (e) {
      print('Error creating product variant: $e');
      return null;
    }
  }

  Future<void> updateProductVariant(custom.ProductVariant variant) async {
    try {
      await _supabase
          .from('product_variants')
          .update({
            'product_id': variant.productId,
            'color': variant.color.toHex(),
            'size': variant.size,
            'stock_quantity': variant.stockQuantity,
          })
          .eq('id', variant.id);
    } catch (e) {
      print('Error updating product variant: $e');
      rethrow;
    }
  }

  Future<void> deleteProductVariant(int variantId) async {
    try {
      await _supabase.from('product_variants').delete().eq('id', variantId);
    } catch (e) {
      print('Error deleting product variant: $e');
      rethrow;
    }
  }

  Future<int?> getProductVariantId(
    int productId,
    Color color,
    String size,
  ) async {
    try {
      final response =
          await _supabase
              .from('product_variants')
              .select('id')
              .eq('product_id', productId)
              .eq('color', color.toHex())
              .eq('size', size)
              .maybeSingle();
      return response != null ? response['id'] as int : null;
    } catch (e) {
      print('Error fetching product variant ID: $e');
      return null;
    }
  }

  Future<List<custom.ProductVariant>> getAllProductVariants() async {
    try {
      final response = await _supabase.from('product_variants').select();
      return (response as List<dynamic>)
          .map((v) => custom.ProductVariant.fromJson(v as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching all product variants: $e');
      return [];
    }
  }

  Stream<List<custom.ProductVariant>> getAllProductVariantsStream() {
    try {
      return _supabase
          .from('product_variants')
          .stream(primaryKey: ['id'])
          .map((data) => data
                  .map((v) => custom.ProductVariant.fromJson(v))
                  .toList());
    } catch (e) {
      print('Error creating product variants stream: $e');
      return Stream.value([]);
    }
  }
}
