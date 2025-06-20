import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// State providers for the change password functionality
final currentPasswordProvider = StateProvider<String>((ref) => '');
final newProfilePasswordProvider = StateProvider<String>((ref) => '');
final confirmProfilePasswordProvider = StateProvider<String>((ref) => '');
final changePasswordLoadingProvider = StateProvider<bool>((ref) => false);
final changePasswordErrorProvider = StateProvider<String?>((ref) => null);
final changePasswordSuccessProvider = StateProvider<bool>((ref) => false);

class ChangePasswordWidget extends ConsumerWidget {
  const ChangePasswordWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPassword = ref.watch(currentPasswordProvider);
    final newPassword = ref.watch(newProfilePasswordProvider);
    final confirmPassword = ref.watch(confirmProfilePasswordProvider);
    final isLoading = ref.watch(changePasswordLoadingProvider);
    final error = ref.watch(changePasswordErrorProvider);
    final success = ref.watch(changePasswordSuccessProvider);

    return Card(
      color: Colors.grey[200],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Change Password',
              style: GoogleFonts.oswald(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 24),

            // Current Password Field
            TextFormField(
              obscureText: true,
              onChanged: (value) {
                ref.read(currentPasswordProvider.notifier).state = value;
                // Clear messages on typing
                if (error != null || success) {
                  ref.read(changePasswordErrorProvider.notifier).state = null;
                  ref.read(changePasswordSuccessProvider.notifier).state =
                      false;
                }
              },
              decoration: _buildInputDecoration(
                labelText: 'Current Password',
                hintText: 'Enter your current password',
              ),
              enabled: !isLoading && !success,
            ),
            const SizedBox(height: 16),

            // New Password Field
            TextFormField(
              obscureText: true,
              onChanged: (value) {
                ref.read(newProfilePasswordProvider.notifier).state = value;
                if (error != null || success) {
                  ref.read(changePasswordErrorProvider.notifier).state = null;
                  ref.read(changePasswordSuccessProvider.notifier).state =
                      false;
                }
              },
              decoration: _buildInputDecoration(
                labelText: 'New Password',
                hintText: 'Enter your new password',
              ),
              enabled: !isLoading && !success,
            ),
            const SizedBox(height: 16),

            // Confirm Password Field
            TextFormField(
              obscureText: true,
              onChanged: (value) {
                ref.read(confirmProfilePasswordProvider.notifier).state = value;
                if (error != null || success) {
                  ref.read(changePasswordErrorProvider.notifier).state = null;
                  ref.read(changePasswordSuccessProvider.notifier).state =
                      false;
                }
              },
              decoration: _buildInputDecoration(
                labelText: 'Confirm New Password',
                hintText: 'Confirm your new password',
              ),
              enabled: !isLoading && !success,
            ),
            const SizedBox(height: 24),

            // Error and Success Messages
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(error, style: TextStyle(color: Colors.red[300])),
              ),
            if (success)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'Password changed successfully!',
                  style: TextStyle(color: Colors.green[400]),
                ),
              ),

            // Change Password Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[200],
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: isLoading ? null : () => _changePassword(context, ref),
              child:
                  isLoading
                      ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : Text(
                        'Update Password',
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changePassword(BuildContext context, WidgetRef ref) async {
    final currentPassword = ref.read(currentPasswordProvider);
    final newPassword = ref.read(newProfilePasswordProvider);
    final confirmPassword = ref.read(confirmProfilePasswordProvider);

    // Validate inputs
    if (currentPassword.isEmpty) {
      ref.read(changePasswordErrorProvider.notifier).state =
          'Current password is required';
      return;
    }

    if (newPassword.isEmpty || newPassword.length < 6) {
      ref.read(changePasswordErrorProvider.notifier).state =
          'New password must be at least 6 characters';
      return;
    }

    if (newPassword != confirmPassword) {
      ref.read(changePasswordErrorProvider.notifier).state =
          'New passwords do not match';
      return;
    }

    // Set loading state
    ref.read(changePasswordLoadingProvider.notifier).state = true;
    ref.read(changePasswordErrorProvider.notifier).state = null;

    try {
      // First verify the current password
      final supabase = Supabase.instance.client;
      final email = supabase.auth.currentUser?.email;

      if (email == null) {
        throw Exception('User not logged in or email not available');
      }

      // Try to sign in with current password to verify it
      try {
        await supabase.auth.signInWithPassword(
          email: email,
          password: currentPassword,
        );
      } catch (e) {
        ref.read(changePasswordErrorProvider.notifier).state =
            'Current password is incorrect';
        ref.read(changePasswordLoadingProvider.notifier).state = false;
        return;
      }

      // If verification succeeded, update to the new password
      await supabase.auth.updateUser(UserAttributes(password: newPassword));

      // Set success state
      ref.read(changePasswordSuccessProvider.notifier).state = true;

      // Clear form fields
      ref.read(currentPasswordProvider.notifier).state = '';
      ref.read(newProfilePasswordProvider.notifier).state = '';
      ref.read(confirmProfilePasswordProvider.notifier).state = '';
    } catch (error) {
      // Set error state
      ref.read(changePasswordErrorProvider.notifier).state =
          'An error occurred: ${error.toString()}';
      print('Error changing password: $error');
    } finally {
      // Clear loading state
      ref.read(changePasswordLoadingProvider.notifier).state = false;
    }
  }

  InputDecoration _buildInputDecoration({
    required String labelText,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      fillColor: Colors.white,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.red[200]!, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.red[300]!, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.red[300]!, width: 1.5),
      ),
      contentPadding: const EdgeInsets.all(16),
    );
  }
}
