import 'package:custom_ware_clothes/Core/chapa_service.dart';
import 'package:custom_ware_clothes/Core/telebirr_service.dart';
import 'package:custom_ware_clothes/Core/logo_storage_service.dart';
import 'package:custom_ware_clothes/View/CustomLogoView.dart';
import 'package:custom_ware_clothes/View/paymentView.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:custom_ware_clothes/model/payment.dart';

class LogoPaymentProcessor {
  final LogoStorageService _logoStorageService;
  final CustomLogoView _customLogoView;
  final Paymentview _paymentView;

  LogoPaymentProcessor({
    LogoStorageService? logoStorageService,
    CustomLogoView? customLogoView,
    Paymentview? paymentView,
  }) : _logoStorageService = logoStorageService ?? LogoStorageService(),
       _customLogoView = customLogoView ?? CustomLogoView(),
       _paymentView = paymentView ?? Paymentview();

  // Process and finalize logo after payment verification
  Future<CustomLogo?> processLogoAfterPayment({
    required String txRef,
    required String logoId,
    required String userId,
    required String orderId,
    required String paymentMethod,
  }) async {
    try {
      // 1. Verify payment status
      Map<String, dynamic> verificationResult;
      if (paymentMethod == 'Telebirr') {
        verificationResult = await TelebirrService.verifyPayment(txRef);
      } else {
        verificationResult = await ChapaService.verifyPayment(txRef);
      }

      if (!verificationResult['success']) {
        print('Payment verification failed: ${verificationResult['message']}');
        return null;
      }

      // 2. Get the temporary logo details
      final List<CustomLogo> unpaidLogos = await _customLogoView.getUnpaidLogos(
        userId,
      );
      final customLogo = unpaidLogos.firstWhere(
        (logo) => logo.id == logoId,
        orElse: () => throw Exception('Logo not found'),
      );

      // 3. Move the logo from temporary to permanent storage
      final String publicUrl = await _logoStorageService.finalizeLogo(
        customLogo.fileName,
        userId,
        orderId,
      );

      // 4. Update the logo record in the database
      final finalizedLogo = await _customLogoView.finalizeLogoAfterPayment(
        logoId: logoId,
        orderId: orderId,
        newFileName: publicUrl.split('/').last,
        newPublicUrl: publicUrl,
      );

      // 5. Create payment record
      final payment = Payment(
        id: 0, // Will be assigned by the database
        userId: userId,
        orderId: orderId,
        amount: verificationResult['data']['amount'] as double,
        orderNumber: orderId.toString(),
        status: 'completed',
        chapaTxRef: paymentMethod == 'Chapa' ? txRef : null,
        teleBirrTxRef: paymentMethod == 'Telebirr' ? txRef : null,
        createdAt: DateTime.now(),
        paymentMethod: paymentMethod,
      );

      await _paymentView.createPayment(payment);

      return finalizedLogo;
    } catch (e) {
      print('Error processing logo after payment: $e');
      return null;
    }
  }
}
