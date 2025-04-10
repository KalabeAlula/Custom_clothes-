import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/Provider/view_model_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/model/user.dart' as custom;

// Combined Auth Providers
class UserNotifier extends StateNotifier<custom.User?> {
  UserNotifier(this.ref) : super(null) {
    _init();
  }

  final Ref ref;

  Future<void> _init() async {
    final authUser = await ref.watch(authUserProvider.future);
    state = authUser;
  }

  void updateUser(custom.User? user) {
    state = user;
  }
}

final currentUserProvider = StateNotifierProvider<UserNotifier, custom.User?>((
  ref,
) {
  return UserNotifier(ref);
});

final authUserProvider = FutureProvider<custom.User?>((ref) async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;
  if (user == null) return null;
  final userViewModel = ref.read(userViewModelProvider);
  return await userViewModel.getUser(user.id);
});

// Add your LoginFormNotifier and RegistrationFormNotifier here...

final loginFormProvider =
    StateNotifierProvider<LoginFormNotifier, LoginFormState>(
      (ref) => LoginFormNotifier(ref),
    );

final registrationFormProvider =
    StateNotifierProvider<RegistrationFormNotifier, RegistrationFormState>(
      (ref) => RegistrationFormNotifier(ref),
    );

final emailVerificationHandlerProvider = Provider((ref) {
  return EmailVerificationHandler(ref);
});

final logoutProvider = Provider(
  (ref) => () async {
    await Supabase.instance.client.auth.signOut();
    ref.read(currentUserProvider.notifier).updateUser(null);
  },
);
