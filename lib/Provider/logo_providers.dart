import 'package:custom_ware_clothes/Core/logo_payment_processor.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Provider for the logo payment processor
final logoPaymentProcessorProvider = Provider<LogoPaymentProcessor>(
  (ref) => LogoPaymentProcessor(),
);

// Provider for getting a user's unpaid logos
final unpaidLogosProvider = FutureProvider.family<List<CustomLogo>, String>((
  ref,
  userId,
) async {
  final customLogoViewModel = ref.read(customLogoViewModelProvider);
  return await customLogoViewModel.getUnpaidLogos(userId);
});

// Provider for getting a user's paid logos
final userLogosProvider = FutureProvider.family<List<CustomLogo>, String>((
  ref,
  userId,
) async {
  final customLogoViewModel = ref.read(customLogoViewModelProvider);
  return await customLogoViewModel.getUserLogos(userId);
});

// Provider for getting a logo for a specific order
final orderLogoProvider = FutureProvider.family<CustomLogo?, String>((
  ref,
  orderId,
) async {
  final customLogoViewModel = ref.read(customLogoViewModelProvider);
  return await customLogoViewModel.getLogoForOrder(orderId);
});
