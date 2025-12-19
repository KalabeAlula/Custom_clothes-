import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:custom_ware_clothes/Provider/User_Provider.dart';
import 'package:custom_ware_clothes/widgets/auth/google_auth_button.dart';

class RegistrationPage extends ConsumerStatefulWidget {
  const RegistrationPage({super.key});

  @override
  ConsumerState<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends ConsumerState<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  final _fullNameFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _addressFocusNode = FocusNode();

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _fullNameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _addressFocusNode.dispose();
    super.dispose();
  }

  Future<void> _showVerificationDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[800],
          title: Text(
            'Verify Your Email',
            style: GoogleFonts.oswald(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.email_outlined, size: 48, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                'We\'ve sent a verification email to your address. '
                'Please check your inbox and verify your email to complete registration.',
                style: GoogleFonts.roboto(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushReplacementNamed('/login');
              },
              child: Text(
                'OK',
                style: GoogleFonts.roboto(color: Colors.red[200]),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formNotifier = ref.watch(registrationFormProvider.notifier);
    final registrationForm = ref.watch(registrationFormProvider);
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => _buildLoadingScreen(),
      error: (error, stack) => _buildErrorScreen(error.toString()),
      data: (user) {
        if (user != null && user.emailConfirmedAt != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          });
          return _buildLoadingScreen();
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              // CustomAnimatedGrid(
              //   maxWidth: MediaQuery.of(context).size.width,
              //   maxHeight: MediaQuery.of(context).size.height,
              // ),
              Positioned(
                top: 16,
                left: 16,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.black),
                  onPressed: () {
                    Navigator.of(context).pushReplacementNamed('/');
                  },
                  tooltip: 'Back to Home',
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Create Account',
                            style: GoogleFonts.oswald(
                              fontSize: 36,
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 32),
                          _buildEmailField(formNotifier),
                          const SizedBox(height: 16),
                          _buildFullNameField(formNotifier),
                          const SizedBox(height: 16),
                          _buildPhoneField(formNotifier),
                          const SizedBox(height: 16),
                          _buildAddressField(formNotifier),
                          const SizedBox(height: 16),
                          _buildPasswordField(formNotifier),
                          const SizedBox(height: 16),
                          _buildConfirmPasswordField(formNotifier),
                          const SizedBox(height: 24),
                          _buildRegisterButton(context, formNotifier),
                          const SizedBox(height: 16),
                          if (registrationForm.error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Text(
                                registrationForm.error!,
                                style: GoogleFonts.roboto(
                                  color: Colors.redAccent,
                                  fontSize: 14,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          Row(
                            children: [
                              Expanded(child: Divider(color: Colors.grey[300])),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: Text(
                                  'OR',
                                  style: GoogleFonts.roboto(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Expanded(child: Divider(color: Colors.grey[300])),
                            ],
                          ),
                          const SizedBox(height: 16),
                          GoogleAuthButton(
                            label: 'Sign up with Google',
                            onSuccess: () {
                              if (mounted) {
                                Navigator.of(
                                  context,
                                ).popUntil((route) => route.isFirst);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildLoginLink(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmailField(RegistrationFormNotifier formNotifier) {
    return TextFormField(
      focusNode: _emailFocusNode,
      onChanged: formNotifier.setEmail,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
          return 'Please enter a valid email';
        }
        return null;
      },
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _fullNameFocusNode.requestFocus(),
      style: const TextStyle(color: Colors.black),
      decoration: _buildInputDecoration(
        labelText: 'Email',
        icon: Icons.email_outlined,
      ),
    );
  }

  Widget _buildFullNameField(RegistrationFormNotifier formNotifier) {
    return TextFormField(
      focusNode: _fullNameFocusNode,
      onChanged: formNotifier.setFullName,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your full name';
        }
        return null;
      },
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _phoneFocusNode.requestFocus(),
      style: const TextStyle(color: Colors.black),
      decoration: _buildInputDecoration(
        labelText: 'Full Name',
        icon: Icons.person_outline,
      ),
    );
  }

  Widget _buildPhoneField(RegistrationFormNotifier formNotifier) {
    return TextFormField(
      focusNode: _phoneFocusNode,
      onChanged: formNotifier.setPhone,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your phone number';
        }
        if (!RegExp(r'^(\+251[0-9]{9}|09[0-9]{8})$').hasMatch(value)) {
          return 'Please enter a valid Ethiopian phone number (+251xxxxxxxxx or 09xxxxxxxx)';
        }
        return null;
      },
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _addressFocusNode.requestFocus(),
      style: const TextStyle(color: Colors.black),
      decoration: _buildInputDecoration(
        labelText: 'Phone Number',
        icon: Icons.phone_outlined,
      ),
    );
  }

  Widget _buildAddressField(RegistrationFormNotifier formNotifier) {
    return TextFormField(
      focusNode: _addressFocusNode,
      onChanged: formNotifier.setAddress,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your address';
        }
        return null;
      },
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
      style: const TextStyle(color: Colors.black),
      decoration: _buildInputDecoration(
        labelText: 'Address',
        icon: Icons.home_outlined,
      ),
    );
  }

  Widget _buildPasswordField(RegistrationFormNotifier formNotifier) {
    return TextFormField(
      focusNode: _passwordFocusNode,
      onChanged: formNotifier.setPassword,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your password';
        }
        if (value.length < 8) {
          return 'Password must be at least 8 characters';
        }
        if (!RegExp(r'[A-Z]').hasMatch(value)) {
          return 'Password must contain at least one uppercase letter';
        }
        if (!RegExp(r'[0-9]').hasMatch(value)) {
          return 'Password must contain at least one number';
        }
        if (!RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
          return 'Password must contain at least one special character';
        }
        return null;
      },
      obscureText: _obscurePassword,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
      style: const TextStyle(color: Colors.black),
      decoration: _buildInputDecoration(
        labelText: 'Password',
        icon: Icons.lock_outline,
      ).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey[600],
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
      ),
    );
  }

  Widget _buildConfirmPasswordField(RegistrationFormNotifier formNotifier) {
    return TextFormField(
      focusNode: _confirmPasswordFocusNode,
      onChanged: formNotifier.setConfirmPassword,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please confirm your password';
        }
        if (value != ref.read(registrationFormProvider).password) {
          return 'Passwords do not match';
        }
        return null;
      },
      obscureText: _obscureConfirmPassword,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _submitForm(context, formNotifier),
      style: const TextStyle(color: Colors.black),
      decoration: _buildInputDecoration(
        labelText: 'Confirm Password',
        icon: Icons.lock_outline,
      ).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey[600],
          ),
          onPressed: () {
            setState(() {
              _obscureConfirmPassword = !_obscureConfirmPassword;
            });
          },
        ),
      ),
    );
  }

  Widget _buildRegisterButton(
    BuildContext context,
    RegistrationFormNotifier formNotifier,
  ) {
    final registrationForm = ref.watch(registrationFormProvider);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent[100],
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onPressed:
            registrationForm.isLoading
                ? null
                : () => _submitForm(context, formNotifier),
        child:
            registrationForm.isLoading
                ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black,
                  ),
                )
                : Text(
                  'Register',
                  style: GoogleFonts.roboto(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: GoogleFonts.roboto(color: Colors.grey[400]),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pushNamed('/login'),
          child: Text(
            'Login',
            style: GoogleFonts.roboto(
              color: Colors.redAccent[100],
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration({
    required String labelText,
    required IconData icon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      labelText: labelText,
      labelStyle: TextStyle(color: Colors.grey[700]),
      prefixIcon: Icon(icon, color: Colors.grey[700]),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.redAccent[100]!, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.redAccent[700]!, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.redAccent[700]!, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
    );
  }

  Widget _buildLoadingScreen() {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildErrorScreen(String error) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'Error: $error\nPlease try again later.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm(
    BuildContext context,
    RegistrationFormNotifier formNotifier,
  ) async {
    if (_formKey.currentState!.validate()) {
      final success = await formNotifier.register();
      if (success && context.mounted) {
        await _showVerificationDialog(context);
      }
    }
  }
}
