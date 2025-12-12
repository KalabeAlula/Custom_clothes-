import 'package:custom_ware_clothes/model/payment.dart' as custom;
import 'package:supabase_flutter/supabase_flutter.dart';

class Paymentview {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<custom.Payment?> getPaymentByOrder(String orderId) async {
    try {
      final response =
          await _supabase
              .from('payments')
              .select()
              .eq('order_id', orderId)
              .single();
      return custom.Payment.fromJson(response);
    } catch (e) {
      print('Error fetching payment for order $orderId: $e');
      return null;
    }
  }

  Future<custom.Payment?> getPaymentById(int paymentId) async {
    try {
      final response =
          await _supabase
              .from('payments')
              .select()
              .eq('id', paymentId)
              .single();
      return custom.Payment.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('Payment not found: $paymentId');
        return null;
      }
      print('Error fetching payment by id: $e');
      return null;
    } catch (e) {
      print('Generic error fetching payment by id: $e');
      return null;
    }
  }

  Future<custom.Payment?> createPayment(custom.Payment payment) async {
    try {
      final response =
          await _supabase
              .from('payments')
              .insert({
                'user_id': payment.userId,
                'order_id': payment.orderId,
                'amount': payment.amount,
                'order_number': payment.orderNumber,
                'status': payment.status,
                'chapa_tx_ref': payment.chapaTxRef,
                'tele_birr_tx_ref': payment.teleBirrTxRef,
                'payment_method': payment.paymentMethod,
                'created_at': payment.createdAt.toIso8601String(),
                'updated_at': payment.updatedAt?.toIso8601String(),
                'metadata': payment.metadata,
                'retry_count': payment.retryCount,
                'last_retry_at': payment.lastRetryAt?.toIso8601String(),
                'failure_reason': payment.failureReason,
                'is_verified': payment.isVerified,
              })
              .select()
              .single();
      return custom.Payment.fromJson(response);
    } catch (e) {
      print('Error creating payment: $e');
      return null;
    }
  }

  Future<void> updatePayment(custom.Payment payment) async {
    try {
      await _supabase
          .from('payments')
          .update({
            'order_number': payment.orderNumber,
            'status': payment.status,
            'payment_method': payment.paymentMethod,
            'updated_at': DateTime.now().toIso8601String(),
            'metadata': payment.metadata,
            'retry_count': payment.retryCount,
            'last_retry_at': payment.lastRetryAt?.toIso8601String(),
            'failure_reason': payment.failureReason,
            'is_verified': payment.isVerified,
          })
          .eq('id', payment.id);
    } catch (e) {
      print('Error updating payment: $e');
      rethrow;
    }
  }

  Future<void> updatePaymentStatus(int paymentId, String status) async {
    try {
      await _supabase
          .from('payments')
          .update({'status': status})
          .eq('id', paymentId);
    } catch (e) {
      print('Error updating payment status: $e');
      rethrow;
    }
  }

  Future<void> deletePayment(int paymentId) async {
    try {
      await _supabase.from('payments').delete().eq('id', paymentId);
    } catch (e) {
      print('Error deleting payment: $e');
      rethrow;
    }
  }
}
