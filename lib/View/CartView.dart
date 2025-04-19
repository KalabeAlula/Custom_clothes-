import 'dart:ui';
import 'package:custom_ware_clothes/View/ProductVarinatView.dart';
import 'package:custom_ware_clothes/model/cartItem.dart' as custom;
import 'package:custom_ware_clothes/model/product.dart';
import 'package:custom_ware_clothes/model/productVarinat.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/View/ProductView.dart';

class CartView {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ProductViewModel _productService = ProductViewModel();
  final Productvarinat _productVariantService = Productvarinat();

  // Helper method to get product price when customPrice is null
  Future<double> _getProductPrice(int productId) async {
    try {
      final product = await _productService.getProductById(productId);
      return product?.price ?? 0.0;
    } catch (e) {
      print('Error getting product price: $e');
      return 0.0;
    }
  }

  Future<List<custom.CartItem>> getUserCartItems(String userId) async {
    try {
      print('Fetching cart items for user $userId');
      final response = await _supabase
          .from('cart_items')
          .select('''
          *,
          products!product_id(*),
          product_variants!product_variant_id(*)
        ''')
          .eq('user_id', userId);

      print('Raw response from cart_items query: $response');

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
      print(
        'Adding to cart - User: $userId, Product: $productId, Variant: $productVariantId, Quantity: $quantity',
      );

      // Check for existing item
      final existingItem =
          await _supabase
              .from('cart_items')
              .select('''
          *,
          products!product_id(*),
          product_variants!product_variant_id(*)
        ''')
              .eq('user_id', userId)
              .eq('product_variant_id', productVariantId)
              .maybeSingle();

      print(
        'Existing item check result: ${existingItem != null ? 'Found' : 'Not found'}',
      );

      if (existingItem != null) {
        final updatedQuantity = (existingItem['quantity'] as int) + quantity;

        // Check if we have enough stock for the updated quantity
        final variant = await _productVariantService.getProductVariantById(
          productVariantId,
        );

        if (variant == null || variant.stockQuantity < updatedQuantity) {
          // Return a specific error response instead of throwing
          return Future.error({
            'error': 'insufficient_stock',
            'availableStock': variant?.stockQuantity ?? 0,
            'requestedQuantity': updatedQuantity,
            'productId': productId,
            'variantId': productVariantId,
            'variantSize': variant?.size ?? '',
            'variantColor': variant?.color ?? '',
          });
        }

        final cartItem = custom.CartItem(
          id: existingItem['id'] as int,
          product:
              await _productService.getProductById(productId) ??
              (throw Exception('Product not found')),
          productVariantId: productVariantId,
          quantity: updatedQuantity,
          customPrice: customPrice ?? (existingItem['price'] as double?),
          userId: userId,
          color: Color(
            int.parse(
              (existingItem['product_variants']['color'] as String)
                  .replaceFirst('#', '0xFF'),
            ),
          ),
          size: existingItem['product_variants']['size'] as String,
        );
        await updateCartItem(cartItem);
        return cartItem;
      }

      // Check stock availability
      final variant = await _productVariantService.getProductVariantById(
        productVariantId,
      );

      print('Variant check result: ${variant != null ? 'Found' : 'Not found'}');

      if (variant == null || variant.stockQuantity < quantity) {
        // Return a specific error response instead of throwing
        return Future.error({
          'error': 'insufficient_stock',
          'availableStock': variant?.stockQuantity ?? 0,
          'requestedQuantity': quantity,
          'productId': productId,
          'variantId': productVariantId,
          'variantSize': variant?.size ?? '',
          'variantColor': variant?.color ?? '',
        });
      }

      print('Inserting new cart item into Supabase...');
      try {
        // Get product price if customPrice is null
        final price = customPrice ?? await _getProductPrice(productId);

        // Create insert data that matches the actual schema
        final insertData = {
          'user_id': userId,
          'product_id': productId,
          'product_variant_id': productVariantId,
          'quantity': quantity,
          'price': price,
        };

        print('Insert data: $insertData');

        final response =
            await _supabase.from('cart_items').insert(insertData).select('''
            *,
            products!product_id(*),
            product_variants!product_variant_id(*)
          ''').single();

        print('Insert successful, response: $response');

        response['product'] = response['products'];
        return custom.CartItem.fromJson(response);
      } catch (insertError) {
        print('Database insert error: $insertError');
        // Check if this is a permissions issue
        print(
          'Current user auth status: ${_supabase.auth.currentUser != null ? 'Logged in' : 'Not logged in'}',
        );
        rethrow;
      }
    } catch (e) {
      print('Error adding to cart: $e');
      rethrow; // Rethrow so we can handle the error in the UI
    }
  }

