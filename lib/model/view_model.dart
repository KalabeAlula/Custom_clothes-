import 'dart:io';
import 'dart:ui';
import 'package:custom_ware_clothes/model/supabase_tables.dart' as custom;
import 'package:supabase_flutter/supabase_flutter.dart';

class AppViewModel {
  final SupabaseClient _supabase = Supabase.instance.client;

  ///////////////////////////
  // User Operations //
  ///////////////////////////
  Future<custom.User?> createUser(custom.User user) async {
    try {
      final response =
          await _supabase
              .from('users')
              .insert({
                'id': user.id,
                'email': user.email,
                'full_name': user.fullName, // Match Supabase column name
                'phone': user.phone,
                'address': user.address,
                'role': user.role,
                'last_login': user.lastLogin?.toIso8601String(),
              })
              .select()
              .single();
      return custom.User.fromJson(response);
    } catch (e) {
      print('Error creating user: $e');
      return null;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      await _supabase.from('users').delete().eq('id', userId);
    } catch (e) {
      print('Error deleting user: $e');
      rethrow;
    }
  }

  Future<custom.User?> getUser(String userId) async {
    try {
      final response =
          await _supabase.from('users').select().eq('id', userId).single();
      return custom.User.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('User not found: $userId');
        return null;
      }
      print('Error fetching user: $e');
      return null;
    } catch (e) {
      print('Generic error fetching user: $e');
      return null;
    }
  }

  Future<void> updateUser(custom.User user) async {
    try {
      await _supabase
          .from('users')
          .update({
            'email': user.email,
            'full_name': user.fullName,
            'phone': user.phone,
            'address': user.address,
            'role': user.role,
            'last_login': user.lastLogin?.toIso8601String(),
          })
          .eq('id', user.id);
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  ///////////////////////////
  // Product Operations //
  ///////////////////////////

  Future<List<custom.Product>> getAllProducts() async {
    try {
      final response = await _supabase.from('products').select('''
        *,
        categories!category_id(name)
      ''');
      return (response as List<dynamic>).map((p) {
        final productJson = p as Map<String, dynamic>;
        // Map category name from the joined categories table
        productJson['category'] = productJson['categories']?['name'] as String?;
        return custom.Product.fromJson(productJson);
      }).toList();
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }

  Future<List<custom.Product>> getProductsByCategory(int categoryId) async {
    try {
      final response = await _supabase
          .from('products')
          .select('''
        *,
        categories!category_id(name)
      ''')
          .eq('category_id', categoryId);
      return (response as List<dynamic>).map((p) {
        final productJson = p as Map<String, dynamic>;
        productJson['category'] = productJson['categories']?['name'] as String?;
        return custom.Product.fromJson(productJson);
      }).toList();
    } catch (e) {
      print('Error fetching products by category $categoryId: $e');
      return [];
    }
  }

  Future<custom.Product?> getProductById(int productId) async {
    try {
      final response =
          await _supabase
              .from('products')
              .select('''
        *,
        categories!category_id(name)
      ''')
              .eq('id', productId)
              .single();
      response['category'] = response['categories']?['name'] as String?;
      return custom.Product.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('Product not found: $productId');
        return null;
      }
      print('Error fetching product: $e');
      return null;
    } catch (e) {
      print('Generic error fetching product: $e');
      return null;
    }
  }

  Future<custom.Product?> createProduct(custom.Product product) async {
    try {
      final colorsAsStrings =
          product.availableColors.map((c) => c.toHex()).toList();
      final response =
          await _supabase
              .from('products')
              .insert({
                'name': product.name,
                'available_colors': colorsAsStrings,
                'description': product.description,
                'price': product.price,
                'sizes': product.sizes, // Note: Supabase column name is 'sizes'
                'image_url': product.imageUrl,
                'category_id':
                    product.category != null
                        ? (await _getCategoryIdByName(product.category!))
                        : null,
                'stock_quantity': product.stockQuantity,
              })
              .select()
              .single();
      return custom.Product.fromJson(response);
    } catch (e) {
      print('Error creating product: $e');
      return null;
    }
  }

  Future<void> updateProduct(custom.Product product) async {
    try {
      final colorsAsStrings =
          product.availableColors.map((c) => c.toHex()).toList();
      await _supabase
          .from('products')
          .update({
            'name': product.name,
            'available_colors': colorsAsStrings,
            'description': product.description,
            'price': product.price,
            'sizes': product.sizes,
            'image_url': product.imageUrl,
            'category_id':
                product.category != null
                    ? (await _getCategoryIdByName(product.category!))
                    : null,
            'stock_quantity': product.stockQuantity,
          })
          .eq('id', product.id);
    } catch (e) {
      print('Error updating product: $e');
      rethrow;
    }
  }

  Future<void> deleteProduct(int productId) async {
    try {
      await _supabase.from('products').delete().eq('id', productId);
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
    }
  }

  ///////////////////////////
  // Product Variant Operations //
  ///////////////////////////

  Future<List<custom.ProductVariant>> getProductVariants(int productId) async {
    try {
      final response = await _supabase
          .from('product_variants')
          .select()
          .eq('product_id', productId);
      return (response as List<dynamic>)
          .map((v) => custom.ProductVariant.fromJson(v as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching product variants for product $productId: $e');
      return [];
    }
  }

  Future<custom.ProductVariant?> getProductVariantById(int variantId) async {
    try {
      final response =
          await _supabase
              .from('product_variants')
              .select()
              .eq('id', variantId)
              .single();
      return custom.ProductVariant.fromJson(response);
    } on PostgrestException catch (e) {
      if (e.code == 'PGRST116') {
        print('Product variant not found: $variantId');
        return null;
      }
      print('Error fetching product variant: $e');
      return null;
    } catch (e) {
      print('Generic error fetching product variant: $e');
      return null;
    }
  }

  Future<custom.ProductVariant?> createProductVariant(
    custom.ProductVariant variant,
  ) async {
    try {
      final response =
          await _supabase
              .from('product_variants')
              .insert({
                'product_id': variant.productId,
                'color': variant.color.toHex(),
                'size': variant.size,
                'stock_quantity': variant.stockQuantity,
              })
              .select()
              .single();
      return custom.ProductVariant.fromJson(response);
    } catch (e) {
      print('Error creating product variant: $e');
      return null;
    }
  }

  Future<void> updateProductVariant(custom.ProductVariant variant) async {
    try {
      await _supabase
          .from('product_variants')
          .update({
            'product_id': variant.productId,
            'color': variant.color.toHex(),
            'size': variant.size,
            'stock_quantity': variant.stockQuantity,
          })
          .eq('id', variant.id);
    } catch (e) {
      print('Error updating product variant: $e');
      rethrow;
    }
  }

  Future<void> deleteProductVariant(int variantId) async {
    try {
      await _supabase.from('product_variants').delete().eq('id', variantId);
    } catch (e) {
      print('Error deleting product variant: $e');
      rethrow;
    }
  }

  Future<int?> getProductVariantId(
    int productId,
    Color color,
    String size,
  ) async {
    try {
      final response =
          await _supabase
              .from('product_variants')
              .select('id')
              .eq('product_id', productId)
              .eq('color', color.toHex())
              .eq('size', size)
              .maybeSingle();
      return response != null ? response['id'] as int : null;
    } catch (e) {
      print('Error fetching product variant ID: $e');
      return null;
    }
  }

  ///////////////////////////
  // Cart Operations //
  ///////////////////////////

  Future<List<custom.CartItem>> getUserCartItems(String userId) async {
    try {
      final response = await _supabase
          .from('cart_items')
          .select('''
        *,
        products!product_id(*),
        product_variants!product_variant_id(*)
      ''')
          .eq('user_id', userId);
      return (response as List<dynamic>).map((c) {
        final cartJson = c as Map<String, dynamic>;
        cartJson['product'] = cartJson['products'];
        return custom.CartItem.fromJson(cartJson);
      }).toList();
    } catch (e) {
      print('Error fetching cart items for user $userId: $e');
      return [];
    }
  }

  Future<custom.CartItem?> addToCart(
    String userId,
    int productId,
    int productVariantId,
    int quantity,
    double? customPrice,
  ) async {
    try {
      final response =
          await _supabase
              .from('cart_items')
              .insert({
                'user_id': userId,
                'product_id': productId,
                'product_variant_id': productVariantId,
                'quantity': quantity,
                'custom_price': customPrice,
              })
              .select('''
        *,
        products!product_id(*),
        product_variants!product_variant_id(*)
      ''')
              .single();
      response['product'] = response['products'];
      return custom.CartItem.fromJson(response);
    } catch (e) {
      print('Error adding to cart: $e');
      return null;
    }
  }

  Future<void> updateCartItem(custom.CartItem cartItem) async {
    try {
      await _supabase
          .from('cart_items')
          .update({
            'quantity': cartItem.quantity,
            'custom_price': cartItem.customPrice,
          })
          .eq('id', cartItem.id);
    } catch (e) {
      print('Error updating cart item: $e');
      rethrow;
    }
  }

  Future<void> removeFromCart(int cartItemId) async {
    try {
      await _supabase.from('cart_items').delete().eq('id', cartItemId);
    } catch (e) {
      print('Error removing from cart: $e');
      rethrow;
    }
  }

  Future<void> clearCart(String userId) async {
    try {
      await _supabase.from('cart_items').delete().eq('user_id', userId);
    } catch (e) {
      print('Error clearing cart for user $userId: $e');
      rethrow;
    }
  }

  ///////////////////////////
  // Order Operations //
  ///////////////////////////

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

  Future<custom.Order?> getOrderById(int orderId) async {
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
      final itemsAsJson = order.items.map((item) => item.toJson()).toList();
      final response =
          await _supabase
              .from('orders')
              .insert({
                'user_id': order.userId,
                'email': order.email,
                'full_name': order.fullName,
                'items': itemsAsJson,
                'total_price': order.totalPrice,
                'status': order.status,
                'payment_status': order.paymentStatus,
                'chapa_tx_ref': order.chapaTxRef,
                'order_date': order.orderDate?.toIso8601String(),
                'shipping_address': order.shippingAddress,
              })
              .select('''
        *,
        order_items!order_id(*, product_variants!product_variant_id(*))
      ''')
              .single();
      return custom.Order.fromJson(response);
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

  Future<void> deleteOrder(int orderId) async {
    try {
      await _supabase.from('orders').delete().eq('id', orderId);
    } catch (e) {
      print('Error deleting order: $e');
      rethrow;
    }
  }

  ///////////////////////////
  // Payment Operations //
  ///////////////////////////

  Future<custom.Payment?> getPaymentByOrder(int orderId) async {
    try {
      final response =
          await _supabase
              .from('payments')
              .select()
              .eq('order_id', orderId)
              .maybeSingle();
      return response == null ? null : custom.Payment.fromJson(response);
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
                'payment_method': payment.paymentMethod,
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

  ///////////////////////////
  // Review Operations //
  ///////////////////////////

  Future<List<custom.Review>> getProductReviews(int productId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('product_id', productId);
      return (response as List<dynamic>)
          .map((r) => custom.Review.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching product reviews: $e');
      return [];
    }
  }

  Future<List<custom.Review>> getUserReviews(String userId) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('user_id', userId);
      return (response as List<dynamic>)
          .map((r) => custom.Review.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching reviews for user $userId: $e');
      return [];
    }
  }

  Future<custom.Review?> submitReview(custom.Review review) async {
    try {
      final response =
          await _supabase
              .from('reviews')
              .insert({
                'user_id': review.userId,
                'product_id': review.productId,
                'rating': review.rating,
                'review': review.review,
                'is_verified_purchase': review.isVerifiedPurchase,
                'helpful_votes': review.helpfulVotes,
              })
              .select()
              .single();
      return custom.Review.fromJson(response);
    } catch (e) {
      print('Error submitting review: $e');
      return null;
    }
  }

  Future<void> updateReview(custom.Review review) async {
    try {
      await _supabase
          .from('reviews')
          .update({
            'rating': review.rating,
            'review': review.review,
            'is_verified_purchase': review.isVerifiedPurchase,
            'helpful_votes': review.helpfulVotes,
          })
          .eq('id', review.id);
    } catch (e) {
      print('Error updating review: $e');
      rethrow;
    }
  }

  Future<void> deleteReview(int reviewId) async {
    try {
      await _supabase.from('reviews').delete().eq('id', reviewId);
    } catch (e) {
      print('Error deleting review: $e');
      rethrow;
    }
  }

  ///////////////////////////
  // Category Operations //
  ///////////////////////////

  Future<List<custom.Category>> getAllCategories() async {
    try {
      final response = await _supabase.from('categories').select();
      return (response as List<dynamic>)
          .map((c) => custom.Category.fromJson(c as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  Future<custom.Category?> createCategory(custom.Category category) async {
    try {
      final response =
          await _supabase
              .from('categories')
              .insert({'name': category.name})
              .select()
              .single();
      return custom.Category.fromJson(response);
    } catch (e) {
      print('Error creating category: $e');
      return null;
    }
  }

  Future<void> updateCategory(custom.Category category) async {
    try {
      await _supabase
          .from('categories')
          .update({'name': category.name})
          .eq('id', category.id);
    } catch (e) {
      print('Error updating category: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(int categoryId) async {
    try {
      await _supabase.from('categories').delete().eq('id', categoryId);
    } catch (e) {
      print('Error deleting category: $e');
      rethrow;
    }
  }

  Future<int?> _getCategoryIdByName(String categoryName) async {
    try {
      final response =
          await _supabase
              .from('categories')
              .select('id')
              .eq('name', categoryName)
              .maybeSingle();
      return response != null ? response['id'] as int : null;
    } catch (e) {
      print('Error fetching category ID for $categoryName: $e');
      return null;
    }
  }
}

///////////////////////////
// Utility Functions //
///////////////////////////

Color hexToColor(String hex) {
  final buffer = StringBuffer();
  if (hex.length == 6 || hex.length == 7) {
    buffer.write('ff');
  }
  buffer.write(hex.replaceFirst('#', ''));
  return Color(int.parse(buffer.toString(), radix: 16));
}

String colorToHex(Color color) {
  return '#${color.value.toRadixString(16).substring(2)}';
}



  // Future<void> uploadImage(String filePath) async {
  //   try {
  //     final file = File(filePath);
  //     final response = await _supabase.storage.from('images').upload(file.path, file.readAsBytesSync());
  //     print('Image uploaded: $response');
  //   } catch (e) {
  //     print('Error uploading image: $e');
  //   }
  // }