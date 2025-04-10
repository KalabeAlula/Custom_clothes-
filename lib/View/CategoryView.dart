import 'package:custom_ware_clothes/model/Category.dart' as custom;

import 'package:supabase_flutter/supabase_flutter.dart';

class Categoryview {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<custom.Category>> getAllCategories() async {
    try {
      final response = await _supabase.from('categories').select();
      return (response as List<dynamic>)
          .map((c) => custom.Category.fromJson(c as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  Future<custom.Category?> createCategory(custom.Category category) async {
    try {
      final response =
          await _supabase
              .from('categories')
              .insert({'name': category.name})
              .select()
              .single();
      return custom.Category.fromJson(response);
    } catch (e) {
      print('Error creating category: $e');
      return null;
    }
  }

  Future<void> updateCategory(custom.Category category) async {
    try {
      await _supabase
          .from('categories')
          .update({'name': category.name})
          .eq('id', category.id);
    } catch (e) {
      print('Error updating category: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(int categoryId) async {
    try {
      await _supabase.from('categories').delete().eq('id', categoryId);
    } catch (e) {
      print('Error deleting category: $e');
      rethrow;
    }
  }
}

class CategoryService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Define as a method, not a getter
  Future<int?> getCategoryIdByName(String categoryName) async {
    // Removed underscore to make it public
    try {
      final response =
          await _supabase
              .from('categories')
              .select('id')
              .eq('name', categoryName)
              .maybeSingle();
      return response != null ? response['id'] as int : null;
    } catch (e) {
      print('Error fetching category ID for $categoryName: $e');
      return null;
    }
  }
}
