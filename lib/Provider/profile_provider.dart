import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      final currentUserAsync = ref.read(currentUserProvider);
      final currentUser = await currentUserAsync.when(
        data: (user) => user,
        loading: () => throw Exception('User data still loading'),
        error: (e, _) => throw Exception('Error loading user: $e'),
      );
      if (currentUser == null) throw Exception('User not authenticated');
      final userViewModel = ref.read(userViewModelProvider);
      final updatedUser = currentUser.copyWith(
        fullName: state.fullName,
        phone: state.phone,
        address: state.address,
      );
      await userViewModel.updateUser(updatedUser);
      // Remove: ref.read(currentUserProvider.notifier).state = updatedUser;
      // FutureProvider updates automatically via authStateProvider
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
