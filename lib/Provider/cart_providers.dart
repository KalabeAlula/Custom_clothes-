import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/cartItem.dart' as custom;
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
    final cartViewModel = ref.read(cartViewModelProvider);
    final cartItems = await cartViewModel.getUserCartItems(user.id);
    state = cartItems;
  }

  Future<void> addToCart(
    int productId,
    int variantId,
    int quantity,
    double? customPrice,
  ) async {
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
  }

  Future<void> removeFromCart(int cartItemId) async {
    final cartViewModel = ref.read(cartViewModelProvider);
    await cartViewModel.removeFromCart(cartItemId);
    state = state.where((item) => item.id != cartItemId).toList();
  }

  Future<void> updateQuantity(int cartItemId, int newQuantity) async {
    final itemIndex = state.indexWhere((item) => item.id == cartItemId);
    if (itemIndex == -1) return;
    final cartViewModel = ref.read(cartViewModelProvider);
    final updatedItem = state[itemIndex].copyWith(quantity: newQuantity);
    await cartViewModel.updateCartItem(updatedItem);
    state = [
      for (int i = 0; i < state.length; i++)
        i == itemIndex ? updatedItem : state[i],
    ];
  }

  Future<void> clearCart() async {
    final userAsync = ref.read(currentUserProvider);
    final user = userAsync.value;
    if (user == null) {
      state = [];
      return;
    }
    final cartViewModel = ref.read(cartViewModelProvider);
    await cartViewModel.clearCart(user.id);
    state = [];
  }

  double get totalPrice =>
      state.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  int get totalItemCount => state.fold(0, (sum, item) => sum + item.quantity);
}

final cartProvider = StateNotifierProvider<CartNotifier, List<custom.CartItem>>(
  (ref) => CartNotifier(ref),
);
