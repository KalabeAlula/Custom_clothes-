import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/cart_providers.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/model/order.dart' as custom;
import 'package:custom_ware_clothes/model/orderItem.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userOrdersProvider = FutureProvider<List<custom.Order>>((ref) async {
  final currentUserAsync = ref.watch(currentUserProvider);
  return currentUserAsync.when(
    data: (currentUser) async {
      if (currentUser == null) return [];
      final orderViewModel = ref.read(orderViewModelProvider);
      return await orderViewModel.getUserOrders(currentUser.id);
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

class OrderCreationState {
  final bool isLoading;
  final String? error;
  final custom.Order? createdOrder;

  OrderCreationState({this.isLoading = false, this.error, this.createdOrder});

  OrderCreationState copyWith({
    bool? isLoading,
    String? error,
    custom.Order? createdOrder,
  }) {
    return OrderCreationState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      createdOrder: createdOrder ?? this.createdOrder,
    );
  }
}

class OrderCreationNotifier extends StateNotifier<OrderCreationState> {
  final Ref ref;

  OrderCreationNotifier(this.ref) : super(OrderCreationState());

  Future<void> createOrder({required String shippingAddress}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final currentUserAsync = ref.read(currentUserProvider);
      await currentUserAsync.when(
        data: (currentUser) async {
          final cart = ref.read(cartProvider);
          if (currentUser == null) throw Exception('User not authenticated');
          if (cart.isEmpty) throw Exception('Cart is empty');
          final orderViewModel = ref.read(orderViewModelProvider);
          final orderItems =
              cart.map((item) {
                if (item.productVariantId == null) {
                  throw Exception(
                    'Product variant not specified for item: ${item.product.name}',
                  );
                }
                return OrderItem(
                  productId: item.product.id,
                  productVariantId: item.productVariantId,
                  name: item.product.name,
                  price: item.price,
                  quantity: item.quantity,
                  color: item.color,
                  size: item.size,
                );
              }).toList();

          final totalPrice = cart.fold(
            0.0,
            (sum, item) => sum + (item.price * item.quantity),
          );

          final order = custom.Order(
            id: '0',
            chapaTxRef: '',
            teleBirrTxRef: null,
            paymentMethod: 'Chapa', // Default to Chapa for this provider
            userId: currentUser.id,
            email: currentUser.email ?? '',
            fullName: currentUser.fullName ?? '',
            items: orderItems,
            totalPrice: totalPrice,
            status: 'pending',
            paymentStatus: 'unpaid',
            shippingAddress: shippingAddress,
            orderDate: DateTime.now(),
          );

          final createdOrder = await orderViewModel.createOrder(order);
          if (createdOrder == null) throw Exception('Failed to create order');
          await ref.read(cartProvider.notifier).clearCart();
          state = state.copyWith(isLoading: false, createdOrder: createdOrder);
        },
        loading: () => throw Exception('User data still loading'),
        error: (e, _) => throw Exception('Error loading user: $e'),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

final orderCreationProvider =
    StateNotifierProvider<OrderCreationNotifier, OrderCreationState>(
      (ref) => OrderCreationNotifier(ref),
    );
