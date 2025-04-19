import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/user.dart' as app_models;
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:custom_ware_clothes/services/order_completion_service.dart';
import 'package:custom_ware_clothes/services/order_notification_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for handling checkout process including order notification
class CheckoutService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final OrderCompletionService _orderCompletionService =
      OrderCompletionService();

  /// Process a successful checkout and send order notification
  Future<bool> processSuccessfulCheckout({
    required Order order,
    required Payment payment,
    CustomLogo? customLogo,
  }) async {
    try {
      print(
        'CheckoutService: Processing successful checkout for order #${order.id}',
      );

      // Get the user information
      final userData =
          await _supabase
              .from('users')
              .select()
              .eq('id', order.userId)
              .single();

      final user = app_models.User.fromJson(userData);

      // Delegate to OrderCompletionService to handle Supabase updates and email sending
      final success = await _orderCompletionService
          .completeOrderWithNotification(
            order: order,
            user: user,
            payment: payment,
            customLogo: customLogo,
          );

      if (!success) {
        print(
          'CheckoutService: Warning - Order processed but email notification failed',
        );
      }

      return true;
    } catch (e) {
      print('CheckoutService: Error processing checkout - $e');
      return false;
    }
  }

  /// Fetch all data needed for an order notification by orderId
  Future<Map<String, dynamic>?> getOrderNotificationData(String orderId) async {
    try {
      // Get the order with items
      final orderData =
          await _supabase
              .from('orders')
              .select('*, order_items(*)')
              .eq('id', orderId)
              .single();

      final order = Order.fromJson(orderData);

      // Get the user who placed the order
      final userData =
          await _supabase
              .from('users')
              .select()
              .eq('id', order.userId)
              .single();

      final user = app_models.User.fromJson(userData);

      // Get the payment information
      final paymentData =
          await _supabase
              .from('payments')
              .select()
              .eq('order_id', orderId)
              .single();

      final payment = Payment.fromJson(paymentData);

      // Get any custom logo associated with the order
      final logoData =
          await _supabase
              .from('custom_logos')
              .select()
              .eq('order_id', orderId)
              .maybeSingle();

      CustomLogo? customLogo;
      if (logoData != null) {
        customLogo = CustomLogo.fromJson(logoData);
      }

      return {
        'order': order,
        'user': user,
        'payment': payment,
        'customLogo': customLogo,
      };
    } catch (e) {
      print('CheckoutService: Error fetching order notification data - $e');
      return null;
    }
  }

  /// Manually send an order notification for an existing order
  Future<bool> sendOrderNotificationForExistingOrder(String orderId) async {
    try {
      // Get all the required data
      final data = await getOrderNotificationData(orderId);

      if (data == null) {
        print('CheckoutService: Failed to get order data for notification');
        return false;
      }

      // Use OrderCompletionService to ensure data integrity and send notification
      return await _orderCompletionService.completeOrderWithNotification(
        order: data['order'],
        user: data['user'],
        payment: data['payment'],
        customLogo: data['customLogo'],
      );
    } catch (e) {
      print(
        'CheckoutService: Error sending notification for existing order - $e',
      );
      return false;
    }
  }
}
