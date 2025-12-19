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
      print(
        'LogoStorageService: Starting finalization for file: $tempFileName',
      );

      // Download the temporary file
      Uint8List tempLogoBytes;
      try {
        tempLogoBytes = await _supabase.storage
            .from(_temporaryBucket)
            .download(tempFileName);
        print(
          'LogoStorageService: Downloaded temp file, size: ${tempLogoBytes.length} bytes',
        );
      } catch (downloadError) {
        print(
          'LogoStorageService: Failed to download from temp bucket: $downloadError',
        );
        print(
          'LogoStorageService: Bucket: $_temporaryBucket, File: $tempFileName',
        );
        rethrow;
      }

      // Create a new filename for the permanent storage
      final finalFileName =
          'logos/${userId}_${orderId}_${DateTime.now().millisecondsSinceEpoch}.png';

      // Upload to the final bucket
      try {
        await _supabase.storage
            .from(_finalBucket)
            .uploadBinary(
              finalFileName,
              tempLogoBytes,
              fileOptions: const FileOptions(contentType: 'image/png'),
            );
        print('LogoStorageService: Uploaded to final bucket: $finalFileName');
      } catch (uploadError) {
        print(
          'LogoStorageService: Failed to upload to final bucket: $uploadError',
        );
        print(
          'LogoStorageService: Bucket: $_finalBucket, File: $finalFileName',
        );
        rethrow;
      }

      // Delete the temporary file (don't fail if this doesn't work)
      try {
        await _supabase.storage.from(_temporaryBucket).remove([tempFileName]);
        print('LogoStorageService: Deleted temp file: $tempFileName');
      } catch (deleteError) {
        print(
          'LogoStorageService: Warning - failed to delete temp file: $deleteError',
        );
        // Don't rethrow - the main operation succeeded
      }

      // Get the public URL
      final publicUrl = _supabase.storage
          .from(_finalBucket)
          .getPublicUrl(finalFileName);

      print('LogoStorageService: Logo finalized with URL: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('LogoStorageService: Error finalizing logo: $e');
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
