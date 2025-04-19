import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class LogoStorageService {
  final _supabase = Supabase.instance.client;
  final String _temporaryBucket = 'temp-logos';
  final String _finalBucket = 'custom-uploads';
  final Uuid _uuid = Uuid();

  // Store logo temporarily during the checkout process
  Future<String> storeTemporaryLogo(Uint8List logoBytes, String userId) async {
    try {
      // Verify user authentication
      final session = _supabase.auth.currentSession;
      if (session == null) {
        throw Exception('Authentication required for uploading logos');
      }

      // Generate UUID for filename instead of timestamp
      final uuid = _uuid.v4();
      final fileName = 'temp_${uuid}.png';

      await _supabase.storage
          .from(_temporaryBucket)
          .uploadBinary(
            fileName,
            logoBytes,
            fileOptions: const FileOptions(contentType: 'image/png'),
          );

      print('Temporary logo stored: $fileName');
      return fileName;
    } catch (e) {
      print('Error storing temporary logo: $e');
      rethrow;
    }
  }

  // Move logo from temporary to permanent storage after payment confirmation
  Future<String> finalizeLogo(
    String tempFileName,
    String userId,
    String orderId,
  ) async {
    try {
      // Download the temporary file
      final tempLogoBytes = await _supabase.storage
          .from(_temporaryBucket)
          .download(tempFileName);

      // Create a new filename for the permanent storage
      final finalFileName =
          'logos/${userId}_${orderId}_${DateTime.now().millisecondsSinceEpoch}.png';

      // Upload to the final bucket
      await _supabase.storage
          .from(_finalBucket)
          .uploadBinary(
            finalFileName,
            tempLogoBytes,
            fileOptions: const FileOptions(contentType: 'image/png'),
          );

      // Delete the temporary file
      await _supabase.storage.from(_temporaryBucket).remove([tempFileName]);

      // Get the public URL
      final publicUrl = _supabase.storage
          .from(_finalBucket)
          .getPublicUrl(finalFileName);

      print('Logo finalized: $finalFileName');
      return publicUrl;
    } catch (e) {
      print('Error finalizing logo: $e');
      rethrow;
    }
  }

  // Delete temporary logos (for cleanup or cancelled orders)
  Future<void> deleteTemporaryLogo(String fileName) async {
    try {
      await _supabase.storage.from(_temporaryBucket).remove([fileName]);

      print('Temporary logo deleted: $fileName');
    } catch (e) {
      print('Error deleting temporary logo: $e');
      // Don't rethrow as this is a cleanup operation
    }
  }
}
