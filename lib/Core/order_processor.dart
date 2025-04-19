import 'package:custom_ware_clothes/services/purchase_notification_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Handles order processing and database updates
class OrderProcessor {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Process a new order
  /// Returns the created order ID if successful
  Future<String?> processOrder({
    required Map<String, dynamic> customerInfo,
    required List<Map<String, dynamic>> orderItems,
    required Map<String, dynamic> paymentInfo,
    Map<String, dynamic>? uploadedLogo,
    String currency = 'ETB',
    String shippingMethod = 'Standard Delivery',
    double? shippingCost,
    double? tax,
  }) async {
    try {
      // Calculate order totals
      double subtotal = 0;
      for (var item in orderItems) {
        subtotal += (item['quantity'] as num) * (item['unitPrice'] as num);
      }

      shippingCost ??= 0.0;
      tax ??= 0.0;
      final totalAmount = subtotal + shippingCost + tax;

      // Create order in database
      final orderResponse =
          await _supabase
              .from('orders')
              .insert({
                'customer_id':
                    customerInfo['customerId'], // If you have a customers table
                'status': 'pending',
                'total_amount': totalAmount,
                'subtotal': subtotal,
                'shipping_cost': shippingCost,
                'tax': tax,
                'currency': currency,
                'shipping_method': shippingMethod,
                'payment_method': paymentInfo['method'],
                'payment_status': paymentInfo['status'],
                'transaction_id': paymentInfo['transactionId'],
                'customer_name': customerInfo['fullName'],
                'customer_email': customerInfo['email'],
                'customer_phone': customerInfo['phone'],
                'shipping_address': customerInfo['address'],
                'shipping_city': customerInfo['city'],
                'shipping_state': customerInfo['state'] ?? '',
                'shipping_postal_code': customerInfo['postalCode'],
                'shipping_country': customerInfo['country'],
                'notes': customerInfo['notes'] ?? '',
                'created_at': DateTime.now().toIso8601String(),
              })
              .select()
              .single();

      final orderId = orderResponse['id'].toString();

      // Insert order items
      for (var item in orderItems) {
        await _supabase.from('order_items').insert({
          'order_id': orderId,
          'product_id': item['productId'],
          'product_name': item['name'],
          'quantity': item['quantity'],
          'unit_price': item['unitPrice'],
          'total_price': (item['quantity'] as num) * (item['unitPrice'] as num),
          'size': item['size'],
          'color': item['color'],
        });
      }

      // Insert logo information if provided
      if (uploadedLogo != null && uploadedLogo['url'] != null) {
        await _supabase.from('order_logos').insert({
          'order_id': orderId,
          'file_name': uploadedLogo['fileName'] ?? 'logo.png',
          'file_type': uploadedLogo['fileType'] ?? 'image/png',
          'url': uploadedLogo['url'],
        });
      }

      return orderId;
    } catch (e) {
      print('Error processing order: $e');
      return null;
    }
  }

  /// Mark an order as completed
  Future<bool> completeOrder(String orderId) async {
    try {
      await _supabase
          .from('orders')
          .update({'status': 'completed'})
          .eq('id', orderId);
      return true;
    } catch (e) {
      print('Error completing order: $e');
      return false;
    }
  }

  /// Cancel an order
  Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      await _supabase
          .from('orders')
          .update({'status': 'cancelled', 'cancellation_reason': reason})
          .eq('id', orderId);
      return true;
    } catch (e) {
      print('Error cancelling order: $e');
      return false;
    }
  }
}
