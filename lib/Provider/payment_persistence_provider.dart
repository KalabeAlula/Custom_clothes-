import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/model/payment.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:custom_ware_clothes/utils/logger.dart';

/// State class for payment persistence management
class PaymentPersistenceState {
  final List<Payment> payments;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;
  final String? searchQuery;
  final String? statusFilter;

  const PaymentPersistenceState({
    this.payments = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 0,
    this.searchQuery,
    this.statusFilter,
  });

  PaymentPersistenceState copyWith({
    List<Payment>? payments,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
    String? searchQuery,
    String? statusFilter,
    bool clearError = false,
  }) {
    return PaymentPersistenceState(
      payments: payments ?? this.payments,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
    );
  }
}

/// Notifier for managing payment persistence state
class PaymentPersistenceNotifier
    extends StateNotifier<PaymentPersistenceState> {
  final Ref ref;
  final SupabaseClient? _supabase;
  static const int _pageSize = 20;

  PaymentPersistenceNotifier(this.ref, {SupabaseClient? supabaseClient})
    : _supabase = supabaseClient,
      super(const PaymentPersistenceState());

  /// Get the Supabase client, initializing if needed
  SupabaseClient get supabaseClient {
    if (_supabase != null) return _supabase;
    return Supabase.instance.client;
  }

  /// Fetch user payment history with pagination
  Future<void> fetchUserPayments(String userId, {bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(
        payments: [],
        currentPage: 0,
        hasMore: true,
        clearError: true,
      );
    }

    if (state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      var query = supabaseClient
          .from('payments')
          .select()
          .eq('user_id', userId);

      // Apply status filter if set
      if (state.statusFilter != null && state.statusFilter!.isNotEmpty) {
        query = query.eq('status', state.statusFilter!);
      }

      // Apply search filter if set
      if (state.searchQuery != null && state.searchQuery!.isNotEmpty) {
        query = query.or(
          'order_number.ilike.%${state.searchQuery}%,'
          'chapa_tx_ref.ilike.%${state.searchQuery}%,'
          'tele_birr_tx_ref.ilike.%${state.searchQuery}%',
        );
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(
            state.currentPage * _pageSize,
            (state.currentPage + 1) * _pageSize - 1,
          );
      final newPayments =
          response.map((json) => Payment.fromJson(json)).toList();

      final updatedPayments =
          refresh ? newPayments : [...state.payments, ...newPayments];

      state = state.copyWith(
        payments: updatedPayments,
        isLoading: false,
        hasMore: newPayments.length == _pageSize,
        currentPage: state.currentPage + 1,
      );

      AppLogger.d('Fetched ${newPayments.length} payments for user $userId');
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to fetch payment history: ${e.toString()}',
      );
      AppLogger.e('Error fetching user payments: $e');
    }
  }

  /// Search payments by query
  Future<void> searchPayments(String userId, String query) async {
    state = state.copyWith(
      searchQuery: query,
      payments: [],
      currentPage: 0,
      hasMore: true,
    );
    await fetchUserPayments(userId, refresh: true);
  }

  /// Filter payments by status
  Future<void> filterByStatus(String userId, String? status) async {
    state = state.copyWith(
      statusFilter: status,
      payments: [],
      currentPage: 0,
      hasMore: true,
    );
    await fetchUserPayments(userId, refresh: true);
  }

  /// Clear search and filters
  Future<void> clearFilters(String userId) async {
    state = state.copyWith(
      searchQuery: null,
      statusFilter: null,
      payments: [],
      currentPage: 0,
      hasMore: true,
    );
    await fetchUserPayments(userId, refresh: true);
  }

  /// Refresh payment status for a specific payment
  Future<void> refreshPaymentStatus(int paymentId) async {
    try {
      final response =
          await supabaseClient
              .from('payments')
              .select()
              .eq('id', paymentId)
              .single();

      final updatedPayment = Payment.fromJson(response);
      final updatedPayments =
          state.payments.map((payment) {
            return payment.id == paymentId ? updatedPayment : payment;
          }).toList();

      state = state.copyWith(payments: updatedPayments);
      AppLogger.d('Refreshed payment status for payment $paymentId');
    } catch (e) {
      AppLogger.e('Error refreshing payment status for payment $paymentId: $e');
    }
  }

  /// Get payment by ID from current state or fetch from database
  Future<Payment?> getPaymentById(int paymentId) async {
    // First check if payment is in current state
    final existingPayment =
        state.payments.where((payment) => payment.id == paymentId).firstOrNull;

    if (existingPayment != null) {
      return existingPayment;
    }

    // If not in state, fetch from database
    try {
      final paymentViewModel = ref.read(paymentViewModelProvider);
      return await paymentViewModel.getPaymentById(paymentId);
    } catch (e) {
      AppLogger.e('Error fetching payment by ID $paymentId: $e');
      return null;
    }
  }

  /// Update payment in state after external modification
  void updatePaymentInState(Payment updatedPayment) {
    final updatedPayments =
        state.payments.map((payment) {
          return payment.id == updatedPayment.id ? updatedPayment : payment;
        }).toList();

    state = state.copyWith(payments: updatedPayments);
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Load more payments (pagination)
  Future<void> loadMore(String userId) async {
    if (!state.hasMore || state.isLoading) return;
    await fetchUserPayments(userId);
  }
}

/// Provider for payment persistence state management
final paymentPersistenceProvider =
    StateNotifierProvider<PaymentPersistenceNotifier, PaymentPersistenceState>(
      (ref) => PaymentPersistenceNotifier(ref),
    );

/// Provider for fetching user payments by user ID
final userPaymentsProvider = FutureProvider.family<List<Payment>, String>((
  ref,
  userId,
) async {
  final notifier = ref.read(paymentPersistenceProvider.notifier);
  await notifier.fetchUserPayments(userId, refresh: true);
  return ref.watch(paymentPersistenceProvider).payments;
});

/// Provider for real-time payment status updates
final paymentStatusStreamProvider = StreamProvider.family<Payment?, int>((
  ref,
  paymentId,
) {
  final supabase = Supabase.instance.client;

  return supabase
      .from('payments')
      .stream(primaryKey: ['id'])
      .eq('id', paymentId)
      .map((data) {
        if (data.isNotEmpty) {
          final payment = Payment.fromJson(data.first);
          // Update the payment in the persistence state
          ref
              .read(paymentPersistenceProvider.notifier)
              .updatePaymentInState(payment);
          return payment;
        }
        return null;
      });
});

/// Provider for payment search functionality
final paymentSearchProvider =
    Provider.family<Future<void>, ({String userId, String query})>((
      ref,
      params,
    ) async {
      final notifier = ref.read(paymentPersistenceProvider.notifier);
      await notifier.searchPayments(params.userId, params.query);
    });

/// Provider for payment status filtering
final paymentStatusFilterProvider =
    Provider.family<Future<void>, ({String userId, String? status})>((
      ref,
      params,
    ) async {
      final notifier = ref.read(paymentPersistenceProvider.notifier);
      await notifier.filterByStatus(params.userId, params.status);
    });
