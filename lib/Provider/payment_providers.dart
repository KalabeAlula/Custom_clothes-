import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/payment.dart' as custom;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final paymentByOrderIdProvider = FutureProvider.family<custom.Payment?, String>(
  (ref, orderId) async {
    final paymentViewModel = ref.read(paymentViewModelProvider);
    return await paymentViewModel.getPaymentByOrder(orderId);
  },
);
