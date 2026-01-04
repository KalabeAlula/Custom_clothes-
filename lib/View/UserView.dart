import 'dart:convert';

import 'package:custom_ware_clothes/model/user.dart' as custom;
import 'package:supabase_flutter/supabase_flutter.dart';

class Userview {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<custom.User?> createUser(custom.User user) async {
    try {
      // First check if user already exists by ID to avoid race conditions
      final existing =
          await _supabase
              .from('users')
              .select()
              .eq('id', user.id)
              .maybeSingle();

      if (existing != null) {
        // User already exists, just return it (another process created it)
        return custom.User.fromJson(existing);
      }

      // Try to insert new user
      final response =
          await _supabase
              .from('users')
              .insert({
                'id': user.id,
                'email': user.email,
                'fullname': user.fullName,
                'phone': user.phone,
                'address': user.address,
                'role': user.role,
                'last_login': user.lastLogin?.toIso8601String(),
                'created_at':
                    user.createdAt?.toIso8601String() ??
                    DateTime.now().toIso8601String(),
              })
              .select()
              .single();
      return custom.User.fromJson(response);
    } on PostgrestException catch (e) {
      // Handle duplicate key errors gracefully (race condition)
      if (e.code == '23505') {
        // Duplicate key - user was created by another process, fetch and return
        final existing =
            await _supabase
                .from('users')
                .select()
                .eq('id', user.id)
                .maybeSingle();
        if (existing != null) {
          return custom.User.fromJson(existing);
        }
      }
      print('Error creating user: $e');
      return null;
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      await _supabase.from('users').delete().eq('id', userId);
    } catch (e) {
      print('Error deleting user: $e');
      rethrow;
    }
  }

  Future<custom.User?> getUser(String userId) async {
    try {
      final response =
          await _supabase.from('users').select().eq('id', userId).maybeSingle();
      print('Raw Supabase response: $response'); // Add this line
      return response != null ? custom.User.fromJson(response) : null;
    } on PostgrestException catch (e) {
      print('Error fetching user: $e');
      return null;
    } catch (e) {
      print('Generic error fetching user: $e');
      return null;
    }
  }

  Future<void> updateUser(custom.User user) async {
    try {
      final currentSession = Supabase.instance.client.auth.currentSession;
      final jwt = currentSession?.accessToken;
      final decodedPayload =
          jwt != null
              ? jsonDecode(
                utf8.decode(
                  base64Url.decode(base64Url.normalize(jwt.split('.')[1])),
                ),
              )
              : {};
      final isAdmin = decodedPayload['role'] == 'admin';

      final updateData = {
        'email': user.email,
        'fullname': user.fullName,
        'phone': user.phone,
        'address': user.address,
        'last_login': user.lastLogin?.toIso8601String(),
        if (isAdmin) 'role': user.role, // Only admins can update role
      };

      await Supabase.instance.client
          .from('users')
          .update(updateData)
          .eq('id', user.id);
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }
}
