import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/model/color_mapping.dart';

final colorMappingsProvider = StateNotifierProvider<
  ColorMappingsNotifier,
  AsyncValue<List<ColorMapping>>
>((ref) {
  return ColorMappingsNotifier();
});

class ColorMappingsNotifier
    extends StateNotifier<AsyncValue<List<ColorMapping>>> {
  ColorMappingsNotifier() : super(const AsyncValue.loading()) {
    loadColorMappings();
  }

  final supabase = Supabase.instance.client;

  Future<void> loadColorMappings() async {
    try {
      state = const AsyncValue.loading();

      // Just query the table - in Supabase, we've created the table directly
      final response = await supabase
          .from('color_mappings')
          .select()
          .order('id');

      final List<ColorMapping> mappings =
          (response as List)
              .map((item) => ColorMapping.fromJson(item))
              .toList();

      state = AsyncValue.data(mappings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> addColorMapping(int colorValue, String colorName) async {
    try {
      // Insert the new color mapping
      final response =
          await supabase
              .from('color_mappings')
              .insert({'color_value': colorValue, 'color_name': colorName})
              .select()
              .single();

      // Update the state with the new mapping
      final newMapping = ColorMapping.fromJson(response);
      final currentMappings = state.valueOrNull ?? [];
      state = AsyncValue.data([...currentMappings, newMapping]);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateColorMapping(
    int id,
    int colorValue,
    String colorName,
  ) async {
    try {
      // Update the color mapping
      await supabase
          .from('color_mappings')
          .update({'color_value': colorValue, 'color_name': colorName})
          .eq('id', id);

      // Update the state
      final currentMappings = state.valueOrNull ?? [];
      final updatedMappings =
          currentMappings.map((mapping) {
            if (mapping.id == id) {
              return ColorMapping(
                id: id,
                colorValue: colorValue,
                colorName: colorName,
              );
            }
            return mapping;
          }).toList();

      state = AsyncValue.data(updatedMappings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteColorMapping(int id) async {
    try {
      // Delete the color mapping
      await supabase.from('color_mappings').delete().eq('id', id);

      // Update the state
      final currentMappings = state.valueOrNull ?? [];
      final updatedMappings =
          currentMappings.where((mapping) => mapping.id != id).toList();
      state = AsyncValue.data(updatedMappings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
