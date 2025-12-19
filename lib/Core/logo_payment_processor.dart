import 'package:custom_ware_clothes/Core/logo_storage_service.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';

class LogoPaymentProcessor {
  final LogoStorageService _logoStorageService;
  final CustomLogoView _customLogoView;

  LogoPaymentProcessor({
    LogoStorageService? logoStorageService,
    CustomLogoView? customLogoView,
  }) : _logoStorageService = logoStorageService ?? LogoStorageService(),
       _customLogoView = customLogoView ?? CustomLogoView();

  // Process and finalize logo after payment verification
  Future<CustomLogo?> processLogoAfterPayment({
    required String txRef,
    required String logoId,
    required String userId,
    required String orderId,
    required String paymentMethod,
  }) async {
    try {
      print(
        'LogoPaymentProcessor: Starting logo processing for logoId: $logoId',
      );

      // 1. Get the temporary logo details first (don't verify payment again - it's already verified)
      final List<CustomLogo> unpaidLogos = await _customLogoView.getUnpaidLogos(
        userId,
      );

      print(
        'LogoPaymentProcessor: Found ${unpaidLogos.length} unpaid logos for user',
      );

      if (unpaidLogos.isEmpty) {
        print('LogoPaymentProcessor: No unpaid logos found for user $userId');
        return null;
      }

      CustomLogo? customLogo;
      try {
        customLogo = unpaidLogos.firstWhere((logo) => logo.id == logoId);
      } catch (e) {
        // If specific logo not found, use the most recent one
        print(
          'LogoPaymentProcessor: Specific logo $logoId not found, using most recent',
        );
        customLogo = unpaidLogos.first;
      }

      print(
        'LogoPaymentProcessor: Processing logo with fileName: ${customLogo.fileName}',
      );

      // 2. Move the logo from temporary to permanent storage
      String publicUrl;
      try {
        publicUrl = await _logoStorageService.finalizeLogo(
          customLogo.fileName,
          userId,
          orderId,
        );
        print('LogoPaymentProcessor: Logo finalized with URL: $publicUrl');
      } catch (storageError) {
        print(
          'LogoPaymentProcessor: Storage error during finalization: $storageError',
        );
        // If storage finalization fails, try to use the existing temp URL
        // and just update the database record
        if (customLogo.publicUrl.isNotEmpty) {
          publicUrl = customLogo.publicUrl;
          print('LogoPaymentProcessor: Using existing temp URL: $publicUrl');
        } else {
          rethrow;
        }
      }

      // 3. Update the logo record in the database
      final finalizedLogo = await _customLogoView.finalizeLogoAfterPayment(
        logoId: customLogo.id,
        orderId: orderId,
        newFileName: publicUrl.split('/').last,
        newPublicUrl: publicUrl,
      );

      if (finalizedLogo == null) {
        print('LogoPaymentProcessor: Failed to update logo record in database');
        return null;
      }

      print('LogoPaymentProcessor: Logo successfully finalized and saved');
      return finalizedLogo;
    } catch (e, stackTrace) {
      print('LogoPaymentProcessor: Error processing logo after payment: $e');
      print('LogoPaymentProcessor: Stack trace: $stackTrace');
      return null;
    }
  }
}
