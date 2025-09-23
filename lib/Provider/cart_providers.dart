import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/cartItem.dart' as custom;
import 'package:custom_ware_clothes/utils/logger.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final quantityProvider = StateProvider<int>((ref) => 1);

class CartNotifier extends StateNotifier<List<custom.CartItem>> {
  final Ref ref;

  CartNotifier(this.ref) : super([]);

  Future<void> fetchCart() async {
    final userAsync = ref.read(currentUserProvider);
    final user =
        userAsync.value; // Use .value for synchronous read, but handle null
    if (user == null) {
      state = [];
      return;
    }

    try {
      final cartViewModel = ref.read(cartViewModelProvider);
      final cartItems = await cartViewModel.getUserCartItems(user.id);

      // Print debug info
      AppLogger.d('Fetched ${cartItems.length} cart items for user ${user.id}');
      for (var item in cartItems) {
        AppLogger.d(
          'Cart item: ${item.id} - ${item.product.name} - ${item.quantity}',
        );
      }

      // Update the state with the fetched items
      state = List.from(cartItems);
    } catch (e) {
      AppLogger.e('Error fetching cart: $e', criticalError: true);
      // Don't modify state on error to prevent clearing existing items
    }
  }

  Future<String?> addToCart(
    int productId,
    int variantId,
    int quantity,
    double? customPrice,
  ) async {
    try {
      final userAsync = ref.read(currentUserProvider);
      final user = userAsync.value;
      if (user == null) throw Exception('User not authenticated');

      final cartViewModel = ref.read(cartViewModelProvider);
      final newItem = await cartViewModel.addToCart(
        user.id,
        productId,
        variantId,
        quantity,
        customPrice,
      );

      if (newItem != null) {
        state = [...state, newItem];
      }

      return null; // Success - no error
    } catch (e) {
      AppLogger.e('Error in CartNotifier.addToCart: $e', criticalError: true);

      // Check if this is an insufficient stock error
      if (e.toString().contains('insufficient stock')) {
        return 'Insufficient stock available for this product.';
      }
      return 'Could not add item to cart. Please try again.';
    }
  }

  Future<void> removeFromCart(int cartItemId) async {
    final userAsync = ref.read(currentUserProvider);
    final user = userAsync.value;
    if (user == null) return;

    final cartViewModel = ref.read(cartViewModelProvider);
    final cartItems = await cartViewModel.getUserCartItems(user.id);
    await cartViewModel.removeFromCart(cartItemId);
    state = cartItems.where((item) => item.id != cartItemId).toList();
  }

  Future<void> updateQuantity(int cartItemId, int newQuantity) async {
    final userAsync = ref.read(currentUserProvider);
    final user = userAsync.value;
    if (user == null) return;

    final cartViewModel = ref.read(cartViewModelProvider);
    final cartItems = await cartViewModel.getUserCartItems(user.id);
    final itemIndex = cartItems.indexWhere((item) => item.id == cartItemId);
    if (itemIndex == -1) return;
    final updatedItem = cartItems[itemIndex].copyWith(quantity: newQuantity);
    await cartViewModel.updateCartItem(updatedItem);
    state = [
      ...cartItems.sublist(0, itemIndex),
      updatedItem,
      ...cartItems.sublist(itemIndex + 1),
    ];
  }

  Future<void> clearCart() async {
    final userAsync = ref.read(currentUserProvider);
    final user = userAsync.value;
    if (user != null) {
      final cartViewModel = ref.read(cartViewModelProvider);
      await cartViewModel.clearCart(user.id);
    }
    state = [];
  }

  double get totalPrice =>
      state.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  int get totalItemCount => state.fold(0, (sum, item) => sum + item.quantity);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<custom.CartItem>>(
  (ref) {
    final cartNotifier = CartNotifier(ref);

    // Fix the listener implementation to properly handle the StreamProvider
    ref.listen(authStateProvider, (previous, next) {
      // Handle all AsyncValue states properly
      if (next.hasError) {
        // Log the error but don't crash
        AppLogger.e(
          'Error in authStateProvider: ${next.error}',
          criticalError: false,
        );
        return;
      }

      // Use when instead of whenData to handle all states
      next.when(
        data: (user) {
          if (user != null) {
            cartNotifier.fetchCart();
          } else {
            try {
              cartNotifier.clearCart();
            } catch (e) {
              if (e is! StateError) {
                rethrow;
              }
            }
          }
        },
        error: (error, stackTrace) {
          // Log the error but don't crash
          AppLogger.e(
            'Error in authStateProvider: $error',
            criticalError: false,
          );
        },
        loading: () {
          // Do nothing while loading
        },
      );
    });

    return cartNotifier;
  },
);
