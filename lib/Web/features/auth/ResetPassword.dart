import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// State provider for the reset password form
final newPasswordProvider = StateProvider<String>((ref) => '');
final confirmPasswordProvider = StateProvider<String>((ref) => '');
final resetPasswordLoadingProvider = StateProvider<bool>((ref) => false);
final resetPasswordErrorProvider = StateProvider<String?>((ref) => null);
final resetPasswordSuccessProvider = StateProvider<bool>((ref) => false);
final resetPasswordTokenValidProvider = StateProvider<bool>((ref) => true);

// A provider to store the reset token
final resetTokenProvider = StateProvider<String?>((ref) => null);

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  @override
  void initState() {
    super.initState();
    // Verify if we have a valid session for password reset
    _checkResetSession();
  }

  Future<void> _checkResetSession() async {
    final uri = Uri.base;
    print('Reset password URL: ${uri.toString()}');

    // Check for error parameters first
    bool hasError =
        uri.toString().contains('error=access_denied') ||
        uri.fragment.contains('error=access_denied') ||
        uri.toString().contains('error_code=otp_expired') ||
        uri.fragment.contains('error_code=otp_expired');

    if (hasError) {
      // Set detailed error message for expired link
      ref.read(resetPasswordTokenValidProvider.notifier).state = false;
      ref.read(resetPasswordErrorProvider.notifier).state =
          'Your password reset link has expired. Please request a new one.';
      return;
    }

    // Store the reset token if available
    if (uri.queryParameters.containsKey('code')) {
      final code = uri.queryParameters['code']!;
      ref.read(resetTokenProvider.notifier).state = code;
      print('Found reset token in URL: $code');
    }

    // Check if there's any sign of the auth parameters in the URL
    bool hasAuthParams =
        uri.toString().contains('access_token=') ||
        uri.fragment.contains('access_token=') ||
        uri.toString().contains('type=recovery') ||
        uri.fragment.contains('type=recovery') ||
        uri.queryParameters.containsKey(
          'code',
        ); // Also check for code parameter

    if (!hasAuthParams) {
      // If no auth parameters, mark token as invalid
      ref.read(resetPasswordTokenValidProvider.notifier).state = false;
      ref.read(resetPasswordErrorProvider.notifier).state =
          'Invalid or expired reset link. Please request a new password reset.';
      return;
    }

    // If we have a code parameter, try to verify it immediately
    if (uri.queryParameters.containsKey('code')) {
      try {
        final code = uri.queryParameters['code']!;
        print('Attempting to verify reset code: $code');

        // Try verifying the OTP code
        final response = await Supabase.instance.client.auth.verifyOTP(
          token: code,
          type: OtpType.recovery,
        );

        print('OTP verification successful: ${response.session != null}');
        // Session should now be authenticated if code was valid
      } catch (e) {
        print('Error pre-verifying reset code: $e');
        // Don't set error yet, let the user try to reset password anyway
        // since some errors might be resolvable during the actual password reset
      }
    }
  }

  // Direct link handler for simple verification
  Future<void> _handleDirectResetWithToken() async {
    final token = ref.read(resetTokenProvider);
    if (token == null) {
      print('No token available for direct reset');
      return;
    }

    ref.read(resetPasswordLoadingProvider.notifier).state = true;

    try {
      print('Attempting direct reset with token: $token');
      final response = await Supabase.instance.client.auth.verifyOTP(
        token: token,
        type: OtpType.recovery,
      );

      if (response.session != null) {
        print('Direct verification successful');
      } else {
        print('Direct verification returned null session');
      }
    } catch (e) {
      print('Error in direct reset: $e');
    } finally {
      ref.read(resetPasswordLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final newPassword = ref.watch(newPasswordProvider);
    final confirmPassword = ref.watch(confirmPasswordProvider);
    final isLoading = ref.watch(resetPasswordLoadingProvider);
    final error = ref.watch(resetPasswordErrorProvider);
    final success = ref.watch(resetPasswordSuccessProvider);
    final isTokenValid = ref.watch(resetPasswordTokenValidProvider);
    final hasToken = ref.watch(resetTokenProvider) != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Create New Password',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.oswald(
                    fontSize: 36,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Enter a new password for your account',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 40),
                if (!isTokenValid)
                  Column(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: Colors.red[300],
                        size: 48,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        error ?? 'Invalid or expired reset link.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red[300]),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent[100],
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).pushReplacementNamed('/forgot-password');
                        },
                        child: Text(
                          'Request New Reset Link',
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  )
                else ...[
                  if (hasToken && !success)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[100],
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        onPressed:
                            isLoading ? null : _handleDirectResetWithToken,
                        child: Text(
                          'Verify Reset Link',
                          style: GoogleFonts.roboto(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  TextFormField(
                    obscureText: true,
                    initialValue: newPassword,
                    onChanged: (value) {
                      ref.read(newPasswordProvider.notifier).state = value;
                      if (error != null) {
                        ref.read(resetPasswordErrorProvider.notifier).state =
                            null;
                      }
                    },
                    decoration: _buildInputDecoration(
                      labelText: 'New Password',
                    ),
                    style: const TextStyle(color: Colors.black),
                    enabled: !isLoading && !success,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    obscureText: true,
                    initialValue: confirmPassword,
                    onChanged: (value) {
                      ref.read(confirmPasswordProvider.notifier).state = value;
                      if (error != null) {
                        ref.read(resetPasswordErrorProvider.notifier).state =
                            null;
                      }
                    },
                    decoration: _buildInputDecoration(
                      labelText: 'Confirm Password',
                    ),
                    style: const TextStyle(color: Colors.black),
                    enabled: !isLoading && !success,
                  ),
                  const SizedBox(height: 24),
                  if (error != null && isTokenValid)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        error,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.red[300]),
                      ),
                    ),
                  if (success)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        'Password updated successfully!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.green[400]),
                      ),
                    ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent[100],
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed:
                        isLoading || success
                            ? null
                            : () => _resetPassword(context),
                    child:
                        isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                            : Text(
                              success ? 'Password Updated' : 'Update Password',
                              style: GoogleFonts.roboto(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ],
                const SizedBox(height: 16),
                if (success)
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/login');
                    },
                    child: Text(
                      'Return to Login',
                      style: GoogleFonts.roboto(
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _resetPassword(BuildContext context) async {
    final newPassword = ref.read(newPasswordProvider);
    final confirmPassword = ref.read(confirmPasswordProvider);
    final token = ref.read(resetTokenProvider);

    // Validation
    if (newPassword.isEmpty || newPassword.length < 6) {
      ref.read(resetPasswordErrorProvider.notifier).state =
          'Password must be at least 6 characters';
      return;
    }

    if (newPassword != confirmPassword) {
      ref.read(resetPasswordErrorProvider.notifier).state =
          'Passwords do not match';
      return;
    }

    // Set loading state
    ref.read(resetPasswordLoadingProvider.notifier).state = true;
    ref.read(resetPasswordErrorProvider.notifier).state = null;

    try {
      // If we have a token, verify it first
      if (token != null) {
        print('Verifying recovery code during password update: $token');

        try {
          // This should establish a session with Supabase
          final response = await Supabase.instance.client.auth.verifyOTP(
            token: token,
            type: OtpType.recovery,
          );

          print('Recovery verification response: ${response.session != null}');

          if (response.session == null) {
            throw Exception('Session is null after verification');
          }
        } catch (verifyError) {
          print('Error verifying recovery code: $verifyError');
          // Continue with password update attempt anyway, as the session might still be valid
        }
      }

      // Now update the password
      print('Attempting to update password');
      final updateResponse = await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      print('Password update successful: ${updateResponse.user != null}');

      // Set success state
      ref.read(resetPasswordSuccessProvider.notifier).state = true;
    } catch (error) {
      // Set error state
      print('Error during password reset process: $error');
      ref.read(resetPasswordErrorProvider.notifier).state =
          'An error occurred. Please try again later or request a new reset link.';
    } finally {
      // Clear loading state
      ref.read(resetPasswordLoadingProvider.notifier).state = false;
    }
  }

  InputDecoration _buildInputDecoration({
    required String labelText,
    String? errorText,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      labelText: labelText,
      labelStyle: TextStyle(color: Colors.grey[600]),
      errorText: errorText,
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
        borderSide: BorderSide(color: Colors.red[200]!, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.red[200]!, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
    );
  }
}
