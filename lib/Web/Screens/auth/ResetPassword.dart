import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:custom_ware_clothes/config.dart';

// State providers for the reset password form
final newPasswordProvider = StateProvider<String>((ref) => '');
final confirmPasswordProvider = StateProvider<String>((ref) => '');
final resetPasswordLoadingProvider = StateProvider<bool>((ref) => false);
final resetPasswordErrorProvider = StateProvider<String?>((ref) => null);
final resetPasswordSuccessProvider = StateProvider<bool>((ref) => false);
final resetPasswordTokenValidProvider = StateProvider<bool>((ref) => true);
final resetTokenProvider = StateProvider<String?>((ref) => null);
final emailForResetProvider = StateProvider<String?>((ref) => null);

class ResetPasswordPage extends ConsumerStatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  ConsumerState<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends ConsumerState<ResetPasswordPage> {
  @override
  void initState() {
    super.initState();
    // Extract token from URL on page load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _extractTokenFromUrl();
    });
  }

  /// Extracts the reset token and email from the URL
  void _extractTokenFromUrl() {
    final uri = Uri.base;
    String? token;
    String? email;

    // Check query parameters first (most common case)
    final queryParams = uri.queryParameters;

    // Look for token in standard Supabase format
    if (queryParams.containsKey('token')) {
      token = queryParams['token'];
      print('Found token in query parameters: $token');
    } else if (queryParams.containsKey('type') &&
        queryParams['type'] == 'recovery' &&
        queryParams.containsKey('access_token')) {
      // Alternative format used by Supabase
      token = queryParams['access_token'];
      print('Found access_token in recovery link: $token');
    }

    // Check for email in query parameters
    if (queryParams.containsKey('email')) {
      email = queryParams['email'];
      print('Found email in query parameters: $email');
    }

    // If token not found in query parameters, check hash fragment
    if (token == null) {
      final hash = uri.fragment;
      if (hash.isNotEmpty) {
        final hashParams = Uri.splitQueryString(hash);
        if (hashParams.containsKey('token')) {
          token = hashParams['token'];
          print('Found token in hash fragment: $token');
        }

        // Check for email in hash fragment
        if (email == null && hashParams.containsKey('email')) {
          email = hashParams['email'];
          print('Found email in hash fragment: $email');
        }
      }
    }

    // Store token if found
    if (token != null) {
      ref.read(resetTokenProvider.notifier).state = token;

      // Try to extract email from JWT token if not found in URL
      if (email == null) {
        email = _extractEmailFromToken(token);
      }

      // Store email if found
      if (email != null) {
        ref.read(emailForResetProvider.notifier).state = email;
      } else {
        // Try to get email from current session
        final currentUser = Supabase.instance.client.auth.currentUser;
        if (currentUser?.email != null) {
          ref.read(emailForResetProvider.notifier).state = currentUser!.email;
          print('Using email from current user: ${currentUser.email}');
        }
        // If still no email, we'll prompt the user when they try to reset
      }
    } else {
      // No token found, show error
      ref.read(resetPasswordErrorProvider.notifier).state =
          'No reset token found in URL. Please request a new password reset link.';
      ref.read(resetPasswordTokenValidProvider.notifier).state = false;
    }
  }

  /// Attempts to extract email from a JWT token
  String? _extractEmailFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        // This looks like a JWT, try to decode the payload
        final payload = parts[1];
        final normalized = base64Url.normalize(payload);
        final decoded = utf8.decode(base64Url.decode(normalized));
        final data = jsonDecode(decoded) as Map<String, dynamic>;

        // Check for email in the payload
        if (data.containsKey('email')) {
          final email = data['email'];
          print('Extracted email from token payload: $email');
          return email;
        }
      }
    } catch (e) {
      print('Error extracting email from token: $e');
    }
    return null;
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
                  isTokenValid
                      ? 'Enter your new password below.'
                      : 'We couldn\'t verify your reset link.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.roboto(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 40),

                // Error message
                if (error != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Text(
                      error,
                      style: GoogleFonts.roboto(
                        color: Colors.red[700],
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                // Success message
                if (success)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Text(
                      'Password updated successfully! You can now login with your new password.',
                      style: GoogleFonts.roboto(
                        color: Colors.green[700],
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                const SizedBox(height: 24),

                // Invalid token UI
                if (!isTokenValid && !success)
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber[200]!),
                        ),
                        child: Text(
                          'Your password reset link appears to be invalid or expired.',
                          style: GoogleFonts.roboto(
                            color: Colors.amber[900],
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).pushReplacementNamed('/forgot-password');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[400],
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Request New Reset Link',
                          style: GoogleFonts.roboto(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                // Password reset form
                if (!success) ...[
                  const SizedBox(height: 24),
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
                      errorText:
                          newPassword.isNotEmpty && newPassword.length < 6
                              ? 'Password must be at least 6 characters'
                              : null,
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
                      errorText:
                          confirmPassword.isNotEmpty &&
                                  confirmPassword != newPassword
                              ? 'Passwords do not match'
                              : null,
                    ),
                    style: const TextStyle(color: Colors.black),
                    enabled: !isLoading && !success,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed:
                        (isLoading ||
                                newPassword.length < 6 ||
                                confirmPassword != newPassword)
                            ? null
                            : () => _resetPassword(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[300],
                      disabledBackgroundColor: Colors.red[100],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child:
                        isLoading
                            ? const CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            )
                            : Text(
                              'Update Password',
                              style: GoogleFonts.roboto(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                  ),
                ],

                // Success UI - Go to login button
                if (success)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[400],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/login');
                      },
                      child: Text(
                        'Go to Login',
                        style: GoogleFonts.roboto(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                // Back to login link
                if (!success)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: TextButton(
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
      final currentUser = client.auth.currentUser;

      // Get email from stored provider first (set during _handleDirectResetWithToken)
      String? userEmail = ref.read(emailForResetProvider);

      // If no email is stored yet, try to get it from multiple sources
      if (userEmail == null) {
        // 1. Try to get email from current user
        if (currentUser?.email != null) {
          userEmail = currentUser!.email;
          print('Using email from current user: $userEmail');
        }

        // 2. Try to get email from URL parameters
        if (userEmail == null) {
          final uri = Uri.base;
          final queryParams = uri.queryParameters;
          if (queryParams.containsKey('email')) {
            userEmail = queryParams['email'];
            print('Using email from URL parameters: $userEmail');
          }
        }

        // 3. Try to get email from fragment
        if (userEmail == null) {
          final fragment = Uri.base.fragment;
          try {
            final fragmentParams = Uri.splitQueryString(fragment);
            if (fragmentParams.containsKey('email')) {
              userEmail = fragmentParams['email'];
              print('Using email from URL fragment: $userEmail');
            }
          } catch (e) {
            print('Error parsing fragment: $e');
          }
        }

        // 4. If still no email, try to extract from token (if it's a JWT)
        if (userEmail == null && token != null && token.contains('.')) {
          try {
            final parts = token.split('.');
            if (parts.length > 1) {
              final payload = parts[1];
              final normalized = base64Url.normalize(payload);
              final decoded = utf8.decode(base64Url.decode(normalized));
              final json = jsonDecode(decoded);
              if (json['email'] != null) {
                userEmail = json['email'];
                print('Extracted email from token: $userEmail');
              }
            }
          } catch (e) {
            print('Error extracting email from token: $e');
          }
        }

        // 5. Last resort - prompt user for email if we couldn't find it
        if (userEmail == null) {
          // Show a dialog to get the email
          final TextEditingController emailController = TextEditingController();

          userEmail = await showDialog<String>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Email Required'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Please enter the email address associated with your account to complete the password reset.',
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    child: Text('Cancel'),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: Text('Submit'),
                    onPressed: () {
                      Navigator.of(context).pop(emailController.text);
                    },
                  ),
                ],
              );
            },
          );

          if (userEmail == null || userEmail.isEmpty) {
            throw Exception('Email is required to reset password');
          } else {
            print('Using email provided by user: $userEmail');
            // Store the email for future use
            ref.read(emailForResetProvider.notifier).state = userEmail;
          }
        }
      }

      print('Current session: ${currentSession != null ? 'exists' : 'null'}');
      print('Using email for reset: $userEmail');

      // If we have a token, try direct API call to reset password first
      if (token != null) {
        print(
          'Attempting direct API call to reset password with token: $token',
        );
        try {
          // Create the URL for the direct API call
          final apiEndpoint = '${SupabaseConfig.url}/auth/v1/recover';

          // Make a POST request to the Supabase API
          final headers = {
            'Content-Type': 'application/json',
            'apikey': SupabaseConfig.anonKey,
            'Authorization': 'Bearer ${SupabaseConfig.anonKey}',
          };

          // IMPORTANT: Always include email parameter to avoid validation error
          final body = {
            'token': token,
            'password': newPassword,
            'email': userEmail, // Now we should always have an email
          };

          print('Request body: $body');

          // Use the built-in http client from Supabase
          final response = await http.post(
            Uri.parse(apiEndpoint),
            headers: headers,
            body: jsonEncode(body),
          );

          print('Direct API response: ${response.statusCode}');
          print('Response body: ${response.body}');

          if (response.statusCode >= 200 && response.statusCode < 300) {
            print('Password reset successful via direct API call');
            ref.read(resetPasswordSuccessProvider.notifier).state = true;
            return;
          } else {
            print('API call failed with status: ${response.statusCode}');
            print('Response body: ${response.body}');

            // Try alternative endpoint if the first one fails
            if (response.body.contains('Invalid token') ||
                response.body.contains('expired')) {
              // Try the alternative /user endpoint
              final userApiEndpoint = '${SupabaseConfig.url}/auth/v1/user';
              final userBody = {'password': newPassword};

              final userResponse = await http.put(
                Uri.parse(userApiEndpoint),
                headers: {
                  ...headers,
                  'Authorization': 'Bearer $token', // Use token as bearer
                },
                body: jsonEncode(userBody),
              );

              print('Alternative API response: ${userResponse.statusCode}');
              print('Alternative response body: ${userResponse.body}');

              if (userResponse.statusCode >= 200 &&
                  userResponse.statusCode < 300) {
                print('Password reset successful via alternative API call');
                ref.read(resetPasswordSuccessProvider.notifier).state = true;
                return;
              } else {
                throw Exception('Token is invalid or expired');
              }
            }
          }
        } catch (apiError) {
          print('Error in direct API call: $apiError');
          // Continue to fallback methods
        }
      }

      // Fallback: Try to update password directly if we have a session
      if (currentSession != null) {
        print('Attempting to update password with existing session');
        try {
          final updateResponse = await client.auth.updateUser(
            UserAttributes(password: newPassword),
          );

          if (updateResponse.user != null) {
            print('Password update successful via direct updateUser');
            ref.read(resetPasswordSuccessProvider.notifier).state = true;
            return;
          }
        } catch (updateError) {
          print('Error in direct updateUser: $updateError');
        }
      }

      // Final fallback: Try to request a new password reset
      if (userEmail != null) {
        try {
          print('Attempting to request a new password reset for: $userEmail');
          final baseUrl = Uri.base.origin;
          final redirectUrl = '$baseUrl/reset-password';

          await client.auth.resetPasswordForEmail(
            userEmail,
            redirectTo: redirectUrl,
          );

          ref.read(resetPasswordSuccessProvider.notifier).state = true;
          ref.read(resetPasswordErrorProvider.notifier).state =
              'We\'ve sent a new password reset link to your email. Please check your inbox.';
          return;
        } catch (resetError) {
          print('Error requesting new password reset: $resetError');
        }
      }

      // If we've reached this point, none of our approaches worked
      throw Exception('None of the password reset approaches worked');
    } catch (error) {
      // Set error state
      print('Error during password reset process: $error');

      String errorMessage;
      if (error.toString().contains('unauthorized') ||
          error.toString().contains('expired') ||
          error.toString().contains('Invalid token')) {
        errorMessage = 'Your reset link has expired. Please request a new one.';
      } else if (error.toString().contains('rate limit')) {
        errorMessage = 'Too many attempts. Please wait a moment and try again.';
      } else if (error.toString().contains('Email is required')) {
        errorMessage =
            'Email is required to reset your password. Please try again.';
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

  Future<void> _promptForEmail(BuildContext context) async {
    final TextEditingController emailController = TextEditingController();

    final email = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Email Required'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Please enter the email address associated with your account to complete the password reset.',
              ),
              SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Submit'),
              onPressed: () {
                Navigator.of(context).pop(emailController.text);
              },
            ),
          ],
        );
      },
    );

    if (email != null && email.isNotEmpty) {
      ref.read(emailForResetProvider.notifier).state = email;
      print('Email provided by user: $email');

      // Show confirmation to the user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Email address saved. You can now reset your password.',
          ),
          backgroundColor: Colors.green,
        ),
      );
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
