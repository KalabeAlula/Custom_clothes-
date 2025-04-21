import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/config.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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

    // Special case: Look for hash parameters in full URL string
    final fullUrl = uri.toString();
    String? hashPart;
    if (fullUrl.contains('#')) {
      hashPart = fullUrl.split('#').last;
      print('Found hash part in URL: $hashPart');
    }

    // Look for reset token in query parameters or fragment
    final queryParams = uri.queryParameters;
    final fragment = uri.fragment;

    // Different ways tokens might be encoded in URL
    // 1. Check query parameters (code parameter)
    if (queryParams.containsKey('code')) {
      final code = queryParams['code']!;
      ref.read(resetTokenProvider.notifier).state = code;
      print('Found reset token in URL query parameters as "code": $code');
      return;
    }

    // 2. Check for special hash formats
    if (hashPart != null) {
      // Try to extract token from hash part
      if (hashPart.contains('token=')) {
        final tokenValue = hashPart.split('token=').last.split('&').first;
        ref.read(resetTokenProvider.notifier).state = tokenValue;
        print('Found token in hash part: $tokenValue');
        return;
      }

      // Check if hash part itself might be a token
      if (hashPart.length > 20 && !hashPart.contains('=')) {
        ref.read(resetTokenProvider.notifier).state = hashPart;
        print('Using hash part as raw token: $hashPart');
        return;
      }
    }

    // 3. Parse fragment as query string
    Map<String, String> fragmentParams = {};
    if (fragment.isNotEmpty) {
      try {
        // Try parsing as query string first
        fragmentParams = Uri.splitQueryString(fragment);
      } catch (e) {
        print('Error parsing fragment: $e');
        try {
          // Try alternate format
          fragmentParams = Uri.parse('?$fragment').queryParameters;
        } catch (e2) {
          print('Error parsing fragment with prefix: $e2');
        }
      }
    }

    print('Parsed fragment parameters: $fragmentParams');

    // 4. Check for code in fragment parameters
    if (fragmentParams.containsKey('code')) {
      final code = fragmentParams['code']!;
      ref.read(resetTokenProvider.notifier).state = code;
      print('Found reset token in URL fragment parameters as "code": $code');
      return;
    }

    // 5. Check for access_token in fragment (alternate auth flow)
    if (fragmentParams.containsKey('access_token')) {
      final accessToken = fragmentParams['access_token']!;
      ref.read(resetTokenProvider.notifier).state = accessToken;
      print('Found access token in fragment: $accessToken');
      return;
    }

    // 6. Check for direct token parameter
    if (fragmentParams.containsKey('token')) {
      final token = fragmentParams['token']!;
      ref.read(resetTokenProvider.notifier).state = token;
      print('Found direct token parameter in fragment: $token');
      return;
    }

    // 7. Check if fragment itself might be a token
    if (fragment.length > 20 && !fragment.contains('=')) {
      ref.read(resetTokenProvider.notifier).state = fragment;
      print('Using raw fragment as potential token: $fragment');
      return;
    }

    // 8. Check full URL for any token-like strings as last resort
    final tokenPattern = RegExp(r'[A-Za-z0-9_-]{20,}');
    final matches = tokenPattern.allMatches(fullUrl);
    for (final match in matches) {
      final potentialToken = match.group(0);
      if (potentialToken != null &&
          !potentialToken.contains('/') &&
          !potentialToken.contains('\\')) {
        ref.read(resetTokenProvider.notifier).state = potentialToken;
        print(
          'Found potential token in URL using pattern matching: $potentialToken',
        );
        return;
      }
    }

    // If we got here without finding auth params, mark token as invalid
    ref.read(resetPasswordTokenValidProvider.notifier).state = false;
    ref.read(resetPasswordErrorProvider.notifier).state =
        'We couldn\'t find a valid reset token. Please request a new password reset link.';
  }

  // Direct link handler for simple verification
  Future<void> _handleDirectResetWithToken() async {
    final token = ref.read(resetTokenProvider);
    if (token == null) {
      print('No token available for direct reset');
      ref.read(resetPasswordErrorProvider.notifier).state =
          'No reset token found. Please request a new password reset link.';
      return;
    }

    ref.read(resetPasswordLoadingProvider.notifier).state = true;

    try {
      print('Attempting direct reset with token: $token');
      final client = Supabase.instance.client;
      bool verified = false;

      // First approach: Try to verify the token directly with OTP
      try {
        final response = await client.auth.verifyOTP(
          token: token,
          type: OtpType.recovery,
        );

        if (response.session != null) {
          print('OTP verification successful, session established');
          verified = true;
        } else {
          print('OTP verification returned null session');
        }
      } catch (otpError) {
        print('Error in OTP verification: $otpError');
      }

      // Second approach: Try to set the session directly if first approach failed
      if (!verified) {
        try {
          await client.auth.setSession(token);
          print('Set session directly with token');
          verified = true;
        } catch (sessionError) {
          print('Error setting session directly: $sessionError');
        }
      }

      // Third approach: Try to refresh the session if previous approaches failed
      if (!verified) {
        try {
          await client.auth.refreshSession();
          print('Refreshed session');

          // Check if we have a valid session now
          final session = client.auth.currentSession;
          if (session != null) {
            print('Session valid after refresh');
            verified = true;
          } else {
            print('Session still null after refresh');
          }
        } catch (refreshError) {
          print('Error refreshing session: $refreshError');
        }
      }

      // Set UI state based on verification result
      if (verified) {
        ref.read(resetPasswordErrorProvider.notifier).state = null;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Verification successful. You can now update your password.',
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green[400],
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        print(
          'All verification methods failed, but allowing password reset attempt',
        );
        ref.read(resetPasswordErrorProvider.notifier).state =
            'Your link may be expired, but you can still try to reset your password.';
      }
    } catch (e) {
      print('Error in direct reset verification: $e');
      ref.read(resetPasswordErrorProvider.notifier).state =
          'Verification failed. You may need to request a new reset link, but you can still try updating your password.';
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
      // Check if we're currently authenticated
      final client = Supabase.instance.client;
      final currentSession = client.auth.currentSession;

      print(
        'Current session at password reset: ${currentSession != null ? 'exists' : 'null'}',
      );

      // If no session but we have a token, try to sign in manually
      if (currentSession == null && token != null) {
        print('No current session. Attempting to sign in with token: $token');

        try {
          // First try direct OTP verification
          final verifyResponse = await client.auth.verifyOTP(
            token: token,
            type: OtpType.recovery,
          );

          if (verifyResponse.session != null) {
            print('Successfully established session via OTP verification');
          } else {
            print(
              'OTP verification didn\'t return a session, trying URL sign-in fallback',
            );

            // As a fallback, try a URL sign-in method with the token
            final baseUrl = Uri.base.origin;
            final redirectUrl = '$baseUrl/reset-password';

            // Create a URL with the token
            final resetUrl = '$baseUrl/reset-password#token=$token';
            print('Constructed reset URL: $resetUrl');

            try {
              // Try session refresh as another fallback
              await client.auth.refreshSession();
              print('Session refreshed successfully');
            } catch (refreshError) {
              print('Error refreshing session: $refreshError');
            }
          }
        } catch (verifyError) {
          print('Error during manual session setup: $verifyError');
          // Continue anyway - we'll try updating the password directly
        }
      }

      // Check again if we have a session now
      final sessionAfterVerify = client.auth.currentSession;
      print(
        'Session after verification attempt: ${sessionAfterVerify != null ? 'exists' : 'null'}',
      );

      // Try a direct user update regardless of session status
      print('Attempting to update password directly');
      try {
        final updateResponse = await client.auth.updateUser(
          UserAttributes(password: newPassword),
        );

        if (updateResponse.user != null) {
          print('Password update successful via direct updateUser');
          ref.read(resetPasswordSuccessProvider.notifier).state = true;
          return;
        } else {
          print('updateUser returned null user');
        }
      } catch (updateError) {
        print('Error in direct updateUser: $updateError');
      }

      // If direct update failed and we have a token, try API fallback approach
      if (token != null) {
        print('Attempting API fallback approach with token');
        try {
          // First try to set the auth cookie with the token
          await client.auth.setSession(token);
          print('Set session with token');

          // Then try to update password again
          final secondUpdateResponse = await client.auth.updateUser(
            UserAttributes(password: newPassword),
          );

          if (secondUpdateResponse.user != null) {
            print('Password update successful via setSession + updateUser');
            ref.read(resetPasswordSuccessProvider.notifier).state = true;
            return;
          }
        } catch (apiError) {
          print('Error in API fallback approach: $apiError');
        }
      }

      // Final fallback: Try direct API call to reset password
      if (token != null) {
        print('Attempting direct API call to reset password');
        try {
          // Create the URL for the direct API call
          final apiEndpoint = '${SupabaseConfig.url}/auth/v1/recover';

          // Make a POST request to the Supabase API
          final headers = {
            'Content-Type': 'application/json',
            'apikey': SupabaseConfig.anonKey,
            'Authorization': 'Bearer ${SupabaseConfig.anonKey}',
          };

          final body = {'token': token, 'password': newPassword};

          // Use the built-in http client from Supabase
          final response = await http.post(
            Uri.parse(apiEndpoint),
            headers: headers,
            body: jsonEncode(body),
          );

          print('Direct API response: ${response.statusCode}');

          if (response.statusCode >= 200 && response.statusCode < 300) {
            print('Password reset successful via direct API call');
            ref.read(resetPasswordSuccessProvider.notifier).state = true;
            return;
          } else {
            print('API call failed with status: ${response.statusCode}');
            print('Response body: ${response.body}');
          }
        } catch (apiError) {
          print('Error in direct API call: $apiError');
        }
      }

      // If we've reached this point, none of our approaches worked
      throw Exception('None of the password reset approaches worked');
    } catch (error) {
      // Set error state
      print('Error during password reset process: $error');

      String errorMessage;
      if (error.toString().contains('unauthorized') ||
          error.toString().contains('expired')) {
        errorMessage = 'Your reset link has expired. Please request a new one.';
      } else if (error.toString().contains('rate limit')) {
        errorMessage = 'Too many attempts. Please wait a moment and try again.';
      } else {
        errorMessage =
            'An error occurred. Please try again or request a new reset link.';
      }

      ref.read(resetPasswordErrorProvider.notifier).state = errorMessage;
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
