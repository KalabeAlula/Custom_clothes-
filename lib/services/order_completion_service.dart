import 'package:custom_ware_clothes/Core/order_processor.dart';
import 'package:custom_ware_clothes/model/customLogo.dart';
import 'package:custom_ware_clothes/model/order.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/services/order_notification_service.dart';
import 'package:custom_ware_clothes/services/purchase_notification_service.dart';
import 'package:custom_ware_clothes/model/user.dart' as app_models;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service that handles the complete order flow:
/// 1. Save order data to Supabase
/// 2. Send email notification to admin
class OrderCompletionService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final OrderProcessor _orderProcessor = OrderProcessor();

  /// Complete an order with the order object model approach
  /// This uses OrderNotificationService and is compatible with the existing checkout flow
  Future<bool> completeOrderWithNotification({
    required Order order,
    required app_models.User user,
    required Payment payment,
    CustomLogo? customLogo,
  }) async {
    try {
      print('OrderCompletionService: Processing order #${order.id}');

      // 1. Ensure the order is properly saved in Supabase first
      // Update order status if needed
      if (order.status != 'completed' || order.paymentStatus != 'completed') {
        await _supabase
            .from('orders')
            .update({'status': 'completed', 'payment_status': 'completed'})
            .eq('id', order.id);
      }

      // 2. Associate logo with the order if provided
      if (customLogo != null) {
        await _supabase
            .from('custom_logos')
            .update({'order_id': order.id, 'is_paid': true})
            .eq('id', customLogo.id);
      }

      // 3. Only after data is saved, send the email notification
      final notificationSent =
          await OrderNotificationService.sendOrderNotification(
            order: order,
            user: user,
            payment: payment,
            customLogo: customLogo,
          );

      return notificationSent;
    } catch (e) {
      print('OrderCompletionService: Error completing order - $e');
      return false;
    }
  }

  /// Complete an order with the key-value map approach
  /// This uses PurchaseNotificationService and mirrors the contact form structure
  Future<String?> completeOrderWithPurchaseNotification({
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
      print(
        'OrderCompletionService: Processing order with purchase notification',
      );

      // 1. Save the order data to Supabase
      final orderId = await _orderProcessor.processOrder(
        customerInfo: customerInfo,
        orderItems: orderItems,
        paymentInfo: paymentInfo,
        uploadedLogo: uploadedLogo,
        currency: currency,
        shippingMethod: shippingMethod,
        shippingCost: shippingCost,
        tax: tax,
      );

      if (orderId == null) {
        print('OrderCompletionService: Failed to save order to database');
        return null;
      }

      // 1.5 Decrement Stock
      await _decrementStock(orderItems);

      // 2. Prepare order details for email
      final subtotal = orderItems.fold<double>(
        0,
        (total, item) =>
            total + ((item['quantity'] as num) * (item['unitPrice'] as num)),
      );

      shippingCost ??= 0.0;
      tax ??= 0.0;
      final totalAmount = subtotal + shippingCost + tax;

      final emailOrderDetails = {
        'orderId': orderId,
        'orderDate': DateTime.now().toIso8601String(),
        'currency': currency,
        'subtotal': subtotal,
        'shippingCost': shippingCost,
        'tax': tax,
        'totalAmount': totalAmount,
        'shippingMethod': shippingMethod,
        'items': orderItems,
      };

      // 3. Send email notification
      await PurchaseNotificationService.sendPurchaseNotification(
        customerInfo: customerInfo,
        orderDetails: emailOrderDetails,
        paymentInfo: paymentInfo,
        uploadedLogo: uploadedLogo,
      );

      return orderId;
    } catch (e) {
      print('OrderCompletionService: Error processing order - $e');
      return null;
    }
  }

  /// Decrement stock for the purchased items
  Future<void> _decrementStock(List<Map<String, dynamic>> orderItems) async {
    print('OrderCompletionService: Decrementing stock for ${orderItems.length} items');
    for (final item in orderItems) {
      try {
        final productName = item['name'];
        final colorHex = item['color']; // Expected format: #RRGGBB
        final size = item['size'];
        final quantity = item['quantity'] as int;

        print('Processing stock update for: $productName, $colorHex, $size, qty: $quantity');

        // We need to find the variant ID first. 
        // This is a bit inefficient (name -> product -> variant), but orderItems currently 
        // rely on names/descriptions rather than IDs in some flows. 
        // Ideally we should pass IDs, but let's try to lookup.
        
        // Strategy: 
        // 1. Get Product ID by Name
        final productResponse = await _supabase
            .from('products')
            .select('id')
            .eq('name', productName)
            .maybeSingle();

        if (productResponse == null) {
           print('Warning: Product not found for stock update: $productName');
           continue; 
        }
        final productId = productResponse['id'];

        // 2. Get Variant by Product ID, Color, Size
        // We need to handle color matching carefully. 
        // The item['color'] is likely a hex string. 
        // The DB stores color as '0xFF...' or similar depending on how it was saved.
        // Let's assume the DB stores exactly what we have or we might need conversion.
        // Looking at ProductVariant.fromJson, it replaces '#' with '0xFF'. 
        // So checking the DB, it likely stores '#RRGGBB' or similar string.
        
        final variantResponse = await _supabase
            .from('product_variants')
            .select('id, stock_quantity')
            .eq('product_id', productId)
            .eq('size', size)
            //.eq('color', colorHex) // This might be tricky if formats differ
            .filter('color', 'ilike', colorHex) // Case insensitive match attempts
            .maybeSingle();

        if (variantResponse == null) {
          print('Warning: Variant not found for stock update: $productName, $colorHex, $size');
          continue;
        }

        final variantId = variantResponse['id'];
        final currentStock = variantResponse['stock_quantity'] as int;
        
        final newStock = currentStock - quantity;
        
        if (newStock < 0) {
           print('Warning: Stock going negative for variant $variantId. Current: $currentStock, Deducting: $quantity');
        }

        // 3. Update Stock
        await _supabase
            .from('product_variants')
            .update({'stock_quantity': newStock})
            .eq('id', variantId);
            
        print('Stock updated for variant $variantId: $currentStock -> $newStock');

      } catch (e) {
        print('Error decrementing stock for item: $e');
        // Don't fail the whole order for stock error, just log it
      }
    }
  }

  /// Manually resend a notification for an existing order
  Future<bool> resendOrderNotification(String orderId) async {
    try {
      // Fetch order details from Supabase
      final orderResponse =
          await _supabase
              .from('orders')
              .select('*, order_items(*)')
              .eq('id', orderId)
              .single();

      // Fetch user details
      final userResponse =
          await _supabase
              .from('users')
              .select()
              .eq('id', orderResponse['customer_id'])
              .single();

      // Fetch payment information
      final paymentResponse =
          await _supabase
              .from('payments')
              .select()
              .eq('order_id', orderId)
              .maybeSingle();

      // Fetch any logo associated with this order
      final logoResponse =
          await _supabase
              .from('order_logos')
              .select()
              .eq('order_id', orderId)
              .maybeSingle();

      // Map data to the format expected by PurchaseNotificationService
      final customerInfo = {
        'customerId': orderResponse['customer_id'],
        'fullName': orderResponse['customer_name'],
        'email': orderResponse['customer_email'],
        'phone': orderResponse['customer_phone'],
        'address': orderResponse['shipping_address'],
        'city': orderResponse['shipping_city'],
        'state': orderResponse['shipping_state'],
        'postalCode': orderResponse['shipping_postal_code'],
        'country': orderResponse['shipping_country'],
        'notes': orderResponse['notes'],
      };

      final orderItems =
          (orderResponse['order_items'] as List<dynamic>)
              .map(
                (item) => {
                  'name': item['product_name'],
                  'quantity': item['quantity'],
                  'size': item['size'],
                  'color': item['color'],
                  'unitPrice': item['unit_price'],
                  'totalPrice': item['total_price'],
                },
              )
              .toList();

      final orderDetails = {
        'orderId': orderId,
        'orderDate': orderResponse['created_at'],
        'currency': orderResponse['currency'],
        'subtotal': orderResponse['subtotal'],
        'shippingCost': orderResponse['shipping_cost'],
        'tax': orderResponse['tax'],
        'totalAmount': orderResponse['total_amount'],
        'shippingMethod': orderResponse['shipping_method'],
        'items': orderItems,
      };

      final paymentInfo =
          paymentResponse != null
              ? {
                'method': orderResponse['payment_method'],
                'transactionId': orderResponse['transaction_id'],
                'status': orderResponse['payment_status'],
                'date': orderResponse['created_at'],
              }
              : {
                'method': 'Unknown',
                'transactionId': 'Unknown',
                'status': orderResponse['payment_status'],
                'date': orderResponse['created_at'],
              };

      Map<String, dynamic>? uploadedLogo;
      if (logoResponse != null) {
        uploadedLogo = {
          'fileName': logoResponse['file_name'],
          'fileType': logoResponse['file_type'],
          'url': logoResponse['url'],
        };
      }

      // Send the notification
      final success =
          await PurchaseNotificationService.sendPurchaseNotification(
            customerInfo: customerInfo,
            orderDetails: orderDetails,
            paymentInfo: paymentInfo,
            uploadedLogo: uploadedLogo,
          );

      return success;
    } catch (e) {
      print('OrderCompletionService: Error resending notification - $e');
      return false;
    }
  }
}
