import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class CustomLogoView {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Uuid _uuid = Uuid();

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
      // Get the current user session to ensure auth context is passed
      final currentSession = _supabase.auth.currentSession;

      if (currentSession == null) {
        print('Error: No authenticated session available for logo creation');
        return null;
      }

      // Generate a proper UUID for the id field
      final String logoId = _uuid.v4();

      // Current timestamp for created_at field
      final now = DateTime.now().toIso8601String();

      final response =
          await _supabase
              .from('custom_logos')
              .insert({
                'id': logoId,
                'user_id': userId,
                'file_name': fileName,
                'public_url': publicUrl,
                'is_paid': false,
                'position_x': positionX,
                'position_y': positionY,
                'width': width,
                'height': height,
                'created_at': now, // Add created_at timestamp
              })
              .select()
              .single();

      return CustomLogo.fromJson(response);
    } catch (e) {
      print('Error creating temporary logo record: $e');
      return null;
    }
  }

  // Update logo position and size
  Future<CustomLogo?> updateLogoPosition(
    String logoId,
    double positionX,
    double positionY,
    double width,
    double height,
  ) async {
    try {
      final response =
          await _supabase
              .from('custom_logos')
              .update({
                'position_x': positionX,
                'position_y': positionY,
                'width': width,
                'height': height,
              })
              .eq('id', logoId)
              .select()
              .single();

      return CustomLogo.fromJson(response);
    } catch (e) {
      print('Error updating logo position: $e');
      return null;
    }
  }

  // Update logo after payment
  Future<CustomLogo?> finalizeLogoAfterPayment({
    required String logoId,
    required String orderId,
    required String newFileName,
    required String newPublicUrl,
  }) async {
    try {
      print('CustomLogoView: Finalizing logo $logoId for order $orderId');
      print(
        'CustomLogoView: New fileName: $newFileName, publicUrl: $newPublicUrl',
      );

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

      print('CustomLogoView: Logo finalized successfully');
      return CustomLogo.fromJson(response);
    } catch (e) {
      print('CustomLogoView: Error finalizing logo after payment: $e');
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
  Future<CustomLogo?> getLogoForOrder(String orderId) async {
    try {
      print('CustomLogoView: Fetching logo for order: $orderId');
      final response =
          await _supabase
              .from('custom_logos')
              .select()
              .eq('order_id', orderId)
              .single();
      print('CustomLogoView: Found logo for order $orderId');
      return CustomLogo.fromJson(response);
    } catch (e) {
      print('CustomLogoView: No logo found for order $orderId: $e');
      return null;
    }
  }

  // Delete a logo
  Future<void> deleteLogo(String logoId) async {
    try {
      await _supabase.from('custom_logos').delete().eq('id', logoId);
    } catch (e) {
      print('Error deleting logo: $e');
      rethrow;
    }
  }
}
