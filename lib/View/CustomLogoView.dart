import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CustomLogoView {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Create a new logo entry with temporary status (isPaid = false)
  Future<CustomLogo?> createTemporaryLogo({
    required String userId,
    required String fileName,
    required String publicUrl,
    double? positionX,
    double? positionY,
    double? width,
    double? height,
  }) async {
    try {
      final response =
          await _supabase
              .from('custom_logos')
              .insert({
                'user_id': userId,
                'file_name': fileName,
                'public_url': publicUrl,
                'is_paid': false,
                'position_x': positionX,
                'position_y': positionY,
                'width': width,
                'height': height,
              })
              .select()
              .single();

      return CustomLogo.fromJson(response);
    } catch (e) {
      print('Error creating temporary logo record: $e');
      return null;
    }
  }

  // Update logo after payment
  Future<CustomLogo?> finalizeLogoAfterPayment({
    required int logoId,
    required int orderId,
    required String newFileName,
    required String newPublicUrl,
  }) async {
    try {
      final response =
          await _supabase
              .from('custom_logos')
              .update({
                'order_id': orderId,
                'file_name': newFileName,
                'public_url': newPublicUrl,
                'is_paid': true,
              })
              .eq('id', logoId)
              .select()
              .single();

      return CustomLogo.fromJson(response);
    } catch (e) {
      print('Error finalizing logo after payment: $e');
      return null;
    }
  }

  // Get all logos for a user
  Future<List<CustomLogo>> getUserLogos(String userId) async {
    try {
      final response = await _supabase
          .from('custom_logos')
          .select()
          .eq('user_id', userId)
          .eq('is_paid', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => CustomLogo.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching user logos: $e');
      return [];
    }
  }

  // Get unpaid logos for a user
  Future<List<CustomLogo>> getUnpaidLogos(String userId) async {
    try {
      final response = await _supabase
          .from('custom_logos')
          .select()
          .eq('user_id', userId)
          .eq('is_paid', false)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => CustomLogo.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching unpaid logos: $e');
      return [];
    }
  }

  // Get logo for an order
  Future<CustomLogo?> getLogoForOrder(int orderId) async {
    try {
      final response =
          await _supabase
              .from('custom_logos')
              .select()
              .eq('order_id', orderId)
              .maybeSingle();

      return response != null ? CustomLogo.fromJson(response) : null;
    } catch (e) {
      print('Error fetching logo for order $orderId: $e');
      return null;
    }
  }

  // Delete a logo
  Future<void> deleteLogo(int logoId) async {
    try {
      await _supabase.from('custom_logos').delete().eq('id', logoId);
    } catch (e) {
      print('Error deleting logo: $e');
      rethrow;
    }
  }
}