  Future<List<custom.CartItem>> addMultipleToCart(
    String userId,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      // Validate stock for all items first
      for (final item in items) {
        final variant = await _productVariantService.getProductVariantById(
          item['productVariantId'] as int,
        );
        if (variant == null ||
            variant.stockQuantity < (item['quantity'] as int)) {
          throw Exception(
            'Insufficient stock for variant ${item['productVariantId']}',
          );
        }
      }

      final response = await _supabase
          .from('cart_items')
          .insert(
            items
                .map(
                  (item) => {
                    'user_id': userId,
                    'product_id': item['productId'],
                    'product_variant_id': item['productVariantId'],
                    'quantity': item['quantity'],
                    'price': item['customPrice'],
                  },
                )
                .toList(),
          )
          .select('''
          *,
          products!product_id(*),
          product_variants!product_variant_id(*)
        ''');
      return (response as List<dynamic>).map((item) {
        item['product'] = item['products'];
        return custom.CartItem.fromJson(item);
      }).toList();
    } catch (e) {
      print('Error adding multiple items to cart: $e');
      return [];
    }
  }

  Future<void> updateCartItem(custom.CartItem cartItem) async {
    try {
      // Validate stock
      final variant = await _productVariantService.getProductVariantById(
        cartItem.productVariantId,
      );
      if (variant == null || variant.stockQuantity < cartItem.quantity) {
        throw Exception(
          'Insufficient stock for variant ${cartItem.productVariantId}',
        );
      }

      await _supabase
          .from('cart_items')
          .update({
            'quantity': cartItem.quantity,
            'price': cartItem.customPrice,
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

  Future<double> getCartTotal(String userId) async {
    try {
      final cartItems = await getUserCartItems(userId);
      return cartItems.fold<double>(
        0.0,
        (double sum, custom.CartItem item) => sum + item.totalPrice,
      );
    } catch (e) {
      print('Error calculating cart total: $e');
      return 0.0;
    }
  }

  Stream<List<custom.CartItem>> subscribeToCartChanges(String userId) {
    return _supabase
        .from('cart_items')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .asyncMap((items) async {
          if (items.isEmpty) return <custom.CartItem>[];

          // Batch fetch products and variants
          final productIds =
              items.map((item) => item['product_id'] as int).toSet().toList();
          final variantIds =
              items
                  .map((item) => item['product_variant_id'] as int)
                  .toSet()
                  .toList();

          final productsResponse = await _supabase
              .from('products')
              .select()
              .inFilter('id', productIds);
          final variantsResponse = await _supabase
              .from('product_variants')
              .select()
              .inFilter('id', variantIds);

          final productsMap = {
            for (var p in productsResponse) p['id'] as int: Product.fromJson(p),
          };
          final variantsMap = {
            for (var v in variantsResponse)
              v['id'] as int: ProductVariant.fromJson(v),
          };

          final cartItems = <custom.CartItem>[];
          for (final item in items) {
            final product = productsMap[item['product_id']];
            final variant = variantsMap[item['product_variant_id']];
            if (product == null || variant == null) continue;

            final cartJson = item;
            cartJson['product'] = product.toJson();
            cartJson['product_variants'] = variant.toJson();
            cartItems.add(custom.CartItem.fromJson(cartJson));
          }
          return cartItems;
        });
  }
}
