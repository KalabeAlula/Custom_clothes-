import 'dart:ui';
import 'package:custom_ware_clothes/model/supabase_tables.dart';
import 'package:custom_ware_clothes/model/supabase_tables.dart' as custom;
import 'package:custom_ware_clothes/model/view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// App ViewModel Provider
final appViewModelProvider = Provider<AppViewModel>((ref) => AppViewModel());

// Current User Provider
final currentUserProvider = StateProvider<custom.User?>((ref) => null);

// Auth User Provider
final authUserProvider = FutureProvider<custom.User?>((ref) async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;
  if (user == null) return null;
  final appViewModel = ref.read(appViewModelProvider);
  return await appViewModel.getUser(user.id);
});

// Product List Provider
final productListProvider = FutureProvider<List<custom.Product>>((ref) async {
  final appViewModel = ref.read(appViewModelProvider);
  final products = await appViewModel.getAllProducts();
  print('Fetched products: $products');
  return products;
});

// Selected Product Provider
final selectedProductProvider = StateProvider<custom.Product?>((ref) => null);

// Product Variants Provider
final productVariantsProvider =
    FutureProvider.family<List<custom.ProductVariant>, int>((
      ref,
      productId,
    ) async {
      final appViewModel = ref.read(appViewModelProvider);
      return await appViewModel.getProductVariants(productId);
    });

// Selected Variant Provider
final selectedVariantProvider = StateProvider<custom.ProductVariant?>(
  (ref) => null,
);

// Quantity Provider
final quantityProvider = StateProvider<int>((ref) => 1);

// Login Form State and Notifier
class LoginFormState {
  final String email;
  final String password;
  final bool isLoading;
  final String? error;

  LoginFormState({
    this.email = '',
    this.password = '',
    this.isLoading = false,
    this.error,
  });

