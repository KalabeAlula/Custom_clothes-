import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// State providers for the forgot password form
final forgotPasswordEmailProvider = StateProvider<String>((ref) => '');
final forgotPasswordLoadingProvider = StateProvider<bool>((ref) => false);
final forgotPasswordErrorProvider = StateProvider<String?>((ref) => null);
final forgotPasswordSuccessProvider = StateProvider<bool>((ref) => false);
final cooldownTimeProvider = StateProvider<int>((ref) => 0);

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldownTimer() {
    // Start with 10 seconds (higher than Supabase's 8 second limit)
    ref.read(cooldownTimeProvider.notifier).state = 10;

    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentTime = ref.read(cooldownTimeProvider);
      if (currentTime <= 1) {
        timer.cancel();
        ref.read(cooldownTimeProvider.notifier).state = 0;
      } else {
        ref.read(cooldownTimeProvider.notifier).state = currentTime - 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.watch(forgotPasswordEmailProvider);
    final isLoading = ref.watch(forgotPasswordLoadingProvider);
    final error = ref.watch(forgotPasswordErrorProvider);
    final success = ref.watch(forgotPasswordSuccessProvider);
    final cooldownTime = ref.watch(cooldownTimeProvider);
    final isCooldown = cooldownTime > 0;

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
                  'Reset Password',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.oswald(
                    fontSize: 36,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Enter your email address and we\'ll send you a link to reset your password.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  initialValue: email,
                  onChanged: (value) {
                    ref.read(forgotPasswordEmailProvider.notifier).state =
                        value;
                    // Clear error and success when typing
                    if (error != null) {
                      ref.read(forgotPasswordErrorProvider.notifier).state =
                          null;
                    }
                    if (success) {
                      ref.read(forgotPasswordSuccessProvider.notifier).state =
                          false;
                    }
                  },
                  decoration: _buildInputDecoration(labelText: 'Email'),
                  style: const TextStyle(color: Colors.black),
                  keyboardType: TextInputType.emailAddress,
                  enabled: !isLoading && !success,
                ),
                const SizedBox(height: 24),
                if (error != null)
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
                      'Password reset link sent to your email!',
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
                      isLoading || success || isCooldown
                          ? null
                          : () => _sendResetPasswordEmail(context),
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
                            isCooldown
                                ? 'Wait ${cooldownTime}s'
                                : (success ? 'Email Sent' : 'Send Reset Link'),
                            style: GoogleFonts.roboto(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed('/login');
                  },
                  child: Text(
                    'Back to Login',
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

  Future<void> _sendResetPasswordEmail(BuildContext context) async {
    final email = ref.read(forgotPasswordEmailProvider).trim();

    // Enhanced email validation with regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (email.isEmpty || !emailRegex.hasMatch(email)) {
      ref.read(forgotPasswordErrorProvider.notifier).state =
          'Please enter a valid email address';
      return;
    }

    // Set loading state
    ref.read(forgotPasswordLoadingProvider.notifier).state = true;
    ref.read(forgotPasswordErrorProvider.notifier).state = null;

    try {
      // Construct the redirect URL for the password reset link
      // This URL should match the route where ResetPassword widget is rendered
      final baseUrl = Uri.base.origin.endsWith('/')
          ? Uri.base.origin.substring(0, Uri.base.origin.length - 1)
          : Uri.base.origin;

      final redirectUrl = '$baseUrl/reset-password';
      print('Setting reset password redirect to: $redirectUrl');

      // Send reset password email through Supabase
      await Supabase.instance.client.auth.resetPasswordForEmail(
        email,
        redirectTo: redirectUrl,
      );

      // Start cooldown timer to prevent abuse
      _startCooldownTimer();

      // Set success state to update UI
      ref.read(forgotPasswordSuccessProvider.notifier).state = true;
    } catch (error) {
      print('Error sending reset password email: $error');
      final errorMsg = error.toString().toLowerCase();

      // Handle specific error cases with user-friendly messages
      if (errorMsg.contains('over_email_send_rate_limit') || errorMsg.contains('429')) {
        ref.read(forgotPasswordErrorProvider.notifier).state =
            'Please wait a few seconds before requesting another email.';
        _startCooldownTimer();
      } else if (errorMsg.contains('user not found')) {
        ref.read(forgotPasswordErrorProvider.notifier).state =
            'Email address not found. Please check and try again.';
      } else if (errorMsg.contains('invalid email')) {
        ref.read(forgotPasswordErrorProvider.notifier).state =
            'Please enter a valid email address.';
      } else {
        ref.read(forgotPasswordErrorProvider.notifier).state =
            'An error occurred. Please try again later.';
      }
    } finally {
      // Clear loading state
      ref.read(forgotPasswordLoadingProvider.notifier).state = false;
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
