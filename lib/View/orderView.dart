import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Orderview {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<custom.Order>> getUserOrders(String userId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('''
        *,
        order_items!order_id(*, product_variants!product_variant_id(*))
      ''')
          .eq('user_id', userId);
      return (response as List<dynamic>)
          .map((o) => custom.Order.fromJson(o as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching user orders: $e');
      return [];
    }
  }

  Future<custom.Order?> getOrderById(String orderId) async {
    try {
      final response =
          await _supabase
              .from('orders')
              .select('''
        *,
        order_items!order_id(*, product_variants!product_variant_id(*))
      ''')
              .eq('id', orderId)
              .single();
      return custom.Order.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('Order not found: $orderId');
        return null;
      }
      print('Error fetching order by ID: $e');
      return null;
    } catch (e) {
      print('Generic error fetching order by ID: $e');
      return null;
    }
  }

  Future<custom.Order?> createOrder(custom.Order order) async {
    try {
      final response =
          await _supabase
              .from('orders')
              .insert({
                'user_id': order.userId,
                'email': order.email,
                'full_name': order.fullName,
                'total_price': order.totalPrice,
                'status': order.status,
                'payment_status': order.paymentStatus,
                'chapa_tx_ref': order.chapaTxRef,
                'order_date': order.orderDate?.toIso8601String(),
                'shipping_address': order.shippingAddress,
                'is_large_order':
                    order.items.fold<int>(
                      0,
                      (sum, item) => sum + item.quantity,
                    ) >
                    50,
                'total_items': order.items.fold<int>(
                  0,
                  (sum, item) => sum + item.quantity,
                ),
                'remaining_balance':
                    order.items.fold<int>(
                              0,
                              (sum, item) => sum + item.quantity,
                            ) >
                            50
                        ? order.totalPrice * 0.5
                        : 0.0,
              })
              .select()
              .single();

      final orderId = response['id'].toString();
      await _supabase
          .from('order_items')
          .insert(
            order.items
                .map(
                  (item) => {
                    'order_id': orderId,
                    'product_id': item.productId,
                    'product_variant_id': item.productVariantId,
                    'name': item.name,
                    'price': item.price,
                    'quantity': item.quantity,
                    'color': colorToHex(item.color),
                  },
                )
                .toList(),
          );

      final fullResponse =
          await _supabase
              .from('orders')
              .select('''
      id, user_id, email, full_name, total_price, status, payment_status, chapa_tx_ref, order_date, shipping_address,
      order_items(id, order_id, product_id, product_variant_id, name, price, quantity, color)
    ''')
              .eq('id', orderId)
              .single();

      return custom.Order.fromJson(fullResponse);
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  Future<void> updateOrder(custom.Order order) async {
    try {
      final itemsAsJson = order.items.map((item) => item.toJson()).toList();
      await _supabase
          .from('orders')
          .update({
            'items': itemsAsJson,
            'total_price': order.totalPrice,
            'status': order.status,
            'payment_status': order.paymentStatus,
            'order_date': order.orderDate?.toIso8601String(),
            'shipping_address': order.shippingAddress,
          })
          .eq('id', order.id);
    } catch (e) {
      print('Error updating order: $e');
      rethrow;
    }
  }

  Future<void> deleteOrder(String orderId) async {
    try {
      await _supabase.from('orders').delete().eq('id', orderId);
    } catch (e) {
      print('Error deleting order: $e');
      rethrow;
    }
  }

  Future<List<custom.Order>> getAllOrders() async {
    try {
      final response = await _supabase.from('orders').select('''
      *,
      order_items!order_id(*, product_variants!product_variant_id(*))
    ''');
      return (response as List<dynamic>)
          .map((o) => custom.Order.fromJson(o as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching all orders: $e');
      return [];
    }
  }
}