  LoginFormState copyWith({
    String? email,
    String? password,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return LoginFormState(
      email: email ?? this.email,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class LoginFormNotifier extends StateNotifier<LoginFormState> {
  final Ref ref;

  LoginFormNotifier(this.ref) : super(LoginFormState());

  void setEmail(String email) {
    state = state.copyWith(email: email, clearError: true);
  }

  void setPassword(String password) {
    state = state.copyWith(password: password, clearError: true);
  }

  Future<bool> login() async {
    if (state.email.isEmpty || !state.email.contains('@')) {
      state = state.copyWith(error: 'Please enter a valid email address.');
      return false;
    }
    if (state.password.isEmpty) {
      state = state.copyWith(error: 'Please enter your password.');
      return false;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final supabase = Supabase.instance.client;
      final authResponse = await supabase.auth.signInWithPassword(
        email: state.email,
        password: state.password,
      );

      if (authResponse.user != null) {
        final userId = authResponse.user!.id;
        final appViewModel = ref.read(appViewModelProvider);
        final userProfile = await appViewModel.getUser(userId);

        ref.read(currentUserProvider.notifier).state = userProfile;

        if (userProfile != null) {
          final updatedUser = userProfile.copyWith(lastLogin: DateTime.now());
          await appViewModel.updateUser(updatedUser);
          ref.read(currentUserProvider.notifier).state = updatedUser;
        }

        state = state.copyWith(isLoading: false);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Login failed: Unknown error',
        );
        return false;
      }
    } on AuthException catch (e) {
      print('AuthException during login: ${e.message}');
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      print('Error during login: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred.',
      );
      return false;
    }
  }
}

final loginFormProvider =
    StateNotifierProvider<LoginFormNotifier, LoginFormState>(
      (ref) => LoginFormNotifier(ref),
    );

// Registration Form State and Notifier
class RegistrationFormState {
  final String email;
  final String password;
  final String fullName;
  final String phone;
  final String address;
  final String confirmPassword;
  final bool isLoading;
  final String? error;

  RegistrationFormState({
    this.email = '',
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.password = '',
    this.confirmPassword = '',
    this.isLoading = false,
    this.error,
  });

  RegistrationFormState copyWith({
    String? fullName,
    String? phone,
    String? address,
    String? email,
    String? password,
    String? confirmPassword,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return RegistrationFormState(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class RegistrationFormNotifier extends StateNotifier<RegistrationFormState> {
  final Ref ref;

  RegistrationFormNotifier(this.ref) : super(RegistrationFormState());

  void setEmail(String email) {
    state = state.copyWith(email: email, clearError: true);
  }

  void setPassword(String password) {
    state = state.copyWith(password: password, clearError: true);
  }

  void setConfirmPassword(String confirmPassword) {
    state = state.copyWith(confirmPassword: confirmPassword, clearError: true);
  }

  void setFullName(String fullName) {
    state = state.copyWith(fullName: fullName, clearError: true);
  }

  void setPhone(String phone) {
    state = state.copyWith(phone: phone, clearError: true);
  }

  void setAddress(String address) {
    state = state.copyWith(address: address, clearError: true);
  }

  Future<bool> register() async {
    if (state.password != state.confirmPassword) {
      state = state.copyWith(error: 'Passwords do not match');
      return false;
    }
    if (state.password.length < 6) {
      state = state.copyWith(error: 'Password must be at least 6 characters');
      return false;
    }
    if (state.fullName.isEmpty) {
      state = state.copyWith(error: 'Full name is required');
      return false;
    }
    if (state.phone.isEmpty) {
      state = state.copyWith(error: 'Phone number is required');
      return false;
    }
    if (state.address.isEmpty) {
      state = state.copyWith(error: 'Address is required');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final supabase = Supabase.instance.client;
      final authResponse = await supabase.auth.signUp(
        email: state.email,
        password: state.password,
      );

      if (authResponse.user == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Registration pending confirmation or failed.',
        );
        return false;
      }

      final userId = authResponse.user!.id;
      final appViewModel = ref.read(appViewModelProvider);
      final newUserProfile = custom.User(
        id: userId,
        email: state.email,
        fullName: state.fullName,
        phone: state.phone,
        address: state.address,
        createdAt: DateTime.now(),
        role: 'customer',
        lastLogin: null,
      );

      final createdUserProfile = await appViewModel.createUser(newUserProfile);
      if (createdUserProfile == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Registration failed: Could not create user profile.',
        );
        return false;
      }

      ref.read(currentUserProvider.notifier).state = createdUserProfile;
      state = state.copyWith(isLoading: false);
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred: $e',
      );
      return false;
    }
  }
}

final registrationFormProvider =
    StateNotifierProvider<RegistrationFormNotifier, RegistrationFormState>(
      (ref) => RegistrationFormNotifier(ref),
    );

// Cart Notifier
class CartNotifier extends StateNotifier<List<custom.CartItem>> {
  final Ref ref;

  CartNotifier(this.ref) : super([]);

  Future<void> fetchCart() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = [];
      return;
    }
    final appViewModel = ref.read(appViewModelProvider);
    final cartItems = await appViewModel.getUserCartItems(user.id);
    state = cartItems;
  }

  Future<void> addToCart(
    int productId,
    int variantId,
    int quantity,
    double? customPrice,
  ) async {
    final user = ref.read(currentUserProvider);
    if (user == null) throw Exception('User not authenticated');

    final appViewModel = ref.read(appViewModelProvider);
    final newItem = await appViewModel.addToCart(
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
    final appViewModel = ref.read(appViewModelProvider);
    await appViewModel.removeFromCart(cartItemId);
    state = state.where((item) => item.id != cartItemId).toList();
  }

  Future<void> updateQuantity(int cartItemId, int newQuantity) async {
    final itemIndex = state.indexWhere((item) => item.id == cartItemId);
    if (itemIndex == -1) return;

    final appViewModel = ref.read(appViewModelProvider);
    final updatedItem = state[itemIndex].copyWith(quantity: newQuantity);
    await appViewModel.updateCartItem(updatedItem);
    state = [
      for (int i = 0; i < state.length; i++)
        i == itemIndex ? updatedItem : state[i],
    ];
  }

  Future<void> clearCart() async {
    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = [];
      return;
    }
    final appViewModel = ref.read(appViewModelProvider);
    await appViewModel.clearCart(user.id);
    state = [];
  }

  double get totalPrice {
    return state.fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  int get totalItemCount {
    return state.fold(0, (sum, item) => sum + item.quantity);
  }
}

final cartProvider = StateNotifierProvider<CartNotifier, List<custom.CartItem>>(
  (ref) => CartNotifier(ref),
);

// Product Provider
final productProvider = FutureProvider.family<custom.Product?, int>((
  ref,
  productId,
) async {
  final appViewModel = ref.read(appViewModelProvider);
  return await appViewModel.getProductById(productId);
});

// Category List Provider
final categoryListProvider = FutureProvider<List<custom.Category>>((ref) async {
  final appViewModel = ref.read(appViewModelProvider);
  return await appViewModel.getAllCategories();
});

// Products by Category Provider
final productsByCategoryProvider =
    FutureProvider.family<List<custom.Product>, int>((ref, categoryId) async {
      final appViewModel = ref.read(appViewModelProvider);
      return await appViewModel.getProductsByCategory(categoryId);
    });

// User Orders Provider
final userOrdersProvider = FutureProvider<List<custom.Order>>((ref) async {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return [];
  final appViewModel = ref.read(appViewModelProvider);
  return await appViewModel.getUserOrders(currentUser.id);
});

// Order Creation Notifier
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
      final currentUser = ref.read(currentUserProvider);
      final cart = ref.read(cartProvider);

      if (currentUser == null) throw Exception('User not authenticated');
      if (cart.isEmpty) throw Exception('Cart is empty');

      final appViewModel = ref.read(appViewModelProvider);
      final orderItems =
          cart.map((item) {
            if (item.productVariantId == null) {
              throw Exception(
                'Product variant not specified for item: ${item.product.name}',
              );
            }
            return custom.OrderItem(
              productId: item.product.id,
              productVariantId: item.productVariantId,
              name: item.product.name,
              price: item.price,
              quantity: item.quantity,
            );
          }).toList();

      final totalPrice = cart.fold(
        0.0,
        (sum, item) => sum + (item.price * item.quantity),
      );

      final order = custom.Order(
        id: 0,
        chapaTxRef: '',
        userId: currentUser.id,
        email: currentUser.email,
        fullName: currentUser.fullName,
        items: orderItems,
        totalPrice: totalPrice,
        status: 'pending',
        paymentStatus: 'unpaid',
        shippingAddress: shippingAddress,
        orderDate: DateTime.now(),
      );

      final createdOrder = await appViewModel.createOrder(order);
      if (createdOrder == null) throw Exception('Failed to create order');

      await ref.read(cartProvider.notifier).clearCart();
      state = state.copyWith(isLoading: false, createdOrder: createdOrder);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final orderCreationProvider =
    StateNotifierProvider<OrderCreationNotifier, OrderCreationState>(
      (ref) => OrderCreationNotifier(ref),
    );

// Payment by Order ID Provider
final paymentByOrderIdProvider = FutureProvider.family<custom.Payment?, int>((
  ref,
  orderId,
) async {
  final appViewModel = ref.read(appViewModelProvider);
  return await appViewModel.getPaymentByOrder(orderId);
});

// Product Reviews Provider
final productReviewsProvider = FutureProvider.family<List<custom.Review>, int>((
  ref,
  productId,
) async {
  final appViewModel = ref.read(appViewModelProvider);
  return await appViewModel.getProductReviews(productId);
});

// Review Form Notifier
class ReviewFormState {
  final int rating;
  final String reviewText;
  final bool isLoading;
  final String? error;

  ReviewFormState({
    this.rating = 0,
    this.reviewText = '',
    this.isLoading = false,
    this.error,
  });

  ReviewFormState copyWith({
    int? rating,
    String? reviewText,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ReviewFormState(
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ReviewFormNotifier extends StateNotifier<ReviewFormState> {
  final Ref ref;

  ReviewFormNotifier(this.ref) : super(ReviewFormState());

  void setRating(int rating) => state = state.copyWith(rating: rating);
  void setReviewText(String text) => state = state.copyWith(reviewText: text);

  Future<bool> submitReview(int productId) async {
    if (state.rating == 0) {
      state = state.copyWith(error: 'Please select a rating');
      return false;
    }
    if (state.reviewText.isEmpty) {
      state = state.copyWith(error: 'Please write a review');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);
    try {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) throw Exception('User not authenticated');

      final appViewModel = ref.read(appViewModelProvider);
      final review = custom.Review(
        userId: currentUser.id,
        productId: productId,
        rating: state.rating,
        review: state.reviewText,
        isVerifiedPurchase: false,
        helpfulVotes: 0,
      );

      final success = await appViewModel.submitReview(review) != null;
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final reviewFormProvider =
    StateNotifierProvider<ReviewFormNotifier, ReviewFormState>(
      (ref) => ReviewFormNotifier(ref),
    );

// Profile Update Notifier
class ProfileUpdateState {
  final String fullName;
  final String phone;
  final String address;
  final bool isLoading;
  final String? error;

  ProfileUpdateState({
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.isLoading = false,
    this.error,
  });

  ProfileUpdateState copyWith({
    String? fullName,
    String? phone,
    String? address,
    bool? isLoading,
    String? error,
  }) {
    return ProfileUpdateState(
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class ProfileUpdateNotifier extends StateNotifier<ProfileUpdateState> {
  final Ref ref;

  ProfileUpdateNotifier(this.ref) : super(ProfileUpdateState());

  void setFullName(String value) => state = state.copyWith(fullName: value);
  void setPhone(String value) => state = state.copyWith(phone: value);
  void setAddress(String value) => state = state.copyWith(address: value);

  Future<bool> updateProfile() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final currentUser = ref.read(currentUserProvider);
      if (currentUser == null) throw Exception('User not authenticated');

      final updatedUser = currentUser.copyWith(
        fullName: state.fullName,
        phone: state.phone,
        address: state.address,
      );

      await ref.read(appViewModelProvider).updateUser(updatedUser);
      ref.read(currentUserProvider.notifier).state = updatedUser;
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

final profileUpdateProvider =
    StateNotifierProvider<ProfileUpdateNotifier, ProfileUpdateState>(
      (ref) => ProfileUpdateNotifier(ref),
    );
